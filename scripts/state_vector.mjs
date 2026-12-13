#!/usr/bin/env node
// state_vector.mjs — 质量状态向量快照（docs/quality-state.md 的可执行部分）。
//
// 设计原则（与 docs/control-loop.md、docs/quality-state.md 同源）：
//  1. 传感器值必须由外部命令产生；脚本不跑重活、不猜、不补。缺传感器就标 unavailable。
//  2. 输出必须可复算：同样的输入产出同样的 JSON（不写时间戳），便于 diff 与审计。
//  3. 判定只有两种：硬约束合取（任一越界即 FAIL）与偏序单调性（逐分量不劣化），
//     不使用加权健康度 H——权重不可辩护，且单指标可被撬动（见 quality-state.md §2）。
//  4. 成熟度等级由「文件事实 + 门禁接线」推出，不由人填写，避免自评通胀。
//
// 用法：
//   node scripts/state_vector.mjs                       # 读 docs/coverage.json + cov.full.txt（若存在）
//   node scripts/state_vector.mjs --mutation 129/129 --docs-failed 0 --pages-checks 62
//   node scripts/state_vector.mjs --tests 888 --out docs/state-vector.json
//   node scripts/state_vector.mjs --json
//   node scripts/state_vector.mjs --dry-run             # 只打印，不写文件
//
// 退出码：0 硬约束全过；1 任一硬约束失败。

import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join, resolve } from 'node:path';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const CORE_PACKAGES = new Set([
  'algodiff',
  'compute',
  'core',
  'linalg',
  'maths',
  'misc',
  'ndarray',
  'neural',
  'optimise',
  'sparse',
  'stats',
]);

function parseArgs(argv) {
  const out = { json: false, dryRun: false, out: 'docs/state-vector.json' };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--json') out.json = true;
    else if (a === '--dry-run') out.dryRun = true;
    else if (a === '--out') out.out = argv[++i];
    else if (a === '--coverage') out.coverage = argv[++i];
    else if (a === '--tests') out.tests = Number(argv[++i]);
    else if (a === '--docs-failed') out.docsFailed = Number(argv[++i]);
    else if (a === '--pages-checks') out.pagesChecks = Number(argv[++i]);
    else if (a === '--feedback-ms') out.feedbackMs = Number(argv[++i]);
    else if (a === '--mutation') {
      const [k, t] = String(argv[++i]).split('/');
      out.mutation = { killed: Number(k), total: Number(t) };
    } else {
      throw new Error('unknown argument: ' + a);
    }
  }
  return out;
}

const read = (rel) => readFileSync(join(ROOT, rel), 'utf8');
const readIf = (rel) => (existsSync(join(ROOT, rel)) ? read(rel) : null);
const pct = (c, t) => (t === 0 ? 0 : Number(((c / t) * 100).toFixed(2)));

function semver(s) {
  const m = /^(\d+)\.(\d+)\.(\d+)$/.exec(String(s).trim());
  return m ? [Number(m[1]), Number(m[2]), Number(m[3])] : null;
}
const cmp = (a, b) => a[0] - b[0] || a[1] - b[1] || a[2] - b[2];

function coreTotalsFromReport(path) {
  const text = readFileSync(path, 'utf8');
  let covered = 0;
  let total = 0;
  let files = 0;
  for (const line of text.split(/\r?\n/)) {
    const m = /^\s*([\w./\\-]+\.mbt):\s*(\d+)\/(\d+)\s*$/.exec(line);
    if (!m) continue;
    const rel = m[1].replace(/\\/g, '/');
    if (!CORE_PACKAGES.has(rel.split('/')[0])) continue;
    covered += Number(m[2]);
    total += Number(m[3]);
    files += 1;
  }
  return { covered, total, files };
}

