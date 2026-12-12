#!/usr/bin/env node
// check_release_ready.mjs — 发布前总闸：把单点门禁串成一条可复现的清单。
//
// 为什么需要：单点门禁各自都能跑，但"发版前到底该跑哪些"一直散在文档里，漏掉哪一步没人知道。
// 这里给出一条固定顺序的清单，每步打印 ok/FAIL 与耗时，任何一步红就整体红。
//
// 用法：
//   node scripts/check_release_ready.mjs                # 全量（含覆盖率矩阵 / 性能 / 变异，约 1-2 小时）
//   node scripts/check_release_ready.mjs --skip-slow    # 只跑快步骤（约 3 分钟）
//   node scripts/check_release_ready.mjs --online       # 额外验证 registry 上的版本（PUB1–PUB6）
//   node scripts/check_release_ready.mjs --only docs,package
//   node scripts/check_release_ready.mjs --json
//
// 退出码：0 全过；1 有失败步骤。
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = fileURLToPath(new URL('..', import.meta.url));
const argv = process.argv.slice(2);
const SKIP_SLOW = argv.includes('--skip-slow');
const ONLINE = argv.includes('--online');
const JSON_OUT = argv.includes('--json');
const ONLY = (() => {
  const i = argv.indexOf('--only');
  return i >= 0 ? new Set(argv[i + 1].split(',').map((s) => s.trim())) : null;
})();

// slow: 分钟级；online: 需要网络且依赖 registry 状态
const STEPS = [
  { id: 'fmt', desc: 'moon fmt --check（格式）', cmd: ['moon', 'fmt', '--check'] },
  { id: 'check', desc: 'moon check --deny-warn --target all（四后端类型检查）', cmd: ['moon', 'check', '--deny-warn', '--target', 'all'] },
  { id: 'docs', desc: 'docs 一致性（A1–A7）', cmd: ['node', 'scripts/check_docs.mjs'] },
  { id: 'pages', desc: 'Pages 演示自检（62 checks）', cmd: ['node', 'scripts/check_pages.mjs'] },
  { id: 'package', desc: '打包门禁 PKG1–PKG9', cmd: ['node', 'scripts/check_package.mjs'] },
  { id: 'coverage', desc: '覆盖率门禁（native，core ≥ 99.9% + ledger baseline）', cmd: ['node', 'scripts/check_coverage.mjs', '--cov-out', 'cov.full.txt'], keep: 'cov.full.txt' },
  { id: 'ledger', desc: '控制卡对账（ledger vs 覆盖率报告）', cmd: ['node', 'scripts/control_card.mjs', '--coverage', 'cov.full.txt'], dependsOn: 'coverage' },
  { id: 'covmatrix', desc: '四后端覆盖率矩阵（逐文件 100%，例外须登记）', cmd: ['node', 'scripts/check_coverage_matrix.mjs'], slow: true },
  { id: 'perf', desc: '性能门禁（同轮比值 + 数量级上限）', cmd: ['node', 'scripts/check_perf.mjs'], slow: true },
  { id: 'mutation', desc: '变异测试（129 个变异体必须全杀）', cmd: ['node', 'scripts/mutation_test.mjs'], slow: true },
  { id: 'state', desc: '状态向量快照（硬约束 C1–C7 + 成熟度自判）', cmd: ['node', 'scripts/state_vector.mjs'] },
  { id: 'published', desc: '发布后验证 PUB1–PUB6（registry 上真有这个版本）', cmd: ['node', 'scripts/verify_published.mjs'], online: true },
];

const selected = STEPS.filter((s) => {
  if (ONLY) return ONLY.has(s.id);
  if (s.online && !ONLINE) return false;
  if (s.slow && SKIP_SLOW) return false;
  return true;
});

const results = [];
const done = new Set();
for (const s of selected) {
  if (s.dependsOn && !done.has(s.dependsOn)) {
    results.push({ id: s.id, desc: s.desc, ok: false, skipped: true, reason: `依赖 ${s.dependsOn} 未执行` });
    continue;
  }
  const t0 = Date.now();
  const r = spawnSync(s.cmd[0], s.cmd.slice(1), { cwd: ROOT, stdio: JSON_OUT ? 'pipe' : 'inherit', encoding: 'utf8' });
  const ms = Date.now() - t0;
  const ok = r.status === 0;
  results.push({ id: s.id, desc: s.desc, ok, ms, exit: r.status });
  if (ok) done.add(s.id);
  if (!JSON_OUT) console.log(`  ${ok ? 'ok  ' : 'FAIL'} ${s.id.padEnd(10)} ${(ms / 1000).toFixed(1)}s  ${s.desc}`);
}

const failed = results.filter((r) => !r.ok);
if (JSON_OUT) {
  console.log(JSON.stringify({ steps: results, ok: failed.length === 0 }, null, 2));
} else {
  const total = results.reduce((a, r) => a + (r.ms ?? 0), 0);
  console.log(
    failed.length === 0
      ? `\n=== release ready: PASS · ${results.length} 步 · ${(total / 1000).toFixed(1)}s ===`
      : `\n=== release ready: FAIL · ${failed.map((r) => r.id).join(', ')} ===`,
  );
}
process.exit(failed.length === 0 ? 0 : 1);