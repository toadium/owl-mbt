# owl-mbt 工程质量评估（2026-12-08，数字同步至 0.3.40）

> 评估范围：walkzzz/owl_mbt @ 0.3.40（2026-12-13）· 工具：moon 0.1.20261117（Windows native 实测）
> 口径：测试/覆盖率/变异数字均附复现命令；旧文档中不一致的历史数字以本页为准。

## 总览

| 指标 | 实测 | 复现 |
| --- | --- | --- |
| 测试 | **1388 测试 × 4 后端**（native / wasm / wasm-gc / js） | `moon test --target all` |
| 编译门禁 | 四目标 `--deny-warn` 零警告 | `moon check --deny-warn --target all` |
| 格式 | `moon fmt --check` 通过 | `moon fmt --check` |
| 覆盖率（core，排除 bench/examples） | **9616/9616 = 100%** | `node scripts/check_coverage.mjs` |
| 变异测试 | **1316 / 1316 KILLED** | `node scripts/mutation_test.mjs` |
| 文档断言 | **7 / 7** | `node scripts/check_docs.mjs` |
| 控制卡 | **PASS**（缺口 0 文件 / 0 单元，`undiagnosed` 归零） | `node scripts/control_card.mjs --coverage cov.full.txt --tests 1388 --mutation 1316/1316 --docs-failed 0 --pages-checks 63` |
| 状态向量 | **PASS · 成熟度 L4（闭环型）**，C1–C7 全过 | `node scripts/state_vector.mjs` |
| 基准 | `bench/` 18 组（native release，含 5 组同族尺寸对） | `moon run bench --release --target native` |
| 打包 | **276 条目 / 585.8 KB 压缩 / 1960.7 KB 未压缩**，PKG1–PKG9 全过 | `node scripts/check_package.mjs` |
| 性能门禁 | **8 判据 / 18 基准 PASS** | `node scripts/check_perf.mjs` |
| registry | **0.3.2（落后 34 个版本，PUB2/3/6 红）** | `node scripts/verify_published.mjs` |
| 版本 | `moon.mod` 0.3.41（license LGPL-2.1-or-later） | — |

## 本轮（0.3.37，状态向量：把《测试系统理论》裁成可复算的治理件）

1. **状态向量落地**：`scripts/state_vector.mjs` 输出 `docs/state-vector.json`，C1–C7 合取判定 + 成熟度按文件事实自判。本轮实测 C1 = 888、C2 = 5690/5694 = 99.93%、C3 = 129/129（全量重跑，快照 `docs/mutation-checks.json` 带 `version: 0.3.37`）、C4 = 0、C5 = 62、C6 = 2 文件 / 4 单元未到期、C7 = 4 vs 4 自洽，成熟度判为 **L4 闭环型**（L5 还差"质量可预测"与"测试组合自优化"）。
2. **明确拒绝三项**：变更覆盖率（MoonBit 覆盖报告无 per-test 归因，算出来是伪精度）、逃逸率（无线上分母，改用变异存活率代理并标注只覆盖变异点缺陷族）、加权健康度 H（权重不可辩护，且高覆盖会补偿掉变异存活信号；改用偏序 + 硬约束合取）。
3. **证据链闭合**：`check_docs` / `check_pages` 结束时写 `docs/docs-checks.json` / `docs/pages-checks.json`（失败也写），状态向量不再靠人工把 0 与 62 抄进命令行。
4. **发布清单 11 步 → 12 步**：`check_release_ready` 新增 `state`（依赖 `ledger`），`docs/release.md` 与 `docs/README.md` 同步。
5. **台账版本修正**：`docs/quality-ledger.json` 的 `version` 从 0.3.35 修正到 0.3.37（此前落后实际版本两个版本，属"台账自述与实际不符"）。
6. **反馈时延实测**：`check --deny-warn --target all` 7.4 s、`test --target all` 17.8 s（增量）/ 35.9 s（冷启动）、变异 45–50 min。变异不放进日常循环的依据写进 `docs/quality-state.md` §5。
7. **修掉一个只在本机出现的"假 129/129"**：全量变异首跑为 128 KILLED / 1 SKIPPED，根因是 `algodiff/ops_arr*.mbt` 的工作区副本为 CRLF、而 M110 的跨行锚点按 LF 书写，`split(old)` 得 0 次命中后被计成 SKIPPED。归一化行尾后 `ONLY=M110` 由 SKIPPED 转 KILLED，全量重跑 129/129；详见 `docs/defects.md` 的 0.3.37 工具链条目。

## 本轮（0.3.36，可发布性：把 astrolabe 的那套门禁搬到 owl-mbt）

1. **先量差距，再补门禁**。用 astrolabe 的标准逐项对照，owl-mbt 缺四件：四后端覆盖率口径、
   性能回退判据、打包门禁、发布后验证。已有的三件（文档断言、页面自检、控制卡）也都有弱点：
   覆盖率门槛曾写死 90%（当时实测已 99.93%）、性能只有绝对耗时、控制卡在 CI 里没传传感器。
2. **最硬的发现不在代码里**：`moon add walkzzz/owl_mbt` 只能装到 **0.3.2**，而仓库是 0.3.35。
   0.3.3 之后的 33 个版本从未发布，README 主打的 hessian 修复（0.3.35）装不到。这条由新增的
   `verify_published.mjs` 暴露：PUB2（版本不在册）、PUB3（latest 停在 0.3.2）、PUB6
   （`has no version 0.3.35`）三条实测红，PUB1/PUB5 绿。修复需要人工 `moon publish`。
   **后续（2026-12-09）**：维护者已执行发布，0.3.36 上架且 latest 指向它；PUB1–PUB6 复跑全绿，端到端「能装、能编译、数值对」实测通过，快照落 `docs/published.json`。
3. **四后端覆盖率矩阵**：1388 测试 / 9616-9616 / 100%，四个后端数值完全一致——说明现有测试在
   js、wasm、wasm-gc 上没有"走了不同分支却没测到"的情况（GitHub runner 上 run 48259443269
   实测同样是四后端一致）。逐文件判据仍发现 0 个未登记缺口：
   台账已无 `defensive_unreachable` 条目；0.3.42 前那两处的证明保存在 `historical_note`。
4. **性能判据换成比值**：本机实测 add128/add64 = 2.99、dot64/dot32 = 8.24、fft1024/fft256 = 2.22、
   inv32/inv16 = 8.24、svd16/svd8 = 6.67、gaussian1000/gaussian100 = 11.0。立方项（dot、inv）
   与线性项（gaussian）都落在算法预期的量级上，这才是能跨机器复现的判据。
   同一份代码再跑一轮，比值会漂 ±30%（实测 R1 2.35~2.99、R6 6.67~10.00），这正是给区间而不是
   给精确值的原因；判据抓的是量级（立方 vs 线性），不是小数点。同时给每条比值加了
   **下界**：基准被编译器折叠后两边都趋零、比值塌到 1，是"跑得飞快"的假绿。
5. **打包门禁**：253 条目、524.5 KB 压缩、1820.8 KB 未压缩，PKG1–PKG9 全过。owl-mbt 有 11 个包，
   PKG5（每个 `.mbt`/`moon.pkg` 都进包）在这里比 astrolabe 更关键。
6. **顺手修掉一个真故障**：覆盖率报告偶发 `conflicting trace metadata for file id
   'walkzzz/owl_mbt/bench$main'`。根因是仓库根还留着 0.2.0 的单文件副本 `bench.mbtx`，
   它以文件名当包 id，和 `bench/` 包争同一个 id；`moon coverage clean` 清不掉，`moon clean` 后
   才消失。已删除该文件（`moon check bench.mbtx` 现在直接报 `Error [4021]`）。
7. **CI 从 5 job 扩到 9 job**，安装收成 `scripts/ci/install_moonbit.sh`（校验 core 清单，
   缺则重装一次），mutation 进周六 schedule，published 只在手动/周调度跑。

## 本轮增强（0.3.35，hessian：把一句"may be unreliable"变成两个可复现的错误）

1. **起点是一条自我否认的 docstring**：`hessian` 的实现是 `jacobian(grad(f), x)`（反向套反向），
   注释写着"inner grad mutates global tag state ... Results may be unreliable for complex
   functions. Consider this experimental."。这类注释在库里的价值是负的——它既没有阻止
   错误结果，也没有给出精度上界，用户只能自己试。
2. **先造一个参照物，再判对错**：用"解析梯度的中心差分"当参考（梯度本身已被
   `ad_coverage_test.mbt` 逐个算子对过差分），对 11 个体做对照：elementwise、`x^4`、
   `x·sin x`、softplus、sigmoid、logsumexp、tanh(sum)、二次型 `sum(matmul(x,W)·x)`、
   transpose、reshape、concat、softmax、轴归约。第一次跑出来的结果是：**除 concat 与
   axis 归约之外全部正确到 1e-10**，而那两处不是"有噪声"，是整块二阶项消失。
3. **定位到伴随实现把余切当数组用**：`concatenate` 的伴随取 `primal_()` 一路剥到 `Arr`
   再 `split`；`sum(axis)` 的伴随取 `unpack_arr(primal_(ca.val))` 再 `repeat` 重建常量。
   在反向套反向里，节点的 primal 本身该是外层 AD 节点（这才是二阶项的来源），一旦被
   剥成裸数组，二阶项就在该节点断掉。实测证据：`sum((concat(x,x))^2)` 的 AD 结果全 0，
   参考值是 `diag(4,4)`；`(sum(x,axis=0))^2` 的 AD 结果 `0`，参考值 `2J`。
