#!/usr/bin/env node
// check_perf.mjs — 性能回退门禁（owl-mbt 口径）
//
// 为什么只守"机器无关性质"：同一台机器、同一天、同一份代码，`ndarray.dot[64x64]` 连跑三轮就能差
// ±25%（缓存与调度噪声）。所以绝对微秒数不能当门禁，只能当"数量级护栏"。真正能守的是同轮内的
// **比值**——两个同族不同尺寸的操作，比值由算法量级决定，与机器快慢无关：
//
//   add[128]/add[64]        ≈ 4    （元素数 4 倍，访存受限）
//   dot[64]/dot[32]         ≈ 8    （O(n³)）
//   fft[1024]/fft[256]      ≈ 5    （O(n log n)）
//   inv[32]/inv[16]         ≈ 8    （O(n³)）
//   gaussian[1000]/[100]    ≈ 10   （O(n)）
//
// 三条判据：
//   R* 比值上界：比值超过上限 = 复杂度退化（例如 dot 从 O(n³) 掉到 O(n⁴)）
//   F* 比值下界：比值过小 = 基准本身被优化掉了（编译器把循环里的计算提到循环外，
//      于是两边都变成"零成本"，比值塌到 1）。astrolabe 的 commit.avoids_backtracking
//      用的是同一思路：不加下界，基准会在"跑得飞快"的假象里失去意义。
//   C* 绝对上限：每个基准的 us/iter 不超过 docs/perf-budget.json 里记录的 10 倍。
//      只做数量级护栏（本机与 GitHub runner 实测差约 10 倍，不能当精细判据）。
//
// 用法：
//   node scripts/check_perf.mjs                  # 跑基准 + 判据（native release，约 2 分钟）
//   node scripts/check_perf.mjs --json
//   node scripts/check_perf.mjs --bench-out docs/bench-raw.txt   # 保留原始输出
//   node scripts/check_perf.mjs --reuse docs/bench-raw.txt       # 用已有输出判据，不重跑
//   node scripts/check_perf.mjs --update-ceilings                # 用本轮实测重写上限（×10）
//   node scripts/check_perf.mjs --self-test                      # 用合成输出证明判据会红
//
// 退出码：0 PASS；1 有用例红。判据结果写 docs/perf-gate.json（--json 时不写）。
import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join } from 'node:path';

const ROOT = fileURLToPath(new URL('..', import.meta.url));
const BUDGET = join(ROOT, 'docs', 'perf-budget.json');
const GATE = join(ROOT, 'docs', 'perf-gate.json');
const MOON = 'moon'; // Windows 上是 moon.exe，直接 spawn；shell:true 会触发 DEP0190

const argv = process.argv.slice(2);
const argOf = (f) => {
  const i = argv.indexOf(f);
  return i >= 0 ? argv[i + 1] : undefined;
};
const JSON_OUT = argv.includes('--json');
const UPDATE = argv.includes('--update-ceilings');
const REUSE = argOf('--reuse');
const BENCH_OUT = argOf('--bench-out');

// 默认比值与上下界；docs/perf-budget.json 里也存一份，改这里要同步改那边（--update-ceilings 会写回）。
const RATIOS = [
  { id: 'R1', num: 'ndarray.add[128x128]', den: 'ndarray.add[64x64]', expect: 4, max: 8, min: 1.5, desc: 'add 随元素数线性（128²/64² = 4）' },
  { id: 'R2', num: 'ndarray.dot[64x64]', den: 'ndarray.dot[32x32]', expect: 8, max: 16, min: 3, desc: 'dot 立方（8³ / 4³ = 8）' },
  { id: 'R3', num: 'ndarray.fft[1024]', den: 'ndarray.fft[256]', expect: 5, max: 12, min: 2, desc: 'fft n log n（4 × log1024/log256 = 5）' },
  { id: 'R4', num: 'ndarray.ifft[256] round-trip', den: 'ndarray.fft[256]', expect: 2, max: 6, min: 1.2, desc: 'ifft 往返 ≈ 1.5~2 倍单次 fft' },
  { id: 'R5', num: 'linalg.inv[32x32]', den: 'linalg.inv[16x16]', expect: 8, max: 20, min: 3, desc: 'inv 立方（8³ / 4³ = 8）' },
  { id: 'R6', num: 'linalg.svd[16x16]', den: 'linalg.svd[8x8]', expect: 8, max: 25, min: 2, desc: 'svd 立方（小尺寸受常数项影响，上界放宽）' },
  { id: 'R7', num: 'ndarray.gaussian[1000] (PRNG)', den: 'ndarray.gaussian[100] (PRNG)', expect: 10, max: 25, min: 4, desc: 'gaussian 线性（10 倍元素 = 10 倍时间）' },
];

