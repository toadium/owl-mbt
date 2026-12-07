# owl-mbt 工程质量评估（2026-12-07）

> 评估范围：walkzzz/owl_mbt @ 0.3.6（2026-12-07）· 工具：moon 0.1.20261117（Windows native 实测）
> 口径：测试/覆盖率/变异数字均附复现命令；旧文档中不一致的历史数字以本页为准。

## 总览

| 指标 | 实测 | 复现 |
| --- | --- | --- |
| 测试 | **636 测试 × 4 后端**（native / wasm / wasm-gc / js） | `moon test --target all` |
| 编译门禁 | 四目标 `--deny-warn` 零警告 | `moon check --deny-warn --target all` |
| 格式 | `moon fmt --check` 通过 | `moon fmt --check` |
| 覆盖率（core，排除 bench/examples） | **5058/5532 = 91.4%** | `node scripts/check_coverage.mjs` |
| 变异测试 | **22 / 22 KILLED** | `node scripts/mutation_test.mjs` |
| 文档断言 | **6 / 6** | `node scripts/check_docs.mjs` |
| 基准 | `bench/` 13 组（native release） | `moon run bench --release --target native` |
| 版本 | `moon.mod` 0.3.6（license LGPL-2.1-or-later） | — |

## 本轮增强（0.3.6，NN 反向接口校验）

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
2. **覆盖率门槛**：`scripts/check_coverage.mjs`（core ≥ 90%）；旧 README 的 97.7% 为不可复算口径，已改为实测口径并说明排除范围。
3. **变异矩阵**：`scripts/mutation_test.mjs`，覆盖数值/边界/矩阵索引/概率数据结构。
4. **CI 分层**：quality（fmt / check / `.mbti` 严格 / docs）、test × 4、coverage、bench smoke、手动 mutation。
5. **AGENTS.md**：门禁、包结构、工程纪律、版本纪律。

## 覆盖率缺口（下一轮可选）

| 文件 | 覆盖 | 说明 |
| --- | --- | --- |
| `algodiff/ops_piso_ext.mbt` | 50.0% | 扩展一元算子 |
| `algodiff/ops_arr2.mbt` / `ops_arr.mbt` | 63.5% / 66.7% | 数组自动微分算子 |
| `algodiff/builder.mbt` / `types.mbt` | 64.5% / 64.6% | 构建器与 AD 类型 |
| `misc/dataframe.mbt` | 83.8% | DataFrame 列操作 |
| `ndarray/matrix.mbt` | 88.5% | 视图已补，剩余为异常/边界 |
| `compute/shape.mbt` | 93.2% | 剩余为 NN 形状规则的异常分支 |

> 覆盖率门槛 90% 为当前红线；上述缺口合计约 250 行，补到 95%+ 属 0.4.0 可选目标，不阻塞发布。NN 反向链路已无缺口：`nn_backward_conv` / `nn_backward_check` 均 100%，`nn_backward_pool` 98.1%（剩下 2 行为空窗口的防御分支），`nn_backward_transpose` 98.6%。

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
| 发布节奏 | 0.3.0 / 0.3.1 / 0.3.2 / 0.3.3 均已发布；0.3.4 / 0.3.6 待发布 | 发布由维护者执行 |