// ---- 成熟度：由文件事实判定，不由人填写 ----
function detectMaturity(state) {
  const ci = [readIf('.github/workflows/ci.yml') ?? '', readIf('.github/workflows/pages.yml') ?? ''].join('\n');
  const workflows = ['ci.yml', 'pages.yml']
    .map((f) => readIf(`.github/workflows/${f}`) ?? '')
    .join('\n');
  const scheduled = /^\s*schedule:/m.test(workflows);
  const hasLedger = existsSync(join(ROOT, 'docs/quality-ledger.json'));
  const hasLoopDoc = existsSync(join(ROOT, 'docs/control-loop.md'));
  const hasCoverageGate = /node scripts\/check_coverage\.mjs/.test(ci);
  const hasMutationGate = /node scripts\/mutation_test\.mjs/.test(ci);
  const hasControlCard = /node scripts\/control_card\.mjs/.test(ci);
  const hasReleaseGate = existsSync(join(ROOT, 'scripts/check_release_ready.mjs'));
  const hasStateGate = /\bid:\s*'state'/.test(
    readIf('scripts/check_release_ready.mjs') ?? '',
  );
  // 空台账也算「全部带 review_by」（真空满足）：0.3.42 起 core 100%，没有缺口可登记。
  const gapsDated =
    state.gaps.expired.length === 0 && state.gaps.undated.length === 0;
  const hasForecast = existsSync(join(ROOT, 'docs/quality-forecast.json'));

  const evidence = [];
  let level = 1;
  if (hasLedger && hasLoopDoc) {
    level = 2;
    evidence.push('L2: docs/control-loop.md（分层规范）+ docs/quality-ledger.json（准入准出判据）');
  }
  if (level >= 2 && hasCoverageGate && hasMutationGate) {
    level = 3;
    evidence.push('L3: CI 接线 check_coverage.mjs + mutation_test.mjs（度量可见且有基础门禁）');
  }
  if (level >= 3 && hasControlCard && hasReleaseGate && hasStateGate && gapsDated) {
    level = 4;
    evidence.push(
      'L4: control_card（台账对账）+ check_release_ready（固定清单）+ state_vector（状态快照），缺口全部带 review_by',
    );
  }
  const l5 = [
    {
      item: '故障注入常态化',
      done: scheduled && /mutation_test\.mjs/.test(workflows),
      how_to_verify: '存在 schedule 触发的变异/故障注入工作流（当前 mutation 只能手工或手动触发）',
    },
    {
      item: '质量可预测',
      done: hasForecast,
      how_to_verify: '存在 docs/quality-forecast.json：用历史版本缺陷/缺口趋势预测下一版本，并与实测对账',
    },
    {
      item: '测试组合自主优化',
      done: null,
      how_to_verify: '门禁能依据风险自动调整执行集（如按 diff 选回归集），且选择结果可被审计',
    },
  ];
  if (level >= 4 && l5.every((x) => x.done === true)) {
    level = 5;
    evidence.push('L5: 故障注入常态化 + 质量预测 + 测试组合自优化三项齐备');
  }
  return {
    level,
    name: ['', '随机型', '规范型', '度量型', '闭环型', '自适应型'][level],
    evidence,
    to_next:
      level >= 4
        ? l5.filter((x) => x.done !== true).map((x) => ({ item: x.item, how_to_verify: x.how_to_verify }))
        : [],
  };
}

