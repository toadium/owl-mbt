#!/usr/bin/env node
// 覆盖率门槛 — 解析 full_summary，排除 bench/examples/playground，对库口径设硬门槛。
// Coverage gate: parse full_summary, exclude bench/examples/playground, enforce library thresholds.
//
// 门槛不写死在这里：从 docs/quality-ledger.json 读 baseline.coverage（5690/5694）与
// targets.coverage_pct_min。两条都要满足——
//   1) 覆盖率百分比不低于 targets（防止一次性掉一大截）；
//   2) covered 绝对数不低于 baseline（防止分母变大时百分比虚高）。
// 这样"加了一个新文件、顺手把阈值改低"这种漂移会同时触发两条。
//
// 用法：
//   node scripts/check_coverage.mjs                     # moon test --enable-coverage + report + 判据
//   node scripts/check_coverage.mjs --skip-test         # 复用已有 trace，直接 report
//   node scripts/check_coverage.mjs --cov-out cov.full.txt   # 保留完整报告，供 control_card --coverage
//   node scripts/check_coverage.mjs --json
//
// 四后端逐后端口径见 check_coverage_matrix.mjs（那个才是逐文件 100% 的硬门禁）。
import { spawnSync } from 'node:child_process';
import { writeFileSync, readFileSync, unlinkSync, existsSync, copyFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join } from 'node:path';

const ROOT = fileURLToPath(new URL('..', import.meta.url));
const SUMMARY = join(ROOT, 'cov_summary.txt');
const LEDGER = join(ROOT, 'docs', 'quality-ledger.json');
const TRUTH = join(ROOT, 'docs', 'coverage.json');
const EXCLUDE = /bench|examples|playground/i;

const argv = process.argv.slice(2);
const argOf = (f) => {
  const i = argv.indexOf(f);
  return i >= 0 ? argv[i + 1] : undefined;
};
const SKIP_TEST = argv.includes('--skip-test');
const JSON_OUT = argv.includes('--json');
const COV_OUT = argOf('--cov-out');

const ledger = existsSync(LEDGER) ? JSON.parse(readFileSync(LEDGER, 'utf8')) : {};
const CORE_MIN = Number(ledger?.targets?.coverage_pct_min ?? 90);
const BASELINE = ledger?.baseline?.coverage ?? null;

function run(cmd) {
  const r = spawnSync(cmd, { shell: true, encoding: 'utf8', maxBuffer: 128 * 1024 * 1024, cwd: ROOT });
  if (r.status !== 0) {
    console.error(`命令失败: ${cmd}\n${r.stderr ?? ''}`);
    process.exit(1);
  }
  return r.stdout ?? '';
}

let tests = 0;
let failed = 0;
if (!SKIP_TEST) {
  // 必须先 clean：跑过 check_coverage_matrix.mjs 之后 .moon/trace 里会同时躺着四个后端的 trace，
  // `moon coverage report` 会以 "conflicting trace metadata for file id ..." 直接失败。
  console.log('[0/2] moon coverage clean');
  run('moon coverage clean');
  console.log('[1/2] moon test --enable-coverage --target native');
  const out = run('moon test --enable-coverage --target native');
  tests = Number((out.match(/Total tests: (\d+)/) || [])[1] ?? 0);
  failed = Number((out.match(/failed: (\d+)/) || [])[1] ?? 0);
  if (failed > 0) {
    console.error(`FAIL: ${failed} 个测试未通过，覆盖率判据无意义`);
    process.exit(1);
  }
}

console.log('[2/2] moon coverage report -f full_summary');
const report = run('moon coverage report -f full_summary');
writeFileSync(SUMMARY, report, 'utf8');

let core = 0;
let total = 0;
const rows = [];
for (const line of report.split(/\r?\n/)) {
  const m = line.match(/^(.+\.mbt): (\d+)\/(\d+)$/);
  if (!m) continue;
  if (EXCLUDE.test(m[1])) continue;
  const c = Number(m[2]);
  const t = Number(m[3]);
  if (t === 0) continue;
  core += c;
  total += t;
  rows.push({ file: m[1].replace(/\\/g, '/'), covered: c, total: t, percent: Number(((c * 100) / t).toFixed(1)) });
}

const pct = total === 0 ? 100 : (core * 100) / total;
if (!JSON_OUT) {
  for (const r of rows) console.log(`  ${r.file} ${r.covered}/${r.total} ${r.percent}%`);
  console.log(`core: ${core}/${total} = ${pct.toFixed(2)}% (threshold ${CORE_MIN}%)`);
}

if (COV_OUT) copyFileSync(SUMMARY, COV_OUT);
if (existsSync(SUMMARY)) unlinkSync(SUMMARY);

const checks = [];
checks.push({
  id: 'COV1',
  desc: `聚合覆盖率 ≥ ${CORE_MIN}%`,
  ok: pct >= CORE_MIN,
  evidence: { percent: Number(pct.toFixed(2)), threshold: CORE_MIN },
});
if (BASELINE) {
  checks.push({
    id: 'COV2',
    desc: `covered 绝对数不低于 baseline（${BASELINE.covered}/${BASELINE.total}）`,
    ok: core >= BASELINE.covered,
    evidence: { covered: core, baseline: BASELINE.covered, total, baselineTotal: BASELINE.total },
  });
}

const failedChecks = checks.filter((c) => !c.ok);
const snapshot = {
  schema: 'coverage@1',
  updated: new Date().toISOString().slice(0, 10),
  backend: 'native',
  tests,
  failed,
  covered: core,
  total,
  percent: Number(pct.toFixed(2)),
  checks,
  ok: failedChecks.length === 0,
};

if (JSON_OUT) {
  console.log(JSON.stringify({ snapshot, files: rows }, null, 2));
} else {
  for (const c of checks) {
    console.log(`  ${c.ok ? 'ok  ' : 'FAIL'} ${c.id} ${c.desc}`);
    if (!c.ok) console.log(`        ${JSON.stringify(c.evidence)}`);
  }
  writeFileSync(TRUTH, `${JSON.stringify(snapshot, null, 2)}\n`, 'utf8');
  console.log(
    failedChecks.length === 0
      ? `\n=== coverage gate: PASS · ${core}/${total} = ${pct.toFixed(2)}% ===`
      : `\n=== coverage gate: FAIL · ${failedChecks.map((c) => c.id).join(', ')} ===`,
  );
}

if (failedChecks.length > 0) process.exitCode = 1;