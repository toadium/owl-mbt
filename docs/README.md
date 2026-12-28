# 文档地图（docs/）

> 版本：**0.4.0** · 本文件是 `docs/` 的入口：每份文档负责什么、数字从哪来、什么时候必须改。
> 规则：**数字只有一份真相源**。文档里出现的测试数 / 覆盖率 / 变异数，必须能从下面「复算命令」原样跑出来；跑不出来就改文档，不许改断言。

## 1. 读哪份、什么时候读

| 文档 | 回答什么问题 | 什么时候必须更新 |
| --- | --- | --- |
| [assessment.md](assessment.md) | 逐版本工程评估：门禁实测数据、指标漂移修正、本轮增强了什么 | 每个版本的收尾提交 |
| [release.md](release.md) | 发布清单：发什么、按什么顺序跑 12 步门禁、`moon publish` 之后还要做什么、失败怎么分类 | 门禁步骤或发布流程变化时 |
| [defects.md](defects.md) | 缺陷台账：缺陷 → 根因 → 修复 → 回归资产 → 后续项 | 每次修缺陷（含"诚实标注未修"） |
| [quality-ledger.json](quality-ledger.json) | 机读真值：阈值、基线、缺口台账（含 `review_by` 到期） | 改动阈值或缺口即改，必须产生 diff |
| [control-loop.md](control-loop.md) | 控制回路：四层职责、控制卡五指标、缺口如何变成有到期的债务 | 门禁口径变化时 |
| [quality-state.md](quality-state.md) | 质量状态：状态向量 7 分量的可得性、七条定律的本地证据、失效模式覆盖、成熟度分级（当前 L4） | 硬约束或成熟度判定变化时 |
| [state-vector.json](state-vector.json) | 机读状态快照：C1–C7 判定 + 成熟度，由 `scripts/state_vector.mjs` 生成（不含时间戳，可 diff） | 每次跑状态向量时 |
| [benchmark.md](benchmark.md) | 性能基线：核心操作在 wasm / native 两口径下的耗时 | 每次性能相关变更后重采 |
| [migration-plan.md](migration-plan.md) | Owl（OCaml）→ 纯 MoonBit 的分阶段迁移计划与现状 | 阶段推进时 |
| [migration-0.1.1-to-0.2.0.md](migration-0.1.1-to-0.2.0.md) | 0.2.0 破坏性变更的升级步骤（包布局、`Int → Int32`、`?→~`） | 仅在新增破坏性版本时另建 |
| [index.html](index.html) + [app.js](app.js) | GitHub Pages 展示页（WasmGC 实时演示 + 质量数字） | 版本号 / 测试数 / 覆盖率 / 变异数变化时 |

`reviews/`（仓库根）保存 6 轮代码审查的原始记录，属**历史档案**：不再随版本更新，引用时按"当年结论"理解。

## 2. 当前数字（0.5.14 实测）

| 指标 | 值 | 口径 | 门禁 |
| --- | --- | --- | --- |
| 测试 | **1354 × 4 后端 = 5,416** | wasm / wasm-gc / js / native 各跑一遍 | 全绿，零失败 |
| 核心覆盖率 | **9,425 / 9,425 = 100%** | 只统计 11 个 core 包，排除 `bench/`、`examples/`、`playground/` | ≥ 99.9%，逐文件 100% |
| 变异 | **1183 / 1183 KILLED** | `survived` 与 `skipped` 都算失败 | 1.0 |
| 文档断言 | **failed 0** | 版本 / CHANGELOG / 测试数 / 死链 / 徽章一致性 7 条断言 | 0 |
| 展示页自检 | **63 checks PASS** | 静态资源 + 分区结构 + wasm 导出 + 数值一致性 | 全过 |
| 已知缺口 | **0 文件 / 0 单元** | 0.3.42 按不可达证明删除池化空窗口分支，gaps 为空 | 出现缺口必须带 `review_by`，到期即失败 |
| 打包 | **436 条目 / 907.6 KB** | `moon package` 的 zip 中央目录判据 PKG1–PKG9 | 全过 |
| 性能 | **8 判据 / 18 基准** | 同轮比值（复杂度）+ 每项 10 倍数量级上限 | 全过 |
| registry 版本 | **0.3.2（落后 34 个版本）** | `verify_published.mjs` PUB3 判据 | **当前未修**，需 `moon publish` |
| 状态向量 | **PASS · 成熟度 L4（闭环型）** | `scripts/state_vector.mjs` 的 C1–C7 合取 + 文件事实判定 | 任一硬约束越界即 FAIL；C3 需当轮变异快照，缺失时标 UNV 不算通过 |

## 3. 复算命令（按顺序，任何一条红都算没做完）

```sh
moon fmt --check
moon check --deny-warn --target all
moon test --target all

# 覆盖率四步
moon coverage clean
moon test --target native --enable-coverage
moon coverage report -f full_summary > cov.full.txt
node scripts/check_coverage.mjs

# 变异（全量，约 45–50 分钟；单点调试用 ONLY=M126）
node scripts/mutation_test.mjs

# 文档与展示页
node scripts/check_docs.mjs        # 期望 "failed": 0
node scripts/check_pages.mjs       # 期望 PASS · 63 checks

# 可发布性三道硬门禁
node scripts/check_coverage_matrix.mjs   # 四后端逐文件 100%（例外须在 ledger 登记）
node scripts/check_perf.mjs              # 同轮比值 + 10 倍上限（18 基准 / 8 判据）
node scripts/check_package.mjs           # PKG1–PKG9，436 条目

# 控制卡：把覆盖率 / 测试数 / 变异 / 文档 / 页面一次对账
node scripts/control_card.mjs --coverage cov.full.txt --tests 888 \
     --mutation 129/129 --docs-failed 0 --pages-checks 62

# 状态向量：硬约束 C1–C7 + 成熟度（传感器从 docs/*.json 与 cov.full.txt 读，不跑重活）
node scripts/state_vector.mjs

# 一条命令跑完上面全部（--skip-slow 跳覆盖率矩阵/性能/变异，--online 加 registry 验证）
node scripts/check_release_ready.mjs --skip-slow
```

## 4. 写作约定

- **带分母**：写"99.9%（5,824/5,828）"，不写裸"99.9%"；覆盖率单位是编译器统计的 region，不是行数，也不是分支数（见 [control-loop.md](control-loop.md) 第 5 节）。
- **历史不覆盖**：旧版本的条目（如 `829 测试`、`84/84 变异`）保留在 CHANGELOG / assessment 的历史段里，只在新版本段给新数字，避免"改一处、漏十处"。
- **未修就写**：修不掉的必须写进 [defects.md](defects.md) 的"后续项"并给触发条件；不接受"看起来应该没问题"的口径。
- **中文为主、术语原文**：技术名词保留英文（region、killed、WasmGC），解释用中文。