4. **权衡后换实现，而不是换措辞**：要让反向套反向真正成立，得让所有伴随的余切保持为
   AD 节点（`mul(ca.val, mask)` 这类投影、`reshape + 广播` 代替 `repeat`），这是一次
   涉及 6 个算子族的重构。本轮先给出**保证正确**的版本：`H[:, j]` 用解析梯度的中心差
   分，`h_j = 1e-5·(1+|x_j|)`，误差 `O(h^2)`（实测 1e-9 量级），代价 `2n` 次梯度求值。
   把"静默错误"换成"写明精度的近似"是净收益；重构路径写进了 docstring 和台账。
5. **顺手修掉 1-D 入口**：`hessian` 原先只吃 `[1, n]` 行向量，1-D 点会撞上 `jacobian`
   的秩校验。现在 `[n]` 与 `[1, n]` 都接受，统一返回 `[n, n]`——优化循环里不必再手写
   `reshape`。
6. **测试 878 → 888 / 变异 125 → 129 / 覆盖率 5663/5667 → 5690/5694**：新增
   `hessian_diff_test.mbt` 10 项（含 concat 与 `keep_dims=false` 两个曾经的静默错误），
   `algodiff/api.mbt` 106/106 满覆盖；core 11 包已全部 100%，缺口归零。
7. **文档级收口，并把漂移变成门禁**：README 徽章长期写着 99.8% / 125-125，正文却是
   99.9% / 129——两个数字各说各话，说明"人工回写"这条链路本身就是缺陷。处理分两步：
   先回写全部实测值（规模 163 文件 32,001 行、库代码 71 文件 15,055 行、888 测试；
   `CONTRIBUTING.md` 561 → 888、`control-loop.md` 829/84 → 888/129、`algodiff/README.md`
   分文件覆盖率 93–99% → 953/953 = 100%；页脚许可证 MIT → LGPL-2.1+），再把
   **徽章 == 正文 == 变异点计数** 写成 `check_docs.mjs` 的 A7 断言（负向验证：徽章改回
   99.8% 即 `failed: 1`），并新增 [`docs/README.md`](README.md) 作为文档地图（职责、
   数字真相源、逐条复算命令）。断言从 6 条增至 7 条，文档门禁 `failed: 0`。

## 上一轮（0.3.34，把剩余 13 个覆盖单元逐个处理：2 个真缺陷、7 个死分支、4 个已证明不可达）

1. **先按「能不能被测」分类，而不是先补测试**：13 个单元分布在 5 个文件，逐一看 HTML 里的 `is-miss` 标记后发现它们不是一类东西——3 个是 `linalg` 的「朝向分支」（只测了单一矩阵朝向），4 个是 `ops_arr` 的通配臂（按构造不可达），2 个是 `api` 里一条从未成立的文档承诺，4 个是池化的空窗口防御。
2. **`jacobian_prime` 是一条静态谎言**：docstring 承诺「1D 输入时 m/n 默认 1」，实际会造出 `[1,1]` 基向量，然后在 `jacobianv` 里报「vector dimension mismatch」——错误指向错误的层，用户会去查 `jacobianv`。现在 rank < 2 直接拒绝并提示 `reshape([1,n])`；两侧分支消失，`api.mbt` 79/79。
3. **通配臂不是覆盖率问题，是不变量问题**：`sum_` / `sum(axis)` 的 adjoint 里 `F(_) => F(1.0)` 与 `_ => F(1.0)` 三个兜底臂，只有在「`DR` 节点的 primal 不是数组」时才生效，而那已经是不变量破损。改用 `unpack_arr` 后不变量只在一处声明，文件 57/61 → 57/57。
4. **朝向分支靠夹具补齐而不是改实现**：`is_triu` 在高矩阵上走 `n` 边界、`trace`/`rank` 分别按 `min(m,n)` / `max(m,n)` 选择，此前的夹具清一色是高矩阵或方阵，另一侧从未执行。补 3 个用例（方/高/宽三朝向）后 `linalg.mbt` 190/190。
5. **剩下 4 个单元用证明结案**：`avg_pool` 的 `cnt == 0` 需要窗口完全落在输入外，但 `Same` padding 下 `out = ceil(in/stride)`、`pad = max((out-1)*stride + k - in, 0)/2`，于是窗口起点 `s = (out-1)*stride - pad < in` 且 `s + k - 1 >= 0`，每个窗口至少覆盖一个输入元素。这条写进台账，等 padding 契约放宽时再改成可测。
6. **测试 874 → 878 / 变异 122 → 125 / 覆盖率 5661/5674 → 5663/5667**：分母同时从 5674 降到 5667（删掉 7 个死点），缺口 5 文件 / 13 单元 → **2 文件 / 4 单元**，且全部带不可达证明。
## 上一轮（0.3.33，零长轴归约：切片数除零与极值语义）

1. **同一族缺陷的下一站是归约**：0.3.32 修完了「拷贝循环无条件先跑一次」，本轮沿同一主题检查 `reduce_params`，发现它用 `_numel_shape(shape) / (shape[axis] * slice_size)` 求切片数。`shape[axis] == 0` 时分母为 0，`sum(zeros([0,3]), axis=0)` 在 native 上是 `STATUS_INTEGER_DIVIDE_BY_ZERO`（退出码 `0xc0000094`），比 `PanicError` 更彻底——进程直接消失，`try` 无从捕获。
2. **修法不是加早返回，而是修切片数本身**：零长轴按 `(m, n) = (0, 0)` 短路，于是 `_fold_along` 一次都不进入，输出缓冲按「被压缩轴以外的形状」填充初值。`sum` 因此自然得到全 0（NumPy 语义），不需要为 `sum` 单独写分支。
3. **真正的语义缺陷是 `min`/`max` 的静默极值**：它们把初值设为 `max_float` / `min_float`，零长轴上一次折叠都不发生，于是返回一个形状正确、数值荒谬的结果（`[max_float, max_float, max_float]`）。这类「合法但错误」比崩溃更难发现，现在零长轴直接抛 `InvalidArgument`（与 NumPy 的 "zero-size array to reduction operation" 一致）。
4. **AD 侧复用同一条路径**：`algodiff.sum` 的 adjoint 用 `repeat(cotangent, reps)` 且 `reps[ax] = 0`，正好落在 0.3.32 刚修好的零 reps 守卫上——梯度保持 `[0,3]` 且无元素，不需要额外分支。这也说明上一轮的守卫不是补丁，而是下游能站住的地基。
5. **测试 869 → 874 / 变异 119 → 122 / 覆盖率 5657/5670 → 5661/5674**：新增 4 行守卫与早返回全部命中，`core.mbt` 51/51、`reduction.mbt` 80/80 满覆盖；台账仍 5 文件 / 13 单元（本轮没有新增缺口）。

## 上一轮（0.3.32，零长维度：tile/repeat 的 reps 与拷贝循环）

1. **`repeat(x, [0])` 是原生除零，不是异常**：索引映射写成 `out_idx[i] / reps[i]`，`reps[i] == 0` 时 CPU 触发 `STATUS_INTEGER_DIVIDE_BY_ZERO`（退出码 `0xc0000094`），测试进程直接消失。`tile` 对应的是 `% x.shape[i]` 与 `data[0]` 越界，两者都被 `PanicError`/进程终止掩盖，`try` 无从捕获。
2. **负 reps 走到 `FixedArray::make(负数)`**：`new_shape` 原样相乘后交给 `_numel_shape`，负数一路传下去。现在两个函数都先按轴校验 `reps >= 0`，错误信息带轴号与实际值。
3. **`transpose` 只在 3 维以上暴露**：2 维有专门的双层 `for` 快路径，空数组上循环体不执行；通用路径的 `while` 循环体无条件先跑一次，`data[0]` 落在空缓冲区外。这条解释了为什么 0.3.19 补零长切片时没发现它。
4. **`pad` 是「输出非空、输入为空」的特例**：`pad(zeros([0]), [[1,1]], v)` 的输出长度 2、缓冲区是满的，但拷贝循环仍会读 `x.data[0]`。这类「输出比输入长」的算子不能只按输出长度判断安全性。
5. **广播 `0 vs 1` 是形状规则的错误，不只是崩溃**：`get_broadcasted_dims` 用「取较大值」，于是 `[0,3]` 与 `[3]` 得到 `[1,3]`——形状本身就错了（NumPy 是 `[0,3]`），崩溃只是随后的症状。改成标准规则（相等取该值 / 一方为 1 取另一方 / 否则报错）后，形状与安全性一起修正。
6. **测试 862 → 869 / 变异 112 → 119 / 覆盖率 5647/5660 → 5657/5670**：`shape_ops.mbt` 193/193、`arithmetic.mbt` 119/119、`extra.mbt` 159/159、`core.mbt` 49/49 全部命中，台账仍 5 文件 / 13 单元（本轮没有新增缺口）。

## 上一轮（0.3.31，softmax 签名对齐 + algodiff 轴传递）

