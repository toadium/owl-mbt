/**
 * 控制卡（control card）——把质量指标从「每次发版手改 20 处文档」变成可审计的闭环。
 *
 * 设计原则（对应 docs/control-loop.md）：
 *  1. 目标与阈值只有一份机器可读副本（docs/quality-ledger.json），改阈值必须留下 diff。
 *  2. 传感器值由外部命令提供；脚本不猜、不补，传感器缺失时明确标注 unavailable。
 *  3. 台账里的每个覆盖率缺口都有 owner 与 review_by；到期未清即失败（防止缺口永久化）。
 *  4. 缺口逐个文件与覆盖率报告对账，且缺口之和必须等于总缺口——证据链自洽。
 *
 * 用法：
 *   node scripts/control_card.mjs
 *   node scripts/control_card.mjs --coverage cov.full.txt --tests 829 --mutation 84/84 \
 *        --docs-failed 0 --pages-checks 62
 *   node scripts/control_card.mjs --coverage cov.full.txt --json
 */
import { readFileSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join, resolve } from 'node:path';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const DEFAULT_LEDGER = join(ROOT, 'docs', 'quality-ledger.json');
const ALLOWED_CLASSES = new Set([
  'undiagnosed',
  'language_exhaustive',
  'defensive_unreachable',
]);
const COVERAGE_RED_LINE = 90;
// The coverage gate counts only the library packages; bench / examples /
// playground are excluded (they are shipping-free drivers with 0 coverage).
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
  const out = { json: false };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--json') out.json = true;
    else if (a === '--ledger') out.ledger = argv[++i];
    else if (a === '--coverage') out.coverage = argv[++i];
    else if (a === '--tests') out.tests = Number(argv[++i]);
    else if (a === '--mutation') {
      const [k, t] = String(argv[++i]).split('/');
      out.mutation = { killed: Number(k), total: Number(t) };
    } else if (a === '--docs-failed') out.docsFailed = Number(argv[++i]);
    else if (a === '--pages-checks') out.pagesChecks = Number(argv[++i]);
    else throw new Error('unknown argument: ' + a);
  }
  return out;
}

function semver(s) {
  const m = /^(\d+)\.(\d+)\.(\d+)$/.exec(String(s).trim());
  if (!m) return null;
  return [Number(m[1]), Number(m[2]), Number(m[3])];
}

function cmpSemver(a, b) {
  for (let i = 0; i < 3; i++) {
    if (a[i] !== b[i]) return a[i] - b[i];
  }
  return 0;
}

const failures = [];
const warnings = [];
const fail = (msg) => failures.push(msg);

