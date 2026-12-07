# 缺陷台账（compute 计算图）

> 记录已逃逸到外部验收的缺陷：现象、最小复现、代码级根因、修复与回归证据。
> 原则：每条缺陷必须有能先失败的测试，修复后该测试转为常绿回归。

## D1 · 转置形状推断错误

| 项 | 内容 |
| --- | --- |
| 来源 | MoonBit 开源大赛·十一月黑客松组委会验收意见 1 |
| 现象 | 任意维度转置后，计算图推断出的形状与输入相同（`[2,3]` 转置仍报 `[2,3]`），与 `eval` 实际结果 `[3,2]` 不一致 |
| 最小复现 | `Op::Transpose([])` 接在形状 `[2,3]` 的输入后，`infer_shapes` 得 `[2,3]` |
| 根因 | `compute/shape.mbt`：`Transpose(_) => _infer_shape_01(input_shapes)`，`_infer_shape_01` 是「原样透传第一个输入形状」；同时 `compute/eval.mbt` 的 `Transpose(_) => @ndarray.transpose(inputs[0])` 丢弃了 `Op::Transpose(axis)` 携带的排列 |
| 修复 | 新增 `_infer_shape_transpose`：空排列按维度逆序，显式排列按 `out[i] = in[perm[i]]`，并校验排列长度、越界、重复；`eval` 改为 `@ndarray.transpose(x, axis~)`；新增 `op_transpose_axis(axis)` 构造入口 |
| 回归 | `compute/regression_wbtest.mbt`：`regression transpose shape inference matches eval (2D)`、`... honours permutation`；`compute/shape_oracle_wbtest.mbt`：`Transpose([])` / `Transpose([1,0])` / `Transpose([2,0,1])` 三组「推断 == 实际」断言 |
| 状态 | 已修复，常绿 |

## D2 · 输入更新后返回旧结果（图不可可靠复用）

| 项 | 内容 |
| --- | --- |
| 来源 | 组委会验收意见 2 |
| 现象 | 第一次 `eval` 后调用 `set_node_value(input, new_v)`，再次 `eval_outputs` 仍返回旧结果 |
| 最小复现 | `y = neg(x)`；`set_node_value(x,[1,2])` → eval 得 `-1`；`set_node_value(x,[5,6])` → eval 仍得 `-1`（期望 `-5`） |
| 根因 | `compute/eval.mbt` 的 `eval_graph` 只判断 `!is_assigned(n)`：节点一旦计算过，`is_assigned` 永久为 `true`，此后全部跳过；`compute/graph.mbt` 的 `set_node_value` 只更新自身，不使下游失效；`State` 只有 `Valid/Invalid` 两态，但没有任何位置把下游改回 `Invalid` |
| 修复 | `set_node_value`：置自身 `Valid`，并以显式栈沿 `next` 边把全部后代置 `Invalid`（已失效则跳过，避免重复遍历）；`eval_graph`：只重算 `Invalid` 节点，`Valid` 节点复用缓存；新增公开 `invalidate(Node)`、`is_valid(Node)`；`get_node_value` 对「有值但 `Invalid`」抛 `InvalidArgument`，杜绝静默读到陈旧值；`eval_graph` 对未赋值输入报出节点名 |
| 回归 | `compute/regression_wbtest.mbt`：单输入更新、菱形共享子图、1000 层链、50 次连续更新、陈旧值读取报错、缺输入报错；`compute/shape_oracle_wbtest.mbt`：输入形状变化后 `infer_shapes` 不保留旧形状 |
| 状态 | 已修复，常绿 |

## 同批审计（未逃逸，但属同类风险面）

| 算子 | 原行为 | 现行为 |
| --- | --- | --- |
| `Concatenate(axis)` | 透传第一个输入形状（源码注释自认错误） | 沿 `axis` 求和，其余维必须一致 |
| `Stack(axis)` | 透传 | 在 `axis` 插入长度 = 输入个数的轴 |
| `Tile` / `Repeat(reps)` | 透传 | 逐维乘 `reps` |
| `Split(axis, parts)` | 透传 | 输出 0 的轴长为 `parts[0]`，且 `parts` 之和须等于轴长 |
| `Draw(axis, count)` | 透传 | 轴长 = `count` |
| `OneHot(depth)` | 透传 | `[n] → [n, depth]` |
| `Get` | 透传 | `[1]`（与 `eval` 的包装一致） |
| `Row` / `Rows` | 透传 | 1D→`[1,n]`；2D→`[1,cols]`；`Rows`→`[#idxs, cols]` |
| `RowNum` / `ColNum` / `Trace` / `SumReduce` | `[]` 或透传 | `[1]`（与 `eval` 返回的 shape-[1] 一致） |
| `Min/Max/Sum/LogSumExp` | 恒为 `[1]` | 按 `keep_dims`/`axis` 推导（`axis<0` 为 `[1]`） |
| `Conv1d/2d/3d`、`MaxPool/AvgPool 1d/2d/3d`、`UpSampling2d`、`TransposeConv1d/2d/3d` | 透传 | 按 `ndarray` 实际布局与 padding/stride 推导（转置卷积 3D 与 `ndarray.transpose_conv3d` 的实现保持一致） |

证据：`compute/shape_oracle_wbtest.mbt` 对每类算子断言「推断形状 == 求值形状」，并校验求值后节点自身形状与值同步。