1. **三个探针，三条真实缺陷**：`algodiff.concatenate(axis=-1)` 反向时 native `PanicError`（adjoint 拿原始轴去取 `shape[-1]`，`try` 接不住、整个测试进程中止）；`ndarray.split(axis=-1)` 抛 `InvalidArgument`，而同一族的 `concatenate` 早已接受负轴，导致「拼得起来、拆不回去」；`ndarray.softmax(create([], 2.0))` 抛 `InvalidArgument`，而 `log_sum_exp` 对标量一切正常。
2. **最隐蔽的一条不是崩，是静默丢图**：`algodiff.concatenate` 只按首个元素分派。`concatenate([常量 Arr, 变量 DR])` 走 `Arr` 分支返回普通数组——调用方拿到形状完全正确的对象，但计算图整段消失，反向梯度恒为 0 且不报错。现在先扫描 `has_dr` / `has_df` 再分派（DR 优先），并给 DF 分支的常量补齐 `zeros` 切向。
3. **`transpose` 此前根本表达不了一次置换**：只有「反转所有轴」一种形态，adjoint 用同一组轴就能自逆，所以方向错误从未暴露。新增 `axis~` 后必须区分正/逆置换（`inv[perm[i]] = i`，adjoint 走 `axis=inv`）。手算样例锁死方向：`perm=[1,2,0]`、x `[2,3,4]`、gy `[3,4,2]` 填扁平序号 +1，则 `gx[1,2,3] = gy[2,3,1] = 24.0`；若误用 `axis=perm`，形状与取值同时错位。
4. **`split` 的负轴**：修法与 0.3.28–0.3.30 一致，统一走 `_normalize_axis`，并补 `-rank` 越界拒绝，使 `split`/`concatenate` 的负轴往返成立。
5. **`softmax` 的标量签名与 `log_sum_exp` 对齐**：rank-0 只有一个元素，softmax 定义为 `1.0`，早返回 `{shape: [], data: [1.0]}`，不再进轴归一化。
6. **顺手削掉三处不可达分支**：`ops_arr2.mbt` 里 `_ => raise "mixed types"` 与 `_ => 0` 在分派重构后按构造不可达，改用 `unpack_arr`（单点抛错、已被覆盖）。该文件 58/60 → 78/78，台账由 7 文件 / 17 单元降到 5 文件 / 13 单元。
7. **测试 855 → 862 / 变异 105 → 112 / 覆盖率 5621/5638 → 5647/5660**：新增 28 个代码单元全部命中，`real_ops.mbt` 94/94、`extra.mbt` 157/157、`ops_arr2.mbt` 78/78。

## 上一轮（0.3.30，形状轴契约：squeeze / expand / concatenate / stack）

1. **轴契约的第二片区域**：上一轮把「归约」类函数收敛到 `Int32?` + `_normalize_axis`，这一轮检查「改变形状」的四个函数，发现它们各写一套规则：`squeeze` 直接拿轴号比下标（负轴永不命中）、`concatenate` 直接拒绝负轴、`stack` 自己算 `n+1+ax`、`expand` 干脆忽略位置参数。四种写法，四种行为。
2. **最严重的一处不是异常，而是「合法但错误」**：`squeeze(of_array(6 值, [2,3]), axis=[0])` 返回 `shape=[3]`、数据 6 个元素。这个对象能通过类型检查、能打印、能参与后续运算，只是形状与缓冲区不自洽——比 panic 更难发现。现在按「非 1 维即拒绝」处理，错误信息带轴号与长度。
3. **零长输入是 panic 而非空结果**：`concatenate` 与 `stack` 的拷贝循环都无条件先写一次 `data[out_flat] = arr.data[arr_flat]`，在 `zeros([0,3])` 上 `arr.data[0]` 直接越界，native 下是 `PanicError`、整个测试进程中止，`try` 接不住。修法是零长输入完全不进拷贝循环，但仍参与形状校验与偏移累加（保证后续数组落到正确的偏移）。
4. **`expand` 的参数是文档级谎言**：注释写着「`_d` 目前被忽略」，测试也只覆盖 `d=0`，所以 `expand(x, 1)` 一直返回 `[1, 2, 3]` 而不是 `[2, 1, 3]`。这类「参数存在但无效」比缺参数更危险：调用方以为自己指定了插入位置。
5. **测试 849 → 855 / 变异 98 → 105 / 覆盖率 5612/5629 → 5621/5638**：新增 17 个代码单元（归一化、非 1 维守卫、插入位置计算、两处零长守卫）全部命中，`shape_ops.mbt` 186/186；缺口仍为 7 文件 / 17 单元。
6. **一处 API 破坏性变更**：`squeeze` 与 `expand` 增加 `raise`。理由与 0.2.0 给 ndarray 补边界校验一致——静默给出不自洽的数组比抛错更糟；库内调用点只有 `reduction.mbt` 的 `squeeze(result)`，其所在函数本就 `raise`。

## 上一轮（0.3.29，归约轴契约：sum/min/max 与 algodiff.sum）

1. **同一缺陷族的第六、七、八个实例**：`ndarray.sum/min/max` 三个函数都写着 `let ax = axis; if ax < 0 { 整数组归约 }`，而默认参数就是 `-1`。也就是说 `sum(a, axis=-1)`（本意「最后一维」）与 `sum(a)` 完全等价，且结果形状合法、数值合法，旧用例无法分辨。这与 0.3.28 修掉的 `log_sum_exp` 是同一个根因：**用「负号」既表示「没传」又表示「从后往前数」**。
2. **修法是让类型承担语义**：`axis~ : Int32? = None`。`None` = 整数组归约（保持 Owl 默认），`Some(ax)` = 归一化 + 上下界校验。签名变化让所有调用点在编译期被点名：`moon check` 一次报出 15 处（4 处 algodiff 测试、8 处 ndarray 测试、3 处包内调用），逐条改成 `Some(...)`，没有靠 grep 猜。
3. **compute 层刻意不跟随**：`Op::Sum/Min/Max` 的 `axis < 0` 仍是「整数组归约」，因为 `_infer_shape_fold` 就是这么推断的。若在 `eval` 里改成「真轴」，形状推断与求值会分成两套语义——这是比原缺陷更糟的结果。所以新增 `_op_axis`，在边界处把负轴翻译成 `None`，并且补了一条 wbtest 断言「`Op::Sum(true, -1)` 的求值形状必须是 `[1]` 而不是 `[2,1]`」。
4. **algodiff.sum 的轴归一化推迟到 adjoint**：前向已经调用 `@ndarray.sum` 并完成校验，构造期再算一次 `primal_shape` 纯属重复——顺带删掉一个 `_ => []` 的不可达兜底（覆盖率因此没有新增缺口）。adjoint 里用 `@ndarray.axis_index` 对着真实形状归一化，与 `reps[ax]` 的索引来源一致。
5. **测试 842 → 849 / 变异 91 → 98 / 覆盖率 5595/5612 → 5612/5629**：新增 17 个代码单元（三个 `match` 分支、`axis_index`、`_op_axis`、adjoint 归一化）全部被新用例命中，缺口仍为 7 文件 / 17 单元。
6. **一处诚实记录**：本轮先写测试时把 `sum(a)` 的期望形状写成 `[2, 1]`（误以为默认 `keep_dims=true` 会保留末维），实际整数组归约固定返回 `[1]`。断言立刻失败，我才回去读实现——`keep_dims` 只对「按轴归约」生效。

## 上一轮（0.3.28，轴契约统一：负轴、越界轴与零前导块）

1. **同一族缺陷的第三、四、五个实例**：0.3.24 修了 `scani/scan` 的 `axis<0 → 最后一维`，但 `real_ops.mbt` 里还有三处同样的写法。本轮把 `sum_slices`、`log_sum_exp`、`softmax` 一次性收敛到一个 `_normalize_axis`：负轴按 `rank+axis` 计数，越界抛 `InvalidArgument`。
2. **`log_sum_exp` 的默认参数就是错的**：它只在 `axis < 0` 时走全局归约，而默认 `axis = -1`，于是「不传轴」与「传 -1」都是全局。`axis=-2` 也因此与 `-1` 等价。修法是把它拆成两种意图——`None` = 整数组归约（保持 Owl 兼容），`Some(ax)` = 按轴归约并校验。这是签名变更，`compute/eval.mbt` 与一处测试同步改成 `axis=Some(...)`，`moon check --deny-warn --target all` 一次点名了这两处，没有靠 grep 猜。
3. **`softmax(axis=-2)` 静默算错轴**：二维输入按列归一化的意图被执行成按行归一化，数值全合法（每行和为 1），所以旧用例看不出问题。新增「列和为 1」与「`axis=-2` ≡ `axis=0`」两个断言。
4. **`sum_slices` 越界轴是 native panic**：`dims[axis]` 直接越界读，try/catch 接不住、整个测试进程中止。另外 `zeros([0,3])` 上 `num_rows == 0` 会对 Int 做除零。现在越界抛错、零前导块返回全 0 的空和结果。
5. **测试 836 → 842 / 变异 87 → 91 / 覆盖率 5585/5602 → 5595/5612**：新增 10 个代码单元（归一化辅助 + 三个守卫 + 零块分支）全部被新用例命中，因此分母涨了 10、分子也涨了 10，台账仍为 7 文件 / 17 单元。
6. **又一次「先写测试再改实现」的收益**：首版 `sum_slices` 用例把 `axis=-1` 的期望形状写成 `[2]`（行和），实际语义是「折叠前导维」返回 `shape = []` 的总和 21。测试立刻失败，我才确认 `sum_slices` 与 `sum(axis=)` 不是一回事——顺带把它的文档注释改成准确描述。
## 上一轮（0.3.27，把「未诊断」变成「已定位」）

