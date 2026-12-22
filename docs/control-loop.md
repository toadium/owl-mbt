# 控制回路与本项目的质量治理

> 本文把「工程控制论 → 软件全生命周期」的框架裁剪到 `walkzzz/owl_mbt` 这一具体对象上：一个无线上流量、无 SLO、以库形式交付的纯 MoonBit 科学计算库。裁剪的原则来自迁移报告第八章：只采用 A 类（可形式化同构）与 B 类（结构同构）的结论，拒绝把控制论当质量证明或装饰性隐喻。
>
> 配套机器可读文件：`docs/quality-ledger.json`（目标、基线、缺口台账）；配套执行器：`scripts/control_card.mjs`。
> 状态怎么读、七条定律在本仓库怎么验、成熟度怎么判，见 [`docs/quality-state.md`](quality-state.md)（状态向量快照 `docs/state-vector.json`，执行器 `scripts/state_vector.mjs`）。

## 1. 迁移边界：本仓库接受什么、拒绝什么

| 报告中的结论 | 本项目落地方式 | 不采用的原因 |
| --- | --- | --- |
| 反馈必须闭合到动作 | 每个门禁的输出都能改变「是否发版」 | — |
| 前馈处理已知风险 | 类型系统、`raise` 契约、`--deny-warn`、变异测试作为发布前前馈 | — |
| 稳定性 = 扰动有界 + 必要能力可维持 | 覆盖率、变异分数、文档断言三者同时为真才算稳定；单指标不构成结论 | — |
| 四层闭环（技术 / 可靠性 / 治理 / 组织） | 见第 2 节，四层都有具体传感与执行器 | — |
| SLO / 错误预算 / 燃烧率告警 | 不引入 | 本库没有线上请求与错误预算，套用会变成「指标剧场」 |
| DORA 四指标、MTTD/MTTR | 不引入 | 无部署流水线与值班体系，无法定义分母 |
| FMEA / FTA / STPA 全套 | 只借用「故障模式枚举」的思路，落在缺陷族台账（`docs/defects.md`） | 单人维护的库不需要航天级文档负担 |
| 冗余提供可靠性 | 明确否认：四个后端共享同一份源码，只验证可移植性，不是独立故障域 | 见第 7 节 |

一句话：**能被观测、被比较、能改变动作的指标才进门禁；不能改变任何决策的数字只写进文档，不写成红线。**

## 2. 四层闭环在本仓库的具体形态

| 层级 | 被控对象 | 传感（命令 / 文件） | 控制器 | 执行器 | 反馈时延 |
| --- | --- | --- | --- | --- | --- |
| 技术闭环 | 源码 → 编译 → 测试 → 文档 | `moon check --deny-warn`、`moon test --target all`、`moon fmt --check` | 维护者 + `scripts/*.mjs` 门禁 | 改代码、改断言、阻断提交 | 秒到分钟 |
| 可靠性闭环 | 缺陷 → 根因 → 回归 → 变异 → 台账 | 探针复现（panic 会 abort 进程）、`moon coverage report`、`node scripts/mutation_test.mjs` | 缺陷族分类（`docs/defects.md`） | 补守卫、补用例、补变异点、更新台账 | 分钟到天 |
| 治理闭环 | 版本节奏与缺口预算 | `node scripts/control_card.mjs`、`docs/quality-ledger.json` | 缺口到期规则（`review_by`） | 升版本、复审缺口、拒绝带病发版 | 每版本（约天） |
| 组织 / 生态闭环 | 发布与外部反馈 | mooncakes 页面、issue、使用者报告 | 维护者（`moon publish` 由其本人执行） | 发版、撤回、调整路线 | 周到月 |

四层的接口约束：

- 技术层只提供**事实**（退出码、计数），不解释意义；
- 可靠性层把事实转成**根因与回归资产**，不允许「修了但没锁住」；
- 治理层只做**预算与到期**判断，不改技术结论；
- 组织层拥有**发布权**，因此 `moon publish` 始终由维护者手工执行，Agent 不代发。