function main() {
  const args = parseArgs(process.argv.slice(2));
  const ledgerPath = args.ledger ? resolve(args.ledger) : DEFAULT_LEDGER;
  if (!existsSync(ledgerPath)) {
    console.error('FAIL: ledger file is missing: ' + ledgerPath);
    process.exit(1);
  }
  const ledger = JSON.parse(readFileSync(ledgerPath, 'utf8'));
  const mod = readFileSync(join(ROOT, 'moon.mod'), 'utf8');
  const versionMatch = /version\s*=\s*"([^"]+)"/.exec(mod);
  const version = versionMatch ? versionMatch[1] : '';
  const current = semver(version);

  // ---- 1. 台账结构 ----
  if (ledger.schema !== 1) fail('ledger.schema must be 1');
  if (!Array.isArray(ledger.gaps)) {
    fail('ledger.gaps must be an array');
  }
  // gaps 可以为空（0.3.42 起 core 已 100%），但空台账必须由「基线全覆盖」背书，
  // 否则删掉 gaps 就能过门禁。
  if (ledger.gaps.length === 0) {
    const baselineCoverage = ledger.baseline && ledger.baseline.coverage;
    if (!baselineCoverage || baselineCoverage.covered !== baselineCoverage.total) {
      fail('ledger.gaps is empty but baseline coverage is not 100%');
    }
  }
  const t = ledger.targets || {};
  if (!(t.coverage_pct_min >= COVERAGE_RED_LINE)) {
    fail(`targets.coverage_pct_min must stay >= ${COVERAGE_RED_LINE} (goal drift)`);
  }
  if (t.mutation_killed_ratio !== 1.0) {
    fail('targets.mutation_killed_ratio must stay 1.0 (no surviving mutants)');
  }
  if (t.docs_failed_max !== 0) fail('targets.docs_failed_max must stay 0');
  if (!(t.tests_min > 0)) fail('targets.tests_min must be positive');

  // ---- 2. 缺口条目 ----
  const rows = [];
  let expectedUncovered = 0;
  for (const g of ledger.gaps || []) {
    const where = g && g.file ? g.file : '<missing file>';
    if (!g || typeof g.file !== 'string') fail(`gap entry without file: ${JSON.stringify(g)}`);
    if (!Number.isInteger(g.covered) || !Number.isInteger(g.total) || g.covered > g.total) {
      fail(`${where}: covered/total must be integers with covered <= total`);
    }
    if (!Number.isInteger(g.covered) || !Number.isInteger(g.total)) continue;
    if (!ALLOWED_CLASSES.has(g.class)) {
      fail(`${where}: class "${g.class}" is not one of ${[...ALLOWED_CLASSES].join(', ')}`);
    }
    if (!g.owner) fail(`${where}: owner is required`);
    const reviewBy = semver(g.review_by);
    if (!reviewBy) {
      fail(`${where}: review_by must be a semver, got "${g.review_by}"`);
    } else if (current && cmpSemver(reviewBy, current) <= 0) {
      fail(
        `${where}: gap expired (review_by ${g.review_by} <= current ${version}) — ` +
          'fix it, or re-classify with a new review_by and say why',
      );
    }
    if (!g.action) fail(`${where}: action is required (what happens when the threshold breaks)`);
    expectedUncovered += g.total - g.covered;
    rows.push(g);
  }

  // ---- 3. 基线单调性 ----
  const b = ledger.baseline || {};
  if (b.tests_per_backend !== undefined && b.tests_per_backend < t.tests_min) {
    fail(`baseline.tests_per_backend (${b.tests_per_backend}) < targets.tests_min (${t.tests_min})`);
  }

  // ---- 4. 传感值与台账对账 ----
  let coverageFromReport = null;
  if (args.coverage) {
    const p = resolve(args.coverage);
    if (!existsSync(p)) {
      fail(`coverage report not found: ${p}`);
    } else {
      coverageFromReport = new Map();
      const text = readFileSync(p, 'utf8');
      for (const line of text.split(/\r?\n/)) {
        const m = /^\s*([\w./\\-]+\.mbt):\s*(\d+)\/(\d+)\s*$/.exec(line);
        if (!m) continue;
        const rel = m[1].replace(/\\/g, '/');
        const pkg = rel.split('/')[0];
        if (!CORE_PACKAGES.has(pkg)) continue;
        coverageFromReport.set(rel, [Number(m[2]), Number(m[3])]);
      }
      for (const g of rows) {
        const measured = coverageFromReport.get(g.file.replace(/\\/g, '/'));
        if (!measured) {
          fail(`${g.file}: listed in ledger but absent from the coverage report`);
          continue;
        }
        if (measured[0] !== g.covered || measured[1] !== g.total) {
          fail(
            `${g.file}: sensor drift — ledger says ${g.covered}/${g.total}, ` +
              `report says ${measured[0]}/${measured[1]}`,
          );
        }
      }
      const totalCovered = [...coverageFromReport.values()].reduce((s, v) => s + v[0], 0);
      const totalUnits = [...coverageFromReport.values()].reduce((s, v) => s + v[1], 0);
      const core = ledger.baseline.coverage;
      if (core) {
        if (totalCovered !== core.covered || totalUnits !== core.total) {
          fail(
            `core totals drift — baseline says ${core.covered}/${core.total}, ` +
              `report sums to ${totalCovered}/${totalUnits}`,
          );
        }
        if (expectedUncovered !== core.total - core.covered) {
          fail(
            `evidence chain broken — gaps account for ${expectedUncovered} uncovered units, ` +
              `but baseline implies ${core.total - core.covered}`,
          );
        }
      }
    }
  } else {
    warnings.push('coverage sensor not supplied (--coverage): gap numbers are unverified');
  }

  if (args.tests !== undefined) {
    if (args.tests < t.tests_min) {
      fail(`tests dropped to ${args.tests} (targets.tests_min = ${t.tests_min})`);
    }
    if (b.tests_per_backend !== undefined && args.tests !== b.tests_per_backend) {
      fail(
        `tests drift — baseline says ${b.tests_per_backend}, sensor says ${args.tests}; ` +
          'update docs/quality-ledger.json deliberately',
      );
    }
  } else {
    warnings.push('tests sensor not supplied (--tests)');
  }

  if (args.mutation) {
    const ratio = args.mutation.total === 0 ? 0 : args.mutation.killed / args.mutation.total;
    if (ratio < t.mutation_killed_ratio) {
      fail(`mutation ${args.mutation.killed}/${args.mutation.total} is below target 1.0`);
    }
    if (b.mutation && (args.mutation.killed !== b.mutation.killed || args.mutation.total !== b.mutation.total)) {
      fail(
        `mutation drift — baseline says ${b.mutation.killed}/${b.mutation.total}, ` +
          `sensor says ${args.mutation.killed}/${args.mutation.total}`,
      );
    }
  } else {
    warnings.push('mutation sensor not supplied (--mutation)');
  }

  if (args.docsFailed !== undefined && args.docsFailed > t.docs_failed_max) {
    fail(`docs assertions failed: ${args.docsFailed} > ${t.docs_failed_max}`);
  }
  if (args.pagesChecks !== undefined && args.pagesChecks < t.pages_checks_min) {
    fail(`pages checks dropped to ${args.pagesChecks} < ${t.pages_checks_min}`);
  }

  // ---- 5. 输出 ----
  const byClass = {};
  for (const g of rows) {
    byClass[g.class] = byClass[g.class] || { files: 0, units: 0 };
    byClass[g.class].files += 1;
    byClass[g.class].units += g.total - g.covered;
  }
  const report = {
    version,
    targets: t,
    baseline: b,
    gaps: {
      files: rows.length,
      uncovered_units: expectedUncovered,
      by_class: byClass,
      expired: rows
        .filter((g) => {
          const v = semver(g.review_by);
          return v && current && cmpSemver(v, current) <= 0;
        })
        .map((g) => g.file),
    },
    warnings,
    failures,
    verdict: failures.length === 0 ? 'PASS' : 'FAIL',
  };

  if (args.json) {
    console.log(JSON.stringify(report, null, 2));
  } else {
    console.log('=== control card ===');
    console.log(`version            ${version || '<unknown>'}`);
    console.log(`coverage floor     >= ${t.coverage_pct_min}% (baseline ${b.coverage ? ((b.coverage.covered / b.coverage.total) * 100).toFixed(1) : '?'}%)`);
    console.log(`tests floor        >= ${t.tests_min} (baseline ${b.tests_per_backend ?? '?'})`);
    console.log(`mutation           ${b.mutation ? b.mutation.killed + '/' + b.mutation.total : '?'} (target 1.0)`);
    console.log(`docs failures      <= ${t.docs_failed_max}`);
    console.log(`pages checks       >= ${t.pages_checks_min}`);
    console.log(
      `known gaps         ${rows.length} files / ${expectedUncovered} units ` +
        `(${Object.entries(byClass)
          .map(([k, v]) => `${k}: ${v.files}f/${v.units}u`)
          .join(', ')})`,
    );
    for (const w of warnings) console.log('WARN  ' + w);
    for (const f of failures) console.log('FAIL  ' + f);
    console.log(`=== control card: ${report.verdict} ===`);
  }
  process.exit(failures.length === 0 ? 0 : 1);
}

main();