1. **台账到期真的触发了动作**：0.3.26 把 6 个 `undiagnosed` 缺口的 `review_by` 定在 0.3.27，本轮第一件事就是把它们逐个下钻到行/分支，没有一个是「查不到就留着」。
2. **定位手段换了一层**：`moon coverage report -f caret` 对这些文件只报「无未覆盖行」，`full_summary` 却显示少 1–2 个单元。改用 `-f html` 后从 `is-miss` 的 `<span>` 里读出具体字符位置（例如 `gamma.mbt` 的 miss 落在 `else { 1.0 }` 的 `1` 上），才确定是分支而不是行。这一步说明：覆盖率传感器给的是「区域」，不是「行」，两种报告必须交叉看。
3. **两处是真风险，不是补覆盖率**：`gamma` 的负半轴奇偶符号若写反，`Γ(−1.5)`/`Γ(−2.5)` 整体变号而原用例（只有 `Γ(−0.5)`）全绿；`neuron._min_scalar` 的上钳位从未执行，ReLU6 与 HardSigmoid 的饱和区一直是「写了但没验过」。现在都有具体数值断言。
4. **一处诚实改判**：`nn_pool` 的 `cnt == 0` 分支经推导在 SAME padding 下不可达（窗口起点与长度的不等式见台账），改判为 `defensive_unreachable`，并把「什么时候会变成可测」写进 `action`，而不是简单标成「不支持」。
5. **测试 829 → 836 / 变异 84 → 87 / 覆盖率 5579/5602 → 5585/5602（99.7%）**：新增 7 个用例（gamma 2、order 1、neuron 2、diag 1、shape 1）与 M85–M87；台账从 12 文件/23 单元收敛到 7 文件/17 单元，`undiagnosed` 计数归零。
6. **两次自打脸记在案**：首版 `diag` 用例把 5×2 的对角元算成 `(1,0)=3,(2,1)=4`（实际是 `(2,1)=6`，行优先），首版降序镜像断言写成 `asc[i] <= desc[i]`（应为 `asc[i] == desc[n-1-i]`）。两条都在 `moon test` 里立刻失败——这就是「用测试校准自己的推理」，而不是先改实现再找理由。
## 上一轮（0.3.26，质量治理闭环：控制卡与缺口台账）

1. **从「手改文档」到「单一副本 + 机器对账」**：此前每个版本要手动同步约 20 处数字（README badge、AGENTS、assessment 总览、index.html、10 个包 README、hackathon 注记）。这是开环执行器，必然漂移——本轮就在 `AGENTS.md` 抓到一处：变异点数写着 23，实际是 84。
2. **`docs/quality-ledger.json`**：阈值（覆盖率 ≥ 99.9%、变异 1.0、文档 0 失败、页面 ≥ 62 项）、基线（829 测试、5579/5602 覆盖、84/84 变异）与 12 条缺口台账（每条带 class / owner / review_by / action）集中在一个文件里，改阈值必须留下 diff。
3. **`scripts/control_card.mjs` 做四类检查**：阈值漂移、传感漂移（台账逐文件与覆盖率报告对账）、证据链自洽（缺口之和 23 == 基线蕴含的未覆盖 23）、缺口到期（`review_by` ≤ 当前版本即失败）。四类都用临时台账验证会红，不是「写了没跑过」。
4. **`docs/control-loop.md`**：四层闭环裁剪到本库，并明确拒绝 SLO / 错误预算 / DORA / MTTD —— 没有线上流量的库套用这些只会得到指标剧场；同时承认「四后端不是冗余」「变异只在 native 跑」「覆盖率按文件聚合」三个已知盲区。
5. **缺口到期机制开始咬人**：6 个 `undiagnosed` 缺口的 `review_by` 全部定在 0.3.27，意味着下一轮必须先定位它们，不能继续挂着。
## 上一轮（0.3.25，kendall_tau 的样本等长契约）

1. **短样本越界读导致 panic（真实缺陷）**：`kendall_tau` 只在开头检查 `x0.length() < 2`，配对循环用 `x0.length()` 定边界却索引 `x1`。`kendall_tau([1,2,3], [1])` 读 `x1[1]` 越界，native `PanicError` 中止进程。
2. **长样本被静默截断（更隐蔽）**：`x1` 比 `x0` 长时不报错，多出的样本完全不参与统计，返回的 τ 基于截断后的样本——统计量本身合法，只是算的不是调用者给的这组数据。
3. **测试 827 → 829 / 变异 83 → 84**：新增 `stats/kendall_guard_test.mbt`（三种不等长组合 + 等长数值回归，含 tie 的 2/3 场景），新增 M84。
4. **覆盖率 5579/5602 = 99.6%**：`stats/order.mbt` 从 94/95 提到 97/98（新增守卫分支全部命中，剩 1 个单元为既有防御分支）。
5. **一次差点写错的结论**：初读 `neural/neuron.mbt` 的注释时看到成片乱码，准备当作「文档注释被 GBK 误解码」来修；实际是 PowerShell 用 GBK 解码 UTF-8 文件的显示问题，用 Node 按 UTF-8 扫描全仓后乱码命中数为 0。没有据此改任何文件——先验证再动手。
## 上一轮（0.3.24，scani/scan 的轴契约）

1. **`axis` 越界直接 panic（真实缺陷）**：`scani` 只处理了负数轴，没有上界检查，`x.shape[ax]` 在 `ax == rank` 时越界，native `PanicError` 中止进程（探针确认 `scani(fn, zeros([2,2]), axis=2)` 即 abort）。现在轴必须在 `[-rank, rank)` 内。
2. **负数轴被折叠成「最后一维」（语义错误）**：原实现 `if axis < 0 { n - 1 }`，`-2`、`-7` 全都指向最后一维——按行扫描的意图被静默执行成按列扫描。现在 `rank + axis` 归一化，越界抛错。
3. **测试 824 → 827 / 变异 81 → 83**：新增 `ndarray/scan_axis_guard_test.mbt`（越界轴双查、负轴等价性附显式累加值、零长轴与 rank-0），新增 M82–M83。
4. **覆盖率 5576/5599 = 99.6%**：`ndarray/iteration.mbt` 从 58/60 提到 **61/61 满覆盖**，之前两处未命中正是负数轴分支与空轴短路。
5. **签名变 `raise` 无连带面**：`scan`/`scani` 在库内只有测试调用，`moon check` 一次通过——与 0.3.23 的 7 处辅助函数形成对比，改动面要先量后动。
## 上一轮（0.3.23，of_array/of_arrays 的源长度契约）

1. **`of_array` 短源直接 panic（真实缺陷）**：函数按 `numel(shape)` 从 `arr` 逐个取数，不看 `arr.length()`。`of_array([1.0, 2.0], [3])` 读到不存在的第三个元素，native `PanicError` 中止进程（探针复现）。
2. **长源静默丢尾（同函数、反方向）**：`of_array([1.0,2.0,3.0,4.0], [3])` 不报错，第 4 个元素被丢弃——「成功」但数据不完整，比 panic 更难受。现在要求精确等长。
3. **`of_arrays` 的参差行**：列数只取首行长度，短行越界读、长行尾部截断。现在逐行校验，错误消息带行号与两个长度。
4. **测试 822 → 824 / 变异 79 → 81**：新增 `ndarray/creation_guard_test.mbt`（短源/长源/零元素形状、参差行四组、合法形状与值核对），新增 M80–M81。
5. **覆盖率 5573/5598 = 99.6%**：`ndarray/creation.mbt` 72/72 满覆盖，整体从 99.5% 上到 99.6%。
6. **签名变 `raise` 的连带面**：仓库内 7 个测试辅助函数需要同步标注，`moon check --deny-warn --target all` 是唯一能一次找全的入口——这也是先改实现、再让编译器点名调用方的顺序。
## 上一轮（0.3.22，to_rows/to_cols 的秩守卫与零长形状契约）

1. **两个视图拆分函数对一维输入 panic（真实缺陷）**：`to_rows` / `to_cols` 首行取 `shape[1]` 与 `shape[0]`，一维输入只有一项，`PanicError` 直接中止进程。矩阵视图 API 却只接受二维，属于契约缺口。
2. **三维输入被静默截断（更隐蔽）**：`to_rows(zeros([2,2,2]))` 的 `shape[0]` / `shape[1]` 都是 2，函数只读前 4 个元素，返回 2 个「长度 2 的行向量」，中间层被整段丢弃且无任何提示。
3. **零长形状此前从未被测过**：`[0,0]` / `[0,3]` / `[3,0]` 三种形状的分段结果（`to_rows([0,3]) → []`、`to_cols([0,3]) → 3 个空向量`、`to_rows([3,0]) → 3 个空向量`）现在都有断言，`ndarray/matrix.mbt` 的 `to_cols` 缺口（108/109）随之关闭。
4. **测试 821 → 822 / 变异 77 → 79**：新增 `to_rows/to_cols` 用例（含 `of_rows ∘ to_rows`、`of_cols ∘ to_cols` 的逐元素还原），新增 M78–M79。
5. **覆盖率 5567/5593 = 99.5%**：新增 4 个守卫单元全部被用例覆盖，总数 +4、命中 +4。
## 上一轮（0.3.21，copy_row_to/copy_col_to 的矩阵与向量秩守卫）

1. **两个拷贝函数对非二维矩阵 panic**：`copy_row_to` / `copy_col_to` 首行取 `mat.shape[1]`，一维 `mat` 直接 `PanicError`（探针确认进程 abort）。现在 `mat` 必须二维。
2. **二维 `vec` 静默写错（更隐蔽）**：`vec` 只校验 `data.length()`，`[1, n]` 的二维数组长度恰好等于列数，于是被当成向量拍平写入——形状契约失效但没有任何报错。现在 `vec` 必须一维。
3. **测试 820 → 821 / 变异 73 → 77**：新增 `ndarray/copy_guard_test.mbt`（两个函数 × 非二维 `mat` / 二维 `vec`，加合法路径逐元素核对），新增 M74–M77。
4. **覆盖率 5563/5589 = 99.5%**：`ndarray/extra.mbt` 保持 100%（新增守卫均有用例）。
5. **同类缺陷的三连击**：0.3.15（`row`/`rows`）、0.3.19（切片 spec）、0.3.20（linalg 矩阵入口）、0.3.21（矩阵拷贝）都源于「先读 `shape[k]` 再校验」。这条模式已写入 `docs/defects.md` 的审计表，作为后续新增 API 的自检项。