## 3. 控制卡：五个指标的目标、死区与动作

阈值与基线只有一份副本：`docs/quality-ledger.json`。改阈值必须产生 diff，这是防「目标漂移」的唯一可靠手段。

| 指标 | 目标 | 死区 / 阈值 | 触发后的动作 | Owner | 复审 |
| --- | --- | --- | --- | --- | --- |
| 每后端测试数 | ≥ 1243 且只增不减 | 低于基线即失败 | 回滚该提交或补测试 | maintainer | 每版本 |
| 核心覆盖率 | ≥ 99.9%（红线），实测 100%（7409/7409） | 跌破 99.9% 失败；逐文件低于 100% 且未登记即失败 | 补用例，或把缺口写进台账并给出 `review_by` | maintainer | 每版本 |
| 变异分数 | 412/412 = 1.0 | 出现 survived 或 skipped 即失败 | 补用例杀掉变异，或删除等价变异点并说明理由 | maintainer | 每版本 |
| 文档断言 | `failed = 0` | 任一断言失败即失败 | 以实测值回写文档，禁止改断言降低标准 | maintainer | 每版本 |
| 打包体量 | ≤ 450 条目、未压缩 ≤ 4 MiB | 超出即失败 | 先查是否混进产物/依赖目录；功能演进带来的增长须与源文件数同比（当前 296 源文件 → 408 条目） | maintainer | 每版本 |
| 展示页自检 | ≥ 63 项全过 | 任一 FAIL 即失败 | 修页面或修 wasm 导出 | maintainer | 每版本 |

执行命令（传感器必须显式给出，缺失时脚本只给 WARN，不假装通过）：

```bash
moon coverage clean
moon test --target native --enable-coverage
moon coverage report -f full_summary > cov.full.txt
node scripts/control_card.mjs --coverage cov.full.txt --tests 888 --mutation 129/129 \
     --docs-failed 0 --pages-checks 63
```

控制卡自身有四类防伪检查，均已用临时台账验证会失败：

1. **目标漂移**：把 `coverage_pct_min` 从 90 改成 80 → `FAIL: targets.coverage_pct_min must stay >= 90`。
2. **传感漂移**：台账写 37/39、报告是 38/39 → `FAIL: sensor drift`。
3. **证据链断裂**：缺口之和 24 与基线蕴含的 23 不一致 → `FAIL: evidence chain broken`。
4. **缺口过期**：`review_by` ≤ 当前版本 → `FAIL: gap expired`。

## 4. 缺口台账：把「未覆盖」变成有到期的债务

`docs/quality-ledger.json` 的每条缺口必须回答四个问题：

- **是哪个文件**（`file`）+ **多少单元**（`covered` / `total`）；
- **属于哪一类**：`undiagnosed`（还没定位）、`language_exhaustive`（语言层穷尽 match 的通配臂）、`defensive_unreachable`（数学上不可达的防御分支）；
- **谁负责**（`owner`）与 **何时必须复审**（`review_by`，语义化版本）；
- **到期没清怎么办**（`action`）。

台账 0.3.42 起为空（core 11 包 100%）。此前的债务是这样收口的：0.3.26 时曾有 6 个 `undiagnosed` 项被 `review_by` 定在 0.3.27，0.3.27 把这 6 项逐个下钻到行——`gamma` 的符号奇偶、`order` 的降序相等分支、`neuron` 的上钳位、`matrix.diag` 的列钳位、`shape` 的「输入无 shape」兜底全部补了用例；`nn_pool` / `nn_backward_pool` 的 4 个 `cnt == 0` 单元经不等式推导确认不可达，0.3.42 按证明改成无分支除法后删除，证明留在台账的 `historical_note`。这正是「缺口有到期」与「到期必须给结论」的差别：前者只是记账，后者才改变动作。
>
> 下钻方法记在这里，避免下次重踩：`moon coverage report -f caret` 说「没有未覆盖行」时不要就此结案——它只报整行零命中，分支级区域会被漏掉；改看 `-f html`，未命中的字符位置以 `<span class="coverage-point is-miss">` 标出，`data-coverage="mixed"` 的行即「部分覆盖」。0.3.27 的 5 个分支缺口全部是这样定位的。