function parseBench(text) {
  const out = new Map();
  for (const line of text.split(/\r?\n/)) {
    const m = line.match(/^(.+?) \| (\d+) \| (\d+) \| ([\d.]+)$/);
    if (!m) continue;
    out.set(m[1].trim(), { iters: Number(m[2]), totalMs: Number(m[3]), us: Number(m[4]) });
  }
  return out;
}

function evaluate(bench, budget) {
  const results = [];
  const push = (id, desc, ok, evidence) => results.push({ id, desc, ok, evidence });

  for (const r of RATIOS) {
    const a = bench.get(r.num);
    const b = bench.get(r.den);
    if (!a || !b) {
      push(r.id, `${r.desc}：${r.num} / ${r.den}`, false, { missing: [!a && r.num, !b && r.den].filter(Boolean) });
      continue;
    }
    const ratio = b.us === 0 ? Infinity : Number((a.us / b.us).toFixed(2));
    const ok = ratio <= r.max && ratio >= r.min;
    push(r.id, `${r.desc}（比值 ${r.min}~${r.max}）`, ok, {
      ratio,
      expect: r.expect,
      num: `${r.num} ${a.us}us`,
      den: `${r.den} ${b.us}us`,
    });
  }

  for (const [name, ceil] of Object.entries(budget.ceilings ?? {})) {
    const b = bench.get(name);
    if (!b) {
      push(`C:${name}`, `${name} 绝对值上限 ${ceil}us`, false, { missing: name });
      continue;
    }
    push(`C:${name}`, `${name} ≤ ${ceil}us（${Math.round(ceil / 10)}us 实测的 10 倍）`, b.us <= ceil, {
      us: b.us,
      ceiling: ceil,
    });
  }

  push('B1', `基准条目数 ≥ ${budget.min_benchmarks}`, bench.size >= (budget.min_benchmarks ?? 0), {
    benchmarks: bench.size,
    required: budget.min_benchmarks,
  });
  return results;
}

function runBench() {
  const r = spawnSync(MOON, ['run', 'bench', '--release', '--target', 'native'], {
    cwd: ROOT,
    encoding: 'utf8',
    maxBuffer: 32 * 1024 * 1024,
  });
  if (r.status !== 0) {
    console.error(`基准运行失败：\n${(r.stderr ?? '').slice(-1500)}`);
    process.exit(1);
  }
  return r.stdout ?? '';
}

const budget = existsSync(BUDGET) ? JSON.parse(readFileSync(BUDGET, 'utf8')) : { ceilings: {}, min_benchmarks: 18 };

if (argv.includes('--self-test')) {
  const base = {
    'ndarray.add[64x64]': 16.75,
    'ndarray.add[128x128]': 50,
    'ndarray.dot[32x32]': 68,
    'ndarray.dot[64x64]': 560,
    'ndarray.fft[256]': 18,
    'ndarray.fft[1024]': 40,
    'ndarray.ifft[256] round-trip': 28,
    'linalg.inv[16x16]': 17,
    'linalg.inv[32x32]': 140,
    'linalg.svd[8x8]': 15,
    'linalg.svd[16x16]': 100,
    'ndarray.gaussian[100] (PRNG)': 11.8,
    'ndarray.gaussian[1000] (PRNG)': 130,
  };
  const mk = (over = {}) => new Map(Object.entries({ ...base, ...over }).map(([k, v]) => [k, { iters: 1, totalMs: 1, us: v }]));
  const bud = {
    ceilings: { 'ndarray.dot[64x64]': 6000, 'ndarray.add[64x64]': 200 },
    min_benchmarks: 10,
  };
  const ids = (res) => res.filter((r) => !r.ok).map((r) => r.id);
  const cases = [
    ['healthy', mk(), bud, []],
    // dot 从 O(n³) 掉到 O(n⁴)：比值 80
    ['dot 复杂度退化', mk({ 'ndarray.dot[64x64]': 5400 }), bud, ['R2']],
    // 基准被优化掉：两边都近似常量，比值塌到 1.05
    ['add 被常量折叠（比值下界）', mk({ 'ndarray.add[64x64]': 47.6, 'ndarray.add[128x128]': 50 }), bud, ['R1']],
    // 绝对时间爆掉 10 倍护栏（两边同比例放大，把比值判据排除在外，只留 C）
    ['dot 绝对超限', mk({ 'ndarray.dot[64x64]': 7000, 'ndarray.dot[32x32]': 680 }), bud, ['C:ndarray.dot[64x64]']],
    // 少了一条基准：B1 与对应 C 都该红
    ['缺基准条目', mk({ 'ndarray.dot[64x64]': undefined }), bud, ['R2', 'C:ndarray.dot[64x64]']],
  ];
  let bad = 0;
  for (const [label, bench, b, want] of cases) {
    if (bench.get('ndarray.dot[64x64]') === undefined) bench.delete('ndarray.dot[64x64]');
    const got = ids(evaluate(bench, b)).sort();
    const ok = JSON.stringify(got) === JSON.stringify([...want].sort());
    if (!ok) bad++;
    console.log(`  ${ok ? 'ok  ' : 'FAIL'} self-test ${label.padEnd(24)} red=[${got.join(',')}] want=[${want.join(',')}]`);
  }
  console.log(bad === 0 ? '\nPASS: perf gate self-test' : `\nFAIL: ${bad} self-test case(s)`);
  process.exit(bad === 0 ? 0 : 1);
}