## 上一轮（0.3.20，linalg 八个矩阵入口的秩守卫）

1. **八个入口对一维输入直接 panic（真实缺陷）**：`lu` / `det` / `logdet` / `inv` / `linsolve_lu` / `chol` / `qr` / `rank` 第一行就取 `a.shape[1]`。探针实测 `det([1,2,3])` 即 `PanicError` 中止进程，其余同构。现在统一 `_require_2d(op, a)` → `InvalidArgument("<op>: input must be a 2-D matrix")`。
2. **三维输入被静默当成扁平 `n×n`（比 panic 更危险）**：`chol([2,2,2])` 的 `shape[0] == shape[1] == 2`，方阵检查通过，随后只读前 4 个元素并返回「合法」三角因子，用户拿到的是错的矩阵而不是错误。同一个守卫封掉。
3. **测试 818 → 820 / 变异 66 → 73**：新增 `linalg/rank_guard_test.mbt`（2 项，八个入口 × 一维/三维，加二维路径不回归），新增 M67–M73（七处守卫逐个删除）。
4. **覆盖率 5555/5581 = 99.5%**：`linalg/linalg.mbt` 184 → 187/190；剩余 3 个单元仍是 `lu`/`qr` 的失败返回路径。
5. **守卫本身也要防等价变异**：`rank` 内部先读 `shape[1]` 再调 `qr`，两处守卫同语义，删除 `rank` 的守卫仍会被 `qr` 的守卫接住——属于等价变异，因此不为它单设变异点，并在 CHANGELOG 注明。

## 上一轮（0.3.19，切片 spec 的边界校验与零长维度）

1. **`get_slice` / `set_slice` 越界 spec 直接 panic（真实缺陷）**：spec 展开前不校验维度。`get_slice([[0, 5]], of_array([1,2,3],[3]))` 生成 `0..5` 的索引，读 `x.data[3..5]` 越界，native `PanicError` 直接中止进程（`try/catch` 接不住）；`[[5]]`、`[[-9]]`、`[[-9, 1]]` 同理。带符号步长也能走出维度：`[[0, 2, -1]]` 生成 `0, -1, -2`。现先校验 `start`，再逐索引校验，越界统一 `InvalidArgument`；`set_slice` 共用同一展开逻辑。
2. **spec 数量多于秩时读 `dims[rank]` panic**：`get_slice([[0],[0]], zeros([3]))` 在 `_expand_slice_indices` 越界。改为 `InvalidArgument("slice: 2 axis specs for a rank-1 array")`。
3. **零长维度让拷贝循环跑一次空缓冲区（真实缺陷）**：`get_slice([], zeros([0, 3]))` 的 `numel == 0`，但 `while` 仍进入一次并写 `data[0]` → `PanicError`；`set_slice` 同样。现在直接返回同形状空数组 / 原数组。
4. **删掉一处冗余守卫**：原先 `stop` 的独立越界检查被逐索引检查完全覆盖，保留会让「去掉 stop 检查」成为**等价变异**（0.3.16 的 M50 教训重演）。合并为单点校验，变异点改为「负 stop 归一化」，M63 一次 KILLED。
5. **测试 814 → 818 / 变异 60 → 66**：新增 `ndarray/slice_guard_test.mbt`（4），新增 M61–M66。
6. **覆盖率 5552/5578 = 99.5%**：`ndarray/slicing.mbt` 74/74 达 100%；`linalg/linalg.mbt` 184/187、`ndarray/matrix.mbt` 108/109 不变。

## 上一轮（0.3.18，draw 的块 gather 与 one_hot 越界抛错）

1. **`ndarray.draw` 把索引列表当成切片范围（真实缺陷）**：`get_slice` 的每维 spec 是 `[start]` 单点 / `[start; stop]` 范围 / `[start; stop; step]` 步长范围。`draw` 在 `count > 1` 时把 `indices`（如 `[0, 3, 1]`）整体塞进 spec，被读成「从 0 到 3 的连续范围」：输出长度与 `count` 无关，返回的索引与真正抽出的块对不上。旧用例只断言 `shape[1]`，`shape[0]` 偶合时即通过；`compute` 侧因此写了「循环 count 次单抽再 concatenate」的绕行，把缺陷盖住。
2. **修复**：按 `outer × count × inner`（`inner = prod(dims[axis+1..])`）块直接 gather，保留重复与顺序；新增 `count < 0` 守卫，`count == 0` 返回轴长 0。`compute` 的 `Draw` 随之删掉绕行，一次 `@ndarray.draw` 直接返回。
3. **`ndarray.one_hot` 越界索引静默变全零行（真实缺陷）**：范围外索引此前被 `if idx >= 0 && idx < depth` 跳过，产出看似合法的全零 one-hot，下游训练没有信号却不报错。改为 `raise InvalidArgument`，并补「输入必须 1-D」「`depth >= 0`」守卫；签名改 `raise`，`compute` 的 `_one_hot` 随之删除（少一份重复规则）。
4. **测试 806 → 814 / 变异 54 → 60**：新增 `ndarray/draw_test.mbt`（4）、`ndarray/one_hot_test.mbt`（2）、`compute/draw_parity_wbtest.mbt`（2），新增 M55–M60。
5. **覆盖率 5544/5571 = 99.5%**：`ndarray/extra.mbt` 149/149 达 100%，`compute/eval.mbt` 375/375（删掉 13 个重复校验单元后仍满覆盖）；`linalg/linalg.mbt` 184/187、`ndarray/matrix.mbt` 108/109。
6. **随机采样类缺陷的教训**：`draw` 的输出形状依赖随机抽到的索引，旧用例只有「`shape[1]` 正确」这一条弱断言，`count = 2` 时范围长度可能偶然等于 2；新用例改为「逐元素等于 `x` 的第 `indices[i]` 行/列」，把随机性从断言里消掉。

## 上一轮（0.3.17，of_rows/of_cols 行长契约与 0×0 锁定）

1. **`of_rows`/`of_cols` 用首个元素的「行数」当行长（真实缺陷）**：两者都写 `let c = arrs[0].shape[0]`。对「一维长度 2」的元素，这个值恰好等于长度，测试一直没露馅；但传 `[1, 2]`（一维 2 元素）与 `[2, 1]`（二维）这类输入时，`shape[0]` 与数据长度不再一致——探针实测 `of_rows([of_array([1,2],[1,2]), of_array([3],[1])])` 返回 `[2, 1]`，第二列被静默丢弃；`of_cols` 在长度不齐时直接读穿缓冲区 panic。
2. **修复**：两者统一要求「每个元素必须一维、长度一致」，否则 `InvalidArgument`；空列表返回 `[0, 0]`；签名改 `raise`。
3. **0×0 契约锁定**：`det = 1`（空乘积）、`logdet = 0`、`rank = 0`、`trace = 0`、`lu`/`inv`/`chol`/`qr` 返回 `[0, 0]`、`linsolve_lu(0×0, 0×1) = [0, 1]`。行为本来就对，但此前零用例，属随时会被“优化”坏的隐性契约。
4. **测试 804 → 806 / 变异 50 → 54**：新增 2 项（`of_rows/of_cols` 契约、0×0 契约），新增 M51–M54。
5. **覆盖率 5552/5579 = 99.5%**：`ndarray/matrix.mbt` 96 → 108/109，`linalg/linalg.mbt` 184/187。
6. **变异点又被用例位置骗了一次**：M51/M54 首跑 SURVIVED，因为用例把二维元素只放在**第二个**位置，由「后续元素」守卫接住，首元素守卫从未执行。补 `of_rows([matrix_row])` / `of_cols([matrix_row])` 后才 KILLED。
## 上一轮（0.3.16，谓词/trace/diag 的秩 panic 与 svd 零奇异值列）

1. **四个谓词在一维输入上 panic**：`is_triu` / `is_tril` / `is_diag` / `is_symmetric` 首行就取 `shape[1]`，传向量即越界。现在先判秩，非 2-D 返回 `false`（向量既非三角也非对角，`false` 比中止进程合理），签名不变。
2. **`trace` 在一维输入上 panic**：`linalg.trace` 与 `ndarray.trace` 同样读 `shape[1]`；改为 `raise InvalidArgument`。`compute` 的 `Trace` 节点早有 `_require_rank(..., 2, ...)`，调用链不受影响。
3. **`ndarray.diag` 在一维输入上 panic**：改为 `raise InvalidArgument`，与 `get`/`set`（0.3.11）、`row`/`rows`（0.3.15）的守卫风格统一。
4. **`svd` 的零奇异值列不是单位向量（契约不符）**：只归一化 `sigma > 0` 的列，零奇异值列留成零向量，`UᵀU` 出现 0 对角线，与文档「U 列正交」矛盾。现用标准基做两遍 Gram–Schmidt 补齐，保留残差范数 > 0.5 的第一个候选；零奇异值不参与重建，补齐不改变 `A = U·diag(S)·Vᵀ`。
5. **测试 798 → 804 / 变异 44 → 50**：新增 6 项（谓词 1、trace 1、diag/trace 1、svd 3），新增 M45–M50。
6. **覆盖率 5540/5569 = 99.5%**：`linalg/svd.mbt` 64/64 达 100%，`linalg/linalg.mbt` 184/187、`ndarray/matrix.mbt` 96/99。
7. **一个等价变异被自己抓出来**：M50 第一版（去掉补齐列的 `/ nrm`）长期 SURVIVED——标准基候选范数本就是 1，除以它是恒等操作。换成「跳过 Gram–Schmidt 投影」并补 `[[1,1],[1,1]]` 秩亏用例后才 KILLED。变异点本身也要能被验证。