function main() {
  const args = parseArgs(process.argv.slice(2));

  const modVersion = /version\s*=\s*"([^"]+)"/.exec(read('moon.mod'))?.[1] ?? '';
  const current = semver(modVersion);
  const ledger = JSON.parse(read('docs/quality-ledger.json'));
  const targets = ledger.targets ?? {};
  const baseline = ledger.baseline ?? {};

  // ---- 传感器：覆盖率 ----
  const covPath = args.coverage ? resolve(args.coverage) : join(ROOT, 'cov.full.txt');
  let coverage = null;
  let coverageSource = 'unavailable';
  if (existsSync(covPath)) {
    coverage = coreTotalsFromReport(covPath);
    coverageSource = 'cov.full.txt';
  } else {
    const snapshot = readIf('docs/coverage.json');
    if (snapshot) {
      const j = JSON.parse(snapshot);
      if (Number.isInteger(j.covered) && Number.isInteger(j.total)) {
        coverage = { covered: j.covered, total: j.total, files: null };
        coverageSource = 'docs/coverage.json';
      }
    }
  }

  // ---- 传感器：测试 / 变异 / 文档 / 展示页 ----
  const covSnapshot = JSON.parse(readIf('docs/coverage.json') ?? '{}');
  const tests = args.tests ?? covSnapshot.tests ?? baseline.tests_per_backend ?? null;
  const testsSource = args.tests != null ? 'cli' : covSnapshot.tests != null ? 'docs/coverage.json' : 'ledger.baseline';
  const mutationSnapshot = JSON.parse(readIf('docs/mutation-checks.json') ?? '{}');
  const mutation = args.mutation
    ? { killed: args.mutation.killed, total: args.mutation.total, source: 'cli', version: modVersion }
    : Number.isInteger(mutationSnapshot.killed) && Number.isInteger(mutationSnapshot.total)
      ? {
          killed: mutationSnapshot.killed,
          total: mutationSnapshot.total,
          source: 'docs/mutation-checks.json',
          version: mutationSnapshot.version ?? null,
        }
      : baseline.mutation
        ? { ...baseline.mutation, source: 'ledger.baseline', version: null }
        : null;
  // 「本轮验证」= 变异快照版本与当前版本一致；跨版本复用一律降级为未验证
  const mutationVerified = Boolean(mutation && mutation.version === modVersion);
  const docsSnapshot = JSON.parse(readIf('docs/docs-checks.json') ?? '{}');
  const pagesSnapshot = JSON.parse(readIf('docs/pages-checks.json') ?? '{}');
  const docsFailed = args.docsFailed ?? (Number.isInteger(docsSnapshot.failed) ? docsSnapshot.failed : null);
  const pagesChecks = args.pagesChecks ?? (Number.isInteger(pagesSnapshot.checks) ? pagesSnapshot.checks : null);
  const docsSource = args.docsFailed != null ? 'cli' : docsFailed != null ? 'docs/docs-checks.json' : 'unavailable';
  const pagesSource =
    args.pagesChecks != null ? 'cli' : pagesChecks != null ? 'docs/pages-checks.json' : 'unavailable';

  // ---- 缺口台账 ----
  const gaps = Array.isArray(ledger.gaps) ? ledger.gaps : [];
  const expired = [];
  const undated = [];
  let uncoveredUnits = 0;
  for (const g of gaps) {
    uncoveredUnits += (g.total ?? 0) - (g.covered ?? 0);
    const rv = semver(g.review_by);
    if (!rv) undated.push(g.file);
    else if (current && cmp(rv, current) <= 0) expired.push(`${g.file} (review_by ${g.review_by})`);
  }

  // ---- 状态分量 ----
  const coveragePct = coverage ? pct(coverage.covered, coverage.total) : null;
  const mutationRatio = mutation && mutation.total > 0 ? mutation.killed / mutation.total : null;

  const components = {
    p: {
      name: '测试通过率',
      kind: 'leading',
      value: tests != null && covSnapshot.failed != null ? Number((1 - covSnapshot.failed / tests).toFixed(4)) : null,
      unit: 'ratio',
      source: testsSource,
      note: '恒为 1 是门禁的结果，不是信息量；本仓库只用它做布尔判据',
    },
    c_delta: {
      name: '变更覆盖率',
      kind: 'leading',
      available: false,
      reason:
        'MoonBit 覆盖率报告只给单元级聚合，moon test --enable-coverage 无 per-test 归因，无法把覆盖落到 diff；强行计算是伪精度',
      substitute: '评审项：新增分支必须带对应用例与变异点（defects.md 模板强制）',
    },
    d: {
      name: '缺陷密度',
      kind: 'lagging',
      available: false,
      reason: '单人维护、样本少、分母（代码行）稳定，千行缺陷数没有统计意义；台账条目数只做记录',
    },
    e: {
      name: '缺陷逃逸率',
      kind: 'lagging',
      available: false,
      reason: '本库无线上流量，逃逸率的分母（上线后缺陷总数）不存在',
      proxy: {
        name: '变异存活率',
        value: mutationRatio == null ? null : Number((1 - mutationRatio).toFixed(4)),
        unit: 'ratio',
        source: mutation?.source ?? 'unavailable',
        limitation: '只覆盖变异点代表的缺陷族（守卫/边界/轴语义），不等于真实逃逸；不得单独作为放行依据',
      },
    },
    tau: {
      name: '缺陷平均修复时长',
      kind: 'lagging',
      available: false,
      reason: '无 issue 时间戳流水；以 defects.md 里「登记 → 回归锁定」的版本间隔近似，仅记录',
    },
    t_fb: {
      name: '反馈时长',
      kind: 'leading',
      value_ms: args.feedbackMs ?? null,
      unit: 'ms',
      source: args.feedbackMs != null ? 'cli' : 'unavailable',
      note: '不设红线：本机与 GitHub runner 实测差约 10 倍（与 perf 门禁同一教训），只做趋势记录',
    },
    f: {
      name: '不稳定用例率',
      kind: 'noise',
      value: null,
      unit: 'ratio',
      source: 'unavailable',
      note: '四后端同源、PRNG 测试固定种子，历史未见 flaky；变异体的 SKIPPED 视为失败（mutation 门禁已覆盖）',
    },
  };

  // ---- 硬约束：合取，任一越界即 FAIL ----
  const constraints = [];
  const add = (id, desc, ok, actual, source, verified = true) =>
    constraints.push({ id, desc, ok, actual, source, verified: ok === null ? false : verified });

  add(
    'C1',
    `每后端测试数 ≥ ${targets.tests_min} 且不低于基线 ${baseline.tests_per_backend}`,
    tests != null && tests >= (targets.tests_min ?? 0) && tests >= (baseline.tests_per_backend ?? 0),
    tests,
    testsSource,
  );
  add(
    'C2',
    `核心覆盖率 ≥ ${targets.coverage_pct_min}% 且不低于基线 ${baseline.coverage?.covered}/${baseline.coverage?.total}`,
    coverage != null &&
      coveragePct >= (targets.coverage_pct_min ?? 100) &&
      coverage.covered >= (baseline.coverage?.covered ?? 0) &&
      coverage.total === (baseline.coverage?.total ?? coverage.total),
    coverage ? `${coverage.covered}/${coverage.total} = ${coveragePct}%` : null,
    coverageSource,
  );
  add(
    'C3',
    `变异分数 = ${targets.mutation_killed_ratio}（survived / skipped 均算失败）`,
    mutationRatio != null && mutationRatio >= (targets.mutation_killed_ratio ?? 1),
    mutation ? `${mutation.killed}/${mutation.total}` : null,
    mutation?.source ?? 'unavailable',
    mutationVerified,
  );
  add(
    'C4',
    `文档断言失败数 ≤ ${targets.docs_failed_max}`,
    docsFailed != null ? docsFailed <= (targets.docs_failed_max ?? 0) : null,
    docsFailed,
    docsSource,
  );
  add(
    'C5',
    `展示页自检 ≥ ${targets.pages_checks_min} 项`,
    pagesChecks != null ? pagesChecks >= (targets.pages_checks_min ?? 0) : null,
    pagesChecks,
    pagesSource,
  );
  add(
    'C6',
    '缺口全部带 review_by 且未到期',
    expired.length === 0 && undated.length === 0,
    `${gaps.length} files / ${uncoveredUnits} units${expired.length ? `, expired: ${expired.join('; ')}` : ''}`,
    'docs/quality-ledger.json',
  );
  add(
    'C7',
    '证据链自洽：缺口单元之和 = 基线蕴含的未覆盖单元',
    coverage != null && baseline.coverage != null
      ? uncoveredUnits === baseline.coverage.total - baseline.coverage.covered
      : null,
    coverage != null ? `${uncoveredUnits} vs ${baseline.coverage.total - baseline.coverage.covered}` : null,
    'docs/quality-ledger.json + ' + coverageSource,
  );

  const failed = constraints.filter((c) => c.ok === false);
  const unverified = constraints
    .filter((c) => c.verified === false || c.ok === null)
    .map((c) => c.id);

  const state = {
    schema: 'state-vector@1',
    name: 'walkzzz/owl_mbt',
    version: modVersion,
    components,
    gaps: {
      files: gaps.length,
      uncovered_units: uncoveredUnits,
      expired,
      undated,
    },
    constraints,
    maturity: null,
  };
  state.maturity = detectMaturity(state);

  const verdict = failed.length > 0 ? 'FAIL' : 'PASS';
  const report = {
    ...state,
    verdict,
    verdict_note:
      verdict === 'FAIL'
        ? '硬约束不满足：先修实现或补测试，不允许改阈值或断言'
        : unverified.length > 0
          ? `硬约束全过，但 ${unverified.join('/')} 缺传感器（未验证，不得当作已通过）`
          : '硬约束全过且传感器齐备',
    provenance: {
      read: [
        'moon.mod',
        'docs/quality-ledger.json',
        existsSync(covPath) ? 'cov.full.txt' : 'docs/coverage.json',
        ...['docs/docs-checks.json', 'docs/pages-checks.json', 'docs/mutation-checks.json'].filter(
          (f) => existsSync(join(ROOT, f)),
        ),
        'scripts/check_release_ready.mjs',
        '.github/workflows/ci.yml',
      ],
      note: '本脚本不执行 moon 命令；传感器由 check_coverage / check_docs / check_pages / mutation_test 提供',
    },
  };

  if (args.json) {
    console.log(JSON.stringify(report, null, 2));
  } else {
    console.log('=== state vector ===');
    console.log(`version     ${modVersion}`);
    console.log(
      `coverage    ${coverage ? `${coverage.covered}/${coverage.total} = ${coveragePct}%` : '<unavailable>'}` +
        `${coverageSource !== 'unavailable' ? ` (${coverageSource})` : ''}`,
    );
    console.log(`tests       ${tests ?? '<unavailable>'} (${testsSource})`);
    console.log(
      `mutation    ${mutation ? `${mutation.killed}/${mutation.total}` : '<unavailable>'} ` +
        `(${mutation?.source ?? 'unavailable'}${mutation && !mutationVerified ? ' · 未在本轮验证' : ''})`,
    );
    console.log(
      `gaps        ${gaps.length} files / ${uncoveredUnits} units` +
        `${expired.length ? ` · EXPIRED ${expired.join(', ')}` : ''}`,
    );
    console.log(`maturity    L${state.maturity.level} ${state.maturity.name}`);
    for (const c of constraints) {
      const mark = c.ok === false ? 'FAIL' : c.verified === false ? 'UNV ' : c.ok === true ? 'ok  ' : 'N/A ';
      console.log(`  ${mark} ${c.id} ${c.actual ?? '-'} · ${c.desc}`);
    }
    console.log(`=== state vector: ${verdict} ===`);
    if (report.verdict_note && verdict === 'PASS' && unverified.length) {
      console.log('note  ' + report.verdict_note);
    }
  }

  if (!args.dryRun) {
    writeFileSync(join(ROOT, args.out), JSON.stringify(report, null, 2) + '\n', 'utf8');
  }
  process.exit(failed.length === 0 ? 0 : 1);
}

main();