## 5. 指标词典（防止同名不同义）

| 指标 | 分子 | 分母 | 排除规则 | 数据源 |
| --- | --- | --- | --- | --- |
| 每后端测试数 | `moon test` 报告的 `Total tests` | 单后端 | 无 | `moon test --target <t>` |
| 核心覆盖率 | 已覆盖单元 | 可覆盖单元 | 排除 `bench/`、`examples/`、`playground/` | `moon coverage report -f full_summary` |
| 变异分数 | KILLED 数 | 变异点总数 | `old` 片段非唯一导致的 SKIPPED 视为失败 | `scripts/mutation_test.mjs` |
| 文档断言 | 通过项 | 7 | 无；断言本身不得为过门槛而放宽 | `scripts/check_docs.mjs` |
| 展示页检查 | PASS 项 | 63 | 无 | `scripts/check_pages.mjs` |

覆盖率的「单元」是编译器统计的区域，不等于行数，也不等于分支数；`caret` 报告只能定位到其中的一部分（历史实测 10 行左右）。因此本仓库所有覆盖率表述都带口径，不写「覆盖率 99.6%」而不写分母。

## 6. 防止指标失真（Goodhart）的四条硬规则

1. **阈值单一副本**：只允许改 `docs/quality-ledger.json`，且必须与基线同批更新；散布在 README / AGENTS / index.html 的数字由 `check_docs` / `check_pages` 交叉校验。
2. **缺口有到期日**：无到期的「已知限制」等于永久豁免，脚本直接判过期失败；台账为空时必须由「基线覆盖率 100%」背书，删掉 gaps 不能替代清零。
3. **变异与覆盖率互为护栏**：覆盖率可以通过无断言测试提高，变异测试不会；因此两者必须同时为真，且变异点覆盖的是守卫与边界而不是显然分支。
4. **不允许用排除注释过门槛**：覆盖率口径的排除只允许出现在 `bench/`、`examples/`、`playground/` 三个非发布目录，库代码内的分支要么被测，要么进台账。

## 7. 明确承认的边界

- **四后端不是冗余**：wasm / wasm-gc / js / native 编译同一份源码，同时失败或同时通过都是常态。它们验证的是可移植性与编译器差异，不提供独立故障域；不能拿「四后端全绿」当作可用性证据。
- **变异测试只在 native 跑**：传感器单一后端，其他三个后端如果存在行为差异，变异测试看不见。这是已知盲区，不是已解决问题。
- **没有线上 SLI**：本库以源码形式被下游引用，运行期行为由下游决定。因此「稳定性」在本项目里只能是「构建与语义稳定性」，不能宣称服务可用性。
- **覆盖率按文件聚合**：`ndarray/matrix.mbt` 曾长期停在 112/113 而 caret 找不到具体行，说明传感器分辨率有限。台账里如实标注，没有用「已达 99.6%」掩盖单文件缺口。

## 8. 每版本的闭环动作（可直接照做）

1. 找缺陷：从上一轮台账的 `undiagnosed` 项或覆盖率最低的文件入手；
2. 复现：写临时探针，panic 会 abort 进程，是最强信号；
3. 修实现：先加守卫（秩 / 长度 / 轴号），再写算法；
4. 锁回归：正式用例 + 变异点；
5. 跑全量门禁：`check` → `fmt` → `test --target all` → `check_coverage` → `mutation_test` → `check_docs` → `check_pages` → `control_card` → `state_vector`；
6. 更新台账与文档：实测数字回写，缺口台账增删并给 `review_by`；
7. 提交推送，`moon publish` 留给维护者。

闭环是否真的闭合，只看一件事：**这一轮的观测有没有改变下一轮的动作**。如果改了数字却没改优先级、没改测试、没改台账，那只是活动量。