## 上一轮（0.3.15，linalg / compute / matrix 的 panic 面收口）

1. **`linsolve_lu` 一维右端项直接 panic（真实缺陷）**：先查 `b.shape[0] != n`（一维向量恰好通过），再读 `b.shape[1]` 取列数；一维 `shape` 只有一项，native 抛 `PanicError` 中止进程。现前置 `b.shape.length() != 2` 抛 `InvalidArgument`。复现脚本确认过：修前 `moon test` 整个进程 abort，不是断言失败。
2. **`Row` 在零行二维输入上 panic（真实缺陷）**：`eval_node(Op::Row, [zeros([0, 2])])` 读第 0 行的空缓冲区越界。现 `shape[0] == 0` 抛 `InvalidArgument`，`_infer_shape_row` 同步对 `[0, c]` 返回 `[None]`（此前报 `[1, c]`，与 eval 能给出的结果矛盾）。
3. **`row`/`rows` 索引未校验（真实缺陷）**：`row(a, -1)` 用负索引算偏移后直接读数组，`rows` 任一坏索引同理；native 越界 panic。现先校验 2-D（`InvalidArgument`）、再逐索引 `OutOfRange`，空索引列表仍返回 `[0, cols]`；签名改为 `raise`，与 0.3.11 的 `get`/`set` 守卫统一，`pkg.generated.mbti` 同步。
4. **`_lu_decompose` 的 `m` 参数是隐患**：按 `n*n` 分配却按 `m*n` 拷贝，`m > n` 会写穿缓冲区；四个调用方本来就传 `n`，直接删参数。
5. **测试 794 → 798 / 变异 39 → 44**：新增 4 项（linsolve 1D 1、row/rows 2、Row 空输入 1），另在同一批里补 `Row` 的正例；新增 M40–M44。
6. **覆盖率 5513/5542 = 99.5%**：`compute/eval.mbt` 388/388 达 100%；`ndarray/matrix.mbt` 84 → 92/95、`linalg/linalg.mbt` 172 → 174/177、`compute/shape.mbt` 438 → 440/442。

## 上一轮（0.3.14，非方阵 jacobian 方向修复）

1. **非方阵 `jacobian` 返回转置形状（真实缺陷）**：`jacobian_prime` 的 `m > n` 分支把 n 个 JVP 直接 `concatenate(axis=0)` 得 `[n, m]`，`m <= n` 分支把 m 个 JTV 拼成 `[m, n]` 又 `transpose` 成 `[n, m]`——两条路径都返回 J^T。方阵时 shape 相同故长期被掩盖，`hessian` 又因对称一直正确；一旦 `m ≠ n`，调用方拿到的是转置矩阵，按 `J[out][in]` 取值会整体错位。现两分支统一输出 `[m, n]` 的 J，文档补 shape 约定。
2. **既有断言锁死了错误方向**：`algodiff/ad_coverage_test.mbt` 的 wide 用例原本断言 `jd[2] = 3`、`jd[3] = 4`（J^T 布局），本次随修复改为 `shape == [3, 2]` 与 J 行主序值 `jd[1] = 4`、`jd[2] = 2`、`jd[5] = 6`。说明“覆盖率 100% 的分支”不等于“语义被验证”。
3. **删死分支**：`misc/countmin.mbt` 的 `cms_incr`/`cms_count` 中 `if raw < 0 { raw + s.w }` 恒假（`_hash31` 末尾 `& _bigprime` 已保证非负），直接取模；该文件 35/35 = 100%。
4. **覆盖率 99.4% → 99.5%**：全仓 5498/5532 → 5499/5528（分母减 4 来自 count-min 两处死分支 + jacobian 两处 `if` 合并）。`ndarray/matrix.mbt` 83 → 84/87、`ndarray/slicing.mbt` 65 → 66/67。
5. **测试 783 → 794 / 变异 38 → 39**：新增 11 项（jacobian 形状 3、ndarray 分支 4、stats 分支 4），另在既有 dropout 用例内补一条推理模式断言；新增 M39（非方阵 jacobian 丢掉 `transpose`）。

## 上一轮（0.3.13，广播反向修复与覆盖率压实）

1. **广播反向在前导维扩展时直接抛错（真实缺陷）**：`squeeze_broadcast` 只要发现梯度秩高于操作数秩就 `raise InvalidArgument("squeeze_broadcast: dimension mismatch")`。`grad(fn(x) { sum_(add(ones([2, 2]), x)) }, pack_arr([1, 2]))` 前向合法，反向必崩。现改为「先用 `sum(axis=0, keep_dims=false)` 消掉前导维，再从末轴倒序收缩被拉伸的轴」，被拉伸轴用 `keep_dims=true`，使 `[2, 1]` 的梯度保持 `[2, 1]` 而不是塌成 `[2]`；轴下标因倒序不会错位。
2. **`relu_mask` 对嵌套节点返回全零**：`match primal_(x) { F, Arr, _ => zero(x) }` 的 `_` 不可达，`DF`/`DR` 被当成未知类型返回零掩码。改为按构造器递归剥离一层，前向/反向节点现在拿到 primal 的真实 ReLU 子梯度。
3. **两处死分支删除**：`compute/graph.mbt` 的 `invalidate` 改用 `stack.remove(len - 1)`，删掉恒不可达的 `None` 分支；`algodiff/ops_arr2.mbt` 的 `concatenate` 前向分支删掉对必然为 `Arr` 的 `cp` 再做 `match` 的死分支。
4. **覆盖率 98.1% → 99.4%**：全仓 5432/5539 → 5498/5532。`algodiff/ops_piso.mbt` 172/172、`algodiff/ops_siso.mbt` 135/135、`algodiff/ops_arr_ext.mbt` 83/83、`compute/eval.mbt` 386/386、`compute/graph.mbt` 60/60、`ndarray/arithmetic.mbt` 118/118、`ndarray/comparison.mbt` 125/125、`ndarray/reduction.mbt` 69/69、`ndarray/shape_ops.mbt` 177/177、`optimise/core.mbt` 29/29、`optimise/modules.mbt` 185/185、`neural/graph.mbt` 129/129、`stats/sample.mbt` 21/21 达 100%。
5. **测试 734 → 783 / 变异 35 → 38**：新增 49 项测试（广播反向 5、algodiff 内部 8、AD API 守卫 3、concatenate/softmax 2、ndarray 边角 10、compute 求值守卫 6、neural 部件 5、optimise 分支 4、maths 特殊函数 3、stats 采样 3），测试 734 → 783，新增 M36（前导维归约轴错误）、M37（relu 掩码丢弃前向节点）、M38（被拉伸轴收缩顺序错误）。

## 上一轮（0.3.12，不可达分支清理与边角分支覆盖）

1. **`algodiff.shape` 的 `_ => raise` 不可达**：`primal_` 必然递归到 `F`/`Arr`，异常分支永远不执行。改为按构造器递归（`DF`/`DR` 各下沉一层），`shape` 与 `arr_shape` 的 `raise` 一并去掉。
2. **`algodiff.copy_primal_` 的 `_ => primal(x)` 不可达且语义含糊**：改为按构造器递归剥离，返回的 primal 不再与输入数组共享引用。
3. **`get` / `set` 的扁平范围检查是 0.3.11 自己引入的死分支**：逐维 `_check_index` 之后恒为假，删除。
4. **边角分支补测**：`matmul` 的双标量 / 同节点前向 / 标量×前向；`is_float`/`is_arr`/`adjref`/`reset_zero`/`copy_primal_` 在 `DF`/`DR` 上的行为；`softplus` 负饱和；gamma 采样两条接受路径；`prng_self_init`；`ifft` 三条守卫；日志三级别与阈值；`quantile` 上下界；`approx_equal_rel`。
5. **测试 710 → 734 / 变异 32 → 35**：新增 24 项测试与 M33（quantile 上界）、M34（ifft 2 的幂）、M35（softplus 负饱和）。
6. **覆盖率 97.4% → 98.1%**：全仓 5398/5541 → 5432/5539，10 个文件达 100%。

## 上一轮（0.3.11，scan 语义修复与逐维索引校验）

1. **`scani` / `scan` 是空操作（真实缺陷）**：内层循环上界 `sz[ax] - stride` 恒为 0（`slice_size` 的轴上分量与 `calc_strides` 永远相等），循环体从未执行，累加扫描退化成拷贝。现重写为「每条沿轴 lane 独立扫描」，lane 起点按 `ax_len * stride` 块铺开，`f` 收到 1 基轴坐标；1-D / 矩阵两个轴 / 3-D 中间轴全部按预期累加。
2. **`get` / `set` 不校验每一维（真实缺陷）**：只把索引扁平化后比较 `0 <= idx < numel`，`get(a, [0, 3, 0])`（形状 `[2,3,4]`）扁平化为 12 仍然合法，于是静默读到别的元素，`set` 则写错位置。新增 `_check_index` 逐维校验，越界抛 `InvalidArgument`。
3. **`concatenate` 对全标量输入静默返回首值**：`concatenate([F(1), F(2)])` 返回 `1`，既非拼接也无意义；现在抛 `InvalidArgument`，单元素列表保持原样返回。
4. **删死代码**：`ndarray.creation` 的私有 `slice_size`（重写后无调用者、与 `calc_strides` 重复）与 `concatenate` 里未被读取的 `all_primal`。
5. **测试 684 → 710 / 变异 29 → 32**：新增 26 项测试（scan 6、索引 5、order 5、dataframe 7、number_theory 3、algodiff 标量 2）与 M30（scan 跳过首步）、M31（逐维索引守卫关闭）、M32（concatenate 静默接受标量）。
6. **覆盖率 96.6% → 97.4%**：`misc/dataframe.mbt` 62/74 → 74/74、`maths/number_theory.mbt` 44/50 → 50/50 达 100%；`stats/order.mbt` 93/95、`ndarray/creation.mbt` 68/71、`ndarray/matrix.mbt` 83/87；全仓 5347/5536 → 5398/5541。

