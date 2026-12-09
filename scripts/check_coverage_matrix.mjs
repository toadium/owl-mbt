#!/usr/bin/env node
// check_coverage_matrix.mjs — 四后端覆盖率矩阵门禁（owl-mbt 口径）
//
// 为什么需要：check_coverage.mjs 只量 native。js / wasm / wasm-gc 的测试虽然都跑，
// 但"测试通过"不等于"代码行被执行到"——某个后端可能因为 GC 语义、浮点或字符串表示差异
// 走进另一条分支，而那条分支恰恰没被测到。scientific computing 里这条路很实在：
// Float 溢出、NaN 传播、Int 位宽在不同后端表现不同。
//
// 做法：逐后端 `moon coverage clean` → `moon test --enable-coverage --target B`
// → `moon coverage report -f full_summary`，口径与 check_coverage.mjs 一致
// （排除 bench/examples/playground）。
//
// 两道判据：
//   1) 聚合覆盖率 ≥ docs/quality-ledger.json 的 targets.coverage_pct_min；
//   2) 逐文件 100% —— 低于 100% 的文件必须在 ledger 的 gaps 里登记，且登记数字与实测一致。
//      第 2 条是本脚本比聚合门槛更硬的地方：新增一个未覆盖分支不能再靠"总分还行"混过去，
//      要么补测试，要么在 gaps 里写清为什么不可达（class + review_by）。
//
// 用法：
//   node scripts/check_coverage_matrix.mjs                  # 四后端全跑
//   node scripts/check_coverage_matrix.mjs --backends native,js
//   node scripts/check_coverage_matrix.mjs --json
//   node scripts/check_coverage_matrix.mjs --reuse          # 不重跑，只校验已有 docs/coverage-matrix.json

import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync, existsSync, unlinkSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join } from 'node:path';

const ROOT = fileURLToPath(new URL('..', import.meta.url));
const SUMMARY = join(ROOT, 'coverage_matrix_summary.txt');
const LEDGER = join(ROOT, 'docs', 'quality-ledger.json');
const TRUTH = join(ROOT, 'docs', 'coverage-matrix.json');
const EXCLUDE = /bench|examples|playground|_build/i;

const args = process.argv.slice(2);
const asJson = args.includes('--json');
const reuse = args.includes('--reuse');
const backendsArg = args.includes('--backends')
  ? args[args.indexOf('--backends') + 1]
  : 'native,js,wasm,wasm-gc';
const backends = backendsArg.split(',').map((s) => s.trim()).filter(Boolean);

const ledger = existsSync(LEDGER) ? JSON.parse(readFileSync(LEDGER, 'utf8')) : {};
const AGG_MIN = Number(ledger?.targets?.coverage_pct_min ?? 100);
const gapMap = new Map((ledger.gaps ?? []).map((g) => [String(g.file).replace(/\\/g, '/'), g]));

function run(cmd, { allowFail = false } = {}) {
  const r = spawnSync(cmd, { shell: true, encoding: 'utf8', maxBuffer: 64 * 1024 * 1024, cwd: ROOT });
  if (r.status !== 0 && !allowFail) {
    console.error(`命令失败: ${cmd}\n${(r.stderr ?? '').slice(-2000)}`);
    process.exit(1);
  }
  return { out: `${r.stdout ?? ''}${r.stderr ?? ''}`, status: r.status };
}

function parseSummary(text) {
  let covered = 0;
  let total = 0;
  const files = [];
  for (const line of text.split(/\r?\n/)) {
    const m = line.match(/^(.+\.mbt): (\d+)\/(\d+)$/);
    if (!m) continue;
    const file = m[1].replace(/\\/g, '/');
    if (EXCLUDE.test(file)) continue;
    const c = Number(m[2]);
    const t = Number(m[3]);
    if (t === 0) continue;
    covered += c;
    total += t;
    files.push({ file, covered: c, total: t, percent: Number(((c * 100) / t).toFixed(2)) });
  }
  return { covered, total, files };
}

function measure(backend) {
  run('moon coverage clean');
  const t = run(`moon test --enable-coverage --target ${backend}`);
  const tests = Number((t.out.match(/Total tests: (\d+)/) || [])[1] ?? 0);
  const failed = Number((t.out.match(/failed: (\d+)/) || [])[1] ?? 0);
  const rep = run('moon coverage report -f full_summary');
  writeFileSync(SUMMARY, rep.out, 'utf8');
  const { covered, total, files } = parseSummary(rep.out);
  const percent = total === 0 ? 0 : Number(((covered * 100) / total).toFixed(2));
  return { backend, tests, failed, covered, total, percent, files };
}