const raw = REUSE ? readFileSync(REUSE, 'utf8') : runBench();
if (BENCH_OUT && !REUSE) writeFileSync(BENCH_OUT, raw, 'utf8');
const bench = parseBench(raw);

if (bench.size === 0) {
  console.error('没有解析到任何基准行（输出格式变了？）');
  process.exit(1);
}

if (UPDATE) {
  const ceilings = {};
  for (const [name, b] of bench) ceilings[name] = Math.ceil(b.us * 10) || 1;
  const next = {
    schema: 'perf-budget@1',
    updated: new Date().toISOString().slice(0, 10),
    profile: 'moon run bench --release --target native',
    min_benchmarks: bench.size,
    ratios: RATIOS.map(({ id, num, den, expect, max, min, desc }) => ({ id, num, den, expect, max, min, desc })),
    ceilings,
    note:
      '绝对上限 = 本机实测 us/iter 的 10 倍，只做数量级护栏（本机与 GitHub runner 实测差约 10 倍）。' +
      '真正守的是同轮比值：比值上界抓复杂度退化，比值下界抓"基准被优化掉"。',
  };
  writeFileSync(BUDGET, `${JSON.stringify(next, null, 2)}\n`, 'utf8');
  console.log(`已更新 ${'docs/perf-budget.json'}：${bench.size} 条上限`);
}

const results = evaluate(bench, budget);
const failed = results.filter((r) => !r.ok);

if (!JSON_OUT) {
  for (const r of results) {
    // 通过时也打印实测值：否则 CI 上"全绿"只是一行 PASS，事后无法复核比值是否贴边。
    const e = r.evidence ?? {};
    const measured =
      e.ratio !== undefined
        ? `  → ${e.ratio}`
        : e.us !== undefined
          ? `  → ${e.us}us`
          : e.benchmarks !== undefined
            ? `  → ${e.benchmarks}`
            : '';
    console.log(`  ${r.ok ? 'ok  ' : 'FAIL'} ${r.id.padEnd(28)} ${r.desc}${measured}`);
    if (!r.ok) console.log(`        ${JSON.stringify(e)}`);
  }
  console.log(
    failed.length === 0
      ? `\n=== perf gate: PASS · ${bench.size} 基准 · ${results.length} 判据 ===`
      : `\n=== perf gate: FAIL · ${failed.map((r) => r.id).join(', ')} ===`,
  );
}

const snapshot = {
  schema: 'perf-gate@1',
  updated: new Date().toISOString().slice(0, 10),
  profile: 'moon run bench --release --target native',
  machine: process.platform,
  benchmarks: bench.size,
  checks: results.map((r) => ({ id: r.id, ok: r.ok, evidence: r.evidence })),
  ok: failed.length === 0,
};
if (JSON_OUT) console.log(JSON.stringify(snapshot, null, 2));
else writeFileSync(GATE, `${JSON.stringify(snapshot, null, 2)}\n`, 'utf8');

if (failed.length > 0) process.exitCode = 1;