## 上一轮（0.3.10，网络图 API 的参数守卫与输出节点）

1. **`update_network` 参数块数不校验（真实缺陷）**：`us` 长度短于拓扑长度时 `us[i]` 直接下标越界（native 即 panic），长于拓扑时多余块被静默忽略；现在前置 `us.length() != topo.length()` 校验并抛 `InvalidArgument`，签名相应改为 `raise`。
2. **`Network.outputs` 从未赋值（真实缺陷）**：`get_outputs` 是公开 API，但 `outputs` 只在 `make_network` 里初始化为空数组，此后无任何写入点，调用方永远拿到 `[]`。现在 `run` 在算出 sink 后写入 `outputs = [sink]`（`forward` / `backward` 都经 `run`，训练与推理一致）。
3. **删除 `run` 的不可达分支**：`topo` 非空时每个节点都会写 `output`，sink 的 `None` 分支永不可达；改为复用 `collect_output([sink])[0]`，既消掉死分支又保留「无输出即 `InvalidArgument`」契约。
4. **neural 白盒测试**：新增 `neural/graph_wbtest.mbt`（6 项），覆盖 `to_name` 全部 10 个变体（`Add` / `Concatenate` 无公开构造器，用包内结构体字面量补上）、`get_roots` / `get_outputs` 的前后状态、`collect_output` 的未运行报错、`act_typ=Some` 自动追加激活节点、重复 `add_node` 不重复加边、`update_network` 的过短/过长/正确三种长度。
5. **测试 678 → 684 / 变异 27 → 29**：新增 6 项测试与 M28（`update_network` 参数块守卫禁用）、M29（`run` 不记录输出节点）。
6. **覆盖率 96.2% → 96.6%**：`neural/graph.mbt` 从缺口 15 行到 129/129 = 100%；全仓 5327/5535 → 5347/5536。

## 更早轮次（0.3.9，ndarray 复制/打印边界与 linalg 错误契约）

1. **`copy_row_to` / `copy_col_to` 的目标索引没有守卫（真实缺陷）**：两个函数只校验向量长度，随后用 `ind * cols + j` / `i * cols + ind` 直接写缓冲，`ind` 越界时写到矩阵之外（native 越界即 panic，等价于写坏缓冲）。现按 `rows` / `cols` 校验 `0 <= ind < len`，越界抛 `InvalidArgument`。
2. **删除 `linalg.qr` 的不可达分支**：`norm == 0.0` 已提前 `continue`，且 `alpha = ±norm` 保证 Householder 向量非零，因此 `v_norm_sqr == 0.0` 的 `continue` 永远不会执行；删除并把该不变量写成注释。
3. **ndarray 边界行为固定化**：新增 `ndarray/extra_test.mbt`（5 项），覆盖 `copy_` / `copy_row_to` / `copy_col_to` 的长度与索引守卫（含越界与负索引）、`pad` 的四种 padding 写法、`to_string` 的 0-D / 3-D 平铺 / 1-D 与 2-D 截断 / `nan` / `±inf` / 整数值补点 / 科学计数法。
4. **linalg 错误契约固定化**：新增 `linalg/linalg_edge_test.mbt`（6 项），覆盖非方阵（`det`/`logdet`/`inv`/`linsolve_lu`）、奇异矩阵（`det` 返 0、`logdet`/`linsolve_lu` 抛错）、`qr(thin=true)` 的 `NotImplemented`、`rank` 的显式 `tol`、`tridiag_solve` 的空系统/长度不符/首枢轴与消元枢轴为零、`is_symmetric` 的非方阵。
5. **测试 667 → 678 / 变异 24 → 27**：新增 11 项测试与 M25（`copy_` 尺寸守卫）、M26（`linsolve_lu` 右端行守卫）、M27（`copy_row_to` 索引守卫）。
6. **覆盖率 95.6% → 96.2%**：`ndarray/extra.mbt` 125/142 → 144/144 = 100%，`linalg/linalg.mbt` → 172/175 = 98.3%；全仓 5291/5534 → 5327/5535。

## 更早轮次（0.3.8，形状推断守卫与直方图错误契约）

1. **形状推断的守卫契约**：新增 `compute/shape_guard_wbtest.mbt`（10 项），把「推断必须答 `None`，而不是看起来合理但错的形状」写成断言——concatenate（轴越界/空输入列表/秩不一致/非轴维不一致/已知+未知混合）、stack（轴越界与负轴归一化/空列表/秩或形状不一致）、tile / repeat / split（重复次数秩或负值、切分越界/空/求和不符）、draw / one_hot / row / rows（轴越界/零计数/秩不符/索引越界或负值）、conv1d / max_pool2d 窗口（步长或核秩不符、窗口大于输入）、transpose_conv1d（步长秩、非正步长、通道不符）、dot（1D/2D 四种组合、transa/transb、内维不符、秩 3 不支持），并补两张坏图确认「未知形状保持未知 + `eval_graph` 抛 `InvalidArgument`」。
2. **直方图空数据不再是未检查下标**：`hist_sorted` / `hist_weighted_sorted` 原先在 `x` 为空时直接读 `x[0]` 定初始箱位（未检查的数组下标，拿不到任何可解释结果）；现在前置 `InvalidArgument("…: empty data")`，与其余直方图入口的错误契约一致。
3. **删除不可达分支**：`_infer_shape_broadcast_n` 用 `Option` 累加器收尾，末尾 `None` 分支永不可达（循环内已提前返回），改为直接持有首个形状后再广播。
4. **测试 650 → 667 / 变异 23 → 24**：新增 10 项形状守卫、7 项直方图边界测试与 M24（concat 非轴维守卫关闭）。
5. **覆盖率 94.7% → 95.6%**：`compute/shape.mbt` 93.2% → 438/440 = 99.5%，`stats/histogram.mbt` 149/166 → 166/166 = 100%；全仓 5242/5535 → 5291/5534。

## 早期轮次（0.3.7，algodiff 覆盖率与 ReLU 梯度）

1. **`relu` 数组梯度恒 0（真实缺陷）**：反向闭包用 `is_positive(primal)` 判断激活，而该函数只认 `F`，`Arr` 落进 `_ => false` 分支，于是 `relu` 作用在数组原值上时反向梯度全 0、正向切向也被清零——带 ReLU 的网络在数组模式下梯度静默消失。现改为逐元素掩码 `relu_mask`（原值 > 0 取 1，否则 0），`df` / `dr` 统一为 `mul(切向, mask)`。
2. **数组与混合模式补测**：新增 `algodiff/ad_coverage_test.mbt`（14 项），17 个一元算子与 7 个二元算子的数组分支逐个对中心差分；覆盖四类 tag 序、同 tag 冲突、`DR×DR` 双梯度与梯度累加、`sum` 两种邻接、三输入 `concatenate` 切分、广播收缩、`matmul` 四种操作数组合、`grad_prime` / `jacobian*` / `hessian_prime`、`softplus` 饱和分支。
3. **测试语义澄清（写进断言）**：tag 序决定"谁是常量"——不同 tag 的 `DR` 对，只有标签较大的一侧收到梯度；`(DR, DF)` 谁大谁赢决定了结果是 `DR` 还是 `DF`；`sum(axis=-1)`（默认）是全归约，`keep_dims` 只在显式轴下生效；`hessian` 经由 `jacobian(grad(f))` 实现，要求输入是 2D 行向量。
4. **测试 636 → 650 / 变异 22 → 23**：新增 14 项测试与 M23（ReLU 数组掩码置零）。
5. **覆盖率 91.4% → 94.7%**：`algodiff` 的 `ops_siso.mbt` 82.4% → 99.3%、`ops_piso.mbt` 74.9% → 98.3%、`builder.mbt` 64.5% → 95.9%、`api.mbt` 81.7% → 93.9%、`ops_arr.mbt` 66.7% → 93.3%、`types.mbt` 64.6% → 91.1%、`ops_arr2.mbt` 63.5% → 88.9%、`ops_piso_ext.mbt` 50.0% → 81.8%；全仓 5058/5532 → 5242/5535。

## 历史轮次（0.3.6，NN 反向接口校验）

1. **卷积反向补校验**：`conv{2,3}d_backward_{input,kernel}` 原先直接按 `shape[0..rank+1]` 取维度，秩不符/`stride` 非法/通道不匹配/`output_grad` 形状错时会越界 panic 或静默算错。现统一走 `ndarray/nn_backward_check.mbt`，畸形输入抛 `InvalidArgument` 并带定位信息；`conv1d` 包装同步校验。
2. **池化与上采样反向补校验**：`max/avg_pool{2,3}d_backward` 按 `padding/kernel/stride` 重算输出形状后，要求 `output_grad` 逐维相等（此前直接按下标读，形状不符即越界）；`upsampling2d_backward` 校验秩、`size` 长度与正数、梯度形状。
3. **删除死代码**：`nn_backward_conv.mbt` 的 `_apply_perm` / `_transpose_axis` 是旧转置卷积遗留，无调用却计入覆盖率分母（该文件长期停在 79.5%）；删除后 70/70 = 100%。
4. **错误路径断言升级**：新增 `_bc_invalid_message`，错误路径断言错误消息命中具体守卫而非仅断言"抛了 `InvalidArgument`"——M20 首轮存活正是因为它只断言了类型。
5. **测试 632 → 636 / 变异 19 → 22**：新增 `ndarray/backward_check_wbtest.mbt`（3 项、13 条错误路径）、`dilated_conv3d` rate=1 与 `conv3d` 的等价性、转置卷积秩错误路径；新增 M20–M22 三个变异点。
6. **覆盖率 91.0% → 91.4%**：`nn_backward_conv.mbt` 100%、`nn_backward_check.mbt` 100%、`nn_backward_dilated.mbt` 100%、`nn_backward_transpose.mbt` 100%、`nn_backward_pool.mbt` 98.1%。