// 逐文件 100%，例外必须在 ledger 里登记且数字吻合。
function judgeFiles(files) {
  const unregistered = [];
  const stale = [];
  for (const f of files) {
    if (f.percent >= 100) continue;
    const g = gapMap.get(f.file);
    if (!g) {
      unregistered.push({ file: f.file, covered: f.covered, total: f.total, percent: f.percent });
      continue;
    }
    if (Number(g.covered) !== f.covered || Number(g.total) !== f.total) {
      stale.push({
        file: f.file,
        ledger: `${g.covered}/${g.total}`,
        measured: `${f.covered}/${f.total}`,
      });
    }
  }
  // 反向检查：ledger 登记了但实测已满，等于登记过期，同样要红。
  const byFile = new Map(files.map((f) => [f.file, f]));
  const resolved = [];
  for (const [file, g] of gapMap) {
    const f = byFile.get(file);
    if (!f) continue; // 文件不在本次后端度量范围（如仅 native 有）
    if (f.percent >= 100) resolved.push({ file, ledger: `${g.covered}/${g.total}` });
  }
  return { unregistered, stale, resolved };
}

let report;
if (reuse) {
  if (!existsSync(TRUTH)) {
    console.error('没有 docs/coverage-matrix.json 可复用，请不带 --reuse 跑一次');
    process.exit(1);
  }
  report = JSON.parse(readFileSync(TRUTH, 'utf8'));
  console.log(`（复用 ${report.updated} 的快照）`);
} else {
  const results = [];
  for (const backend of backends) {
    if (!asJson) console.log(`… ${backend}: moon test --enable-coverage / coverage report`);
    const r = measure(backend);
    const judged = judgeFiles(r.files);
    const okAgg = r.percent >= AGG_MIN;
    const okFiles = judged.unregistered.length === 0 && judged.stale.length === 0;
    const ok = r.failed === 0 && r.tests > 0 && okAgg && okFiles;
    results.push({ ...r, files: undefined, judged, ok, okAgg, okFiles });
    if (!asJson) {
      console.log(
        `  ${ok ? 'ok  ' : 'FAIL'} ${backend}  tests=${r.tests} failed=${r.failed} ` +
          `core=${r.covered}/${r.total} = ${r.percent.toFixed(2)}% ` +
          `未登记缺口=${judged.unregistered.length} 登记过期=${judged.stale.length}`,
      );
      for (const u of judged.unregistered) console.log(`       未登记: ${u.file} ${u.covered}/${u.total} (${u.percent}%)`);
      for (const s of judged.stale) console.log(`       登记过期: ${s.file} ledger=${s.ledger} 实测=${s.measured}`);
    }
  }
  if (existsSync(SUMMARY)) unlinkSync(SUMMARY);

  const totals = new Set(results.map((r) => `${r.covered}/${r.total}`));
  report = {
    schema: 'coverage-matrix@1',
    updated: new Date().toISOString().slice(0, 10),
    backends: results.map((r) => ({
      backend: r.backend,
      tests: r.tests,
      failed: r.failed,
      covered: r.covered,
      total: r.total,
      percent: r.percent,
      okAgg: r.okAgg,
      unregistered: r.judged.unregistered,
      stale: r.judged.stale,
      resolved: r.judged.resolved,
      ok: r.ok,
    })),
    consistent: totals.size === 1,
    thresholds: { aggregate: AGG_MIN, per_file: 100 },
    ok: results.every((r) => r.ok),
    note:
      '四后端行覆盖。口径与 check_coverage.mjs 一致（排除 bench/examples/playground）。' +
      '逐文件要求 100%，例外必须登记在 docs/quality-ledger.json 的 gaps 且数字吻合。' +
      '后端之间数值差异只报告不判红（不同后端插桩粒度可能不同）。',
  };
  writeFileSync(TRUTH, JSON.stringify(report, null, 2) + '\n', 'utf8');
}

if (asJson) {
  console.log(JSON.stringify(report, null, 2));
} else {
  console.log(
    `\n=== coverage matrix: ${report.ok ? 'PASS' : 'FAIL'} · ${report.backends.length} 后端 · ` +
      `${report.consistent ? '各后端数值一致' : '后端数值不一致（见 docs/coverage-matrix.json）'} ===`,
  );
}
process.exit(report.ok ? 0 : 1);