## 上一轮（0.3.5，转置卷积与膨胀卷积修复）

1. **转置卷积正反向重写（1D/2D/3D）**：统一为 `out[i*stride + d - pad] += input[i] * kernel[d]`；`Same` 输出 `in*stride`、`Valid` 输出 `(in-1)*stride + k`，padding 为 `max(0, k-stride)/2`。修掉 1D `reshape` 元素数不匹配、2D 两个反向函数形状互换、3D 误用卷积输出公式三处缺陷。
2. **反向接口补校验**：`transpose_conv*_backward_*` 新增 `padding~` 参数与秩/通道/步长/`output_grad` 形状校验，畸形输入抛 `InvalidArgument`。
3. **膨胀卷积核梯度修正**：`dilated_conv{1,2,3}d_backward_kernel` 改为在升采样核上求梯度再下采样，修复越界 panic。
4. **`ndarray.reshape` 严格化**：校验元素总数、拒绝负维，`-1` 推断语义不变。
5. **compute 3D 转置卷积形状对齐**：`_infer_shape_transpose_conv` 不再复用 `conv3d` 规则，并校验卷积核通道与步长正数。
6. **测试 632 / 变异 19**：新增 `ndarray/transpose_conv_wbtest.mbt`（9 项）与 `conv_grad_wbtest.mbt`（7 项）；变异点从 15 扩到 19，并把环检测断言收紧到错误消息，避免 M14 假存活。

## 上一轮（0.3.4，compute 测试缺口审计）

1. **测试 597 → 616**：新增 `compute/audit_wbtest.mbt`（18 项）与 `compute/value_oracle_wbtest.mbt`（5 项），另补 `ndarray` 点积内维校验 1 项。
2. **compute 语义纠偏**：`Dot(transa,transb)` payload 生效且 1D×1D 形状改为 `[1]`；`SumReduce(axes)` 按 `@ndarray.sum_reduce` 保秩语义求值/推断；广播不兼容返回 `None`；`FMA` 三输入广播；`ScalarPow`/`PowScalar` 操作数顺序纠正。
3. **健壮性**：`Reshape` 解析 `-1` 并拒绝错尺寸；`RowNum/ColNum/Trace/Inv` 与 conv/pool 增加秩校验（畸形输入抛 `InvalidArgument` 而非 panic）；`eval_node` 校验最小输入数；新增 `has_cycle`，`eval_graph` 拒绝成环图。
4. **变异矩阵 10 → 15**：新增 compute 的广播兼容、1D 点积形状、`sum_reduce` 轴、环检测、`PowScalar` 顺序五个变异点。
5. **覆盖率 90.7% → 91.2%**：compute 1005/1043 = 96.4%，`constructors.mbt` 由 62.5% 补到 17/17。

## 历史轮次（0.3.1）

1. **测试补强 +20**：KDE（0/28 → 全覆盖）、erf/erfc/erfcx、Bessel 级数/渐近分支、特殊函数 8 个函数的分支、CountMin 初始化与计数、矩阵 row/rows/diag（正/负偏移）/行列互转/dot/trace。
2. **覆盖率门槛**：`scripts/check_coverage.mjs`（核心阈值取自 ledger，当前 99.9%）；旧 README 的 97.7% 为不可复算口径，已改为实测口径并说明排除范围。
3. **变异矩阵**：`scripts/mutation_test.mjs`，覆盖数值/边界/矩阵索引/概率数据结构。
4. **CI 分层**：quality（fmt / check / `.mbti` 严格 / docs）、test × 4、coverage、bench smoke、手动 mutation。
5. **AGENTS.md**：门禁、包结构、工程纪律、版本纪律。

## 覆盖率缺口（下一轮可选）

| 文件 | 覆盖 | 说明 |
| --- | --- | --- |
| `algodiff/reverse.mbt` | 93.1%（27/29） | 遍历中 `_ => continue` 的通配分支（构造器穷尽所需） |
| `algodiff/ops_arr.mbt` | 93.3%（56/60） | `primal_` 已穷尽 `F`/`Arr` 后的两处通配回退 + 两处可达分支未测 |
| `ndarray/matrix.mbt` | 99.1%（108/109） | 仅剩 `to_cols` 的空输入单元 |
| `algodiff/ops_arr2.mbt` | 96.7%（58/60） | 两条 `concatenate` 混合类型抛错分支，防御性但可达 |
| `ndarray/iteration.mbt` | 96.7%（58/60） | 迭代器的空/越界分支 |
| `ndarray/nn_pool.mbt` | 96.9%（63/65） | 池化窗口越界的防御分支 |
| `maths/gamma.mbt` | 97.4%（38/39） | 极端参数下的 log-gamma 分支 |
| `algodiff/api.mbt` | 97.6%（80/82） | `jacobian`/`hessian` 的错误参数 |
| `ndarray/nn_backward_pool.mbt` | 98.1%（101/103） | 空窗口 `cnt == 0` 的两处防御分支（`Same` 填充下不可达） |
| `linalg/linalg.mbt` | 98.4%（184/187） | 分解失败的错误返回路径 |
| `ndarray/creation.mbt` | 98.5%（66/67） | 唯一未覆盖行无法被 caret 报告定位，待查 |
| `ndarray/slicing.mbt` | 98.5%（66/67） | 切片边界回退 |
| `stats/order.mbt` | 98.9%（94/95） | `quantile`/排序的空输入守卫 |
| `compute/shape.mbt` | 99.5%（440/442） | 形状推断的两处非法组合 |
| `neural/neuron.mbt` | 99.6%（222/223） | 单条激活/初始化分支 |
> 覆盖率门槛现已提到 99.9%（取自 `docs/quality-ledger.json`），当时是 90%；全仓已达 99.6%（5579/5602）。0.3.13 的残留缺口分两类：一类是语言层「match 必须穷尽」导致的通配分支（`reverse`、`ops_arr`），另一类是数学上不可达的防御守卫（`nn_backward_pool` 的空窗口），均已逐条标注，不用排除注释绕过门槛。0.3.25 给 `kendall_tau` 补样本等长校验（短样本越界 panic、长样本静默截断）。0.3.24 给 `scani`/`scan` 补轴范围守卫并让负数轴真正从末维倒数，`ndarray/iteration.mbt` 随之满覆盖。0.3.23 给 `of_array`/`of_arrays` 补源长度守卫（短源 panic、长源静默截断），`ndarray/creation.mbt` 随之满覆盖。0.3.22 给 `to_rows`/`to_cols` 补秩守卫并锁定三种零长形状，`ndarray/matrix.mbt` 随之满覆盖。0.3.18 重写 darray.draw 的块 gather、让 one_hot 对越界索引抛错，并顺带删掉 compute 的重复校验循环（eval.mbt 13 个单元）。0.3.14 删掉 `misc/countmin.mbt` 的两处恒假负索引分支（该文件达 35/35），并修掉非方阵 `jacobian` 的方向缺陷；但 `full_summary` 仍报 29 个“表达式/区域”级缺口，`caret` 只能定位 10 行，两者口径不可互换。0.3.12 把 `algodiff/ops_piso_ext`、`algodiff/ops_siso_ext`、`algodiff/types`、`algodiff/creation`、`misc/log`、`misc/utils`、`stats/dist`、`stats/quantile`、`stats/prng`、`ndarray/fft` 全部拉到 100%，并把 `algodiff.shape` / `copy_primal_` 与 `get`/`set` 的三处死分支删除。剩余缺口只剩上表这些边角分支，属 0.4.0 可选目标，不阻塞发布。NN 反向链路仍无缺口：`nn_backward_conv` / `nn_backward_check` / `nn_backward_dilated` / `nn_backward_transpose` 均 100%，`nn_backward_pool` 98.1%（剩下 2 行为空窗口的防御分支）。

## 已知限制（事实源）

- 未移植：Y0/Y1 第二类 Bessel、完整 BLAS/LAPACK、稀疏矩阵、Plotting（README「尚未移植的功能」）。
- 纯 MoonBit 实现，性能低于原生 BLAS/LAPACK；基准见 `docs/benchmark.md`。
- 0.x 阶段 API 可能变化，迁移指南见 `docs/migration-*.md`；`pkg.generated.mbti` 为契约快照，CI 严格阻断 drift。

## 风险与提示

| 风险 | 现状 | 处置 |
| --- | --- | --- |
| 文档数字漂移 | 历史 561/97.7% 与实际 597/90.7% 不一致 | 已统一 + `check_docs.mjs` 断言化 |
| Windows `moon prove`/平台差异 | 本项目无 proof 包，不涉及 | — |
| 覆盖率产物误提交 | `cov.txt` 为临时产物 | 已加入 `.gitignore` 并删除 |
| 发布节奏 | 0.3.0 / 0.3.1 / 0.3.2 / 0.3.3 均已发布；0.3.4 / 0.3.6 / 0.3.7 / 0.3.8 / 0.3.9 / 0.3.10 / 0.3.11 / 0.3.12 / 0.3.13 待发布 | 发布由维护者执行 |