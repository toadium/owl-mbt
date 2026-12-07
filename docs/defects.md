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

## 0.3.4 主动审计（未逃逸，测试缺口补齐）

| 编号 | 现象 | 根因 | 修复 | 回归 |
| --- | --- | --- | --- | --- |
| A1 | `Dot(true,true)` 与 `Dot(false,false)` 结果相同；1D×1D 推断为 `[]`、求值为 `[1]` | `eval`/`infer` 均写死 `Dot(_, _)` | 按标志转置操作数；形状按 `@ndarray.dot` 的四种秩组合推导并校验内维 | `audit_wbtest.mbt` 点积用例；变异 M12 |
| A2 | `SumReduce([0])` 求和整张量并得 `[1]`，与 `ndarray.sum_reduce` 保秩语义不符 | payload 被忽略，`eval` 直接 `sum(x)` | 求值走 `sum_reduce(axis=)`；推断逐轴置 1，空轴全 1 | `audit_wbtest.mbt` 轴语义；变异 M13 |
| A3 | `[2,3] + [4,5]` 推断为 `[4,5]`，求值才报错 | 广播只取 `max`，不校验兼容性 | `_broadcast_shapes` 返回 `Option`，任一侧 `None` 也返回 `None` | `audit_wbtest.mbt` 不兼容广播；变异 M11 |
| A4 | `FMA(x,y,z)` 形状只看前两个输入 | 归入二元广播分支 | 新增 `_infer_shape_broadcast_n` 三输入折叠；`is_binary(FMA)` 改为 `false` | `audit_wbtest.mbt` FMA 用例 |
| A5 | `Reshape([-1])` 推断出字面 `-1`；错误尺寸静默保留旧缓冲区 | 无条件回填 `s` | 解析 `-1`、拒绝多 `-1`/负维/元素数不匹配 | `audit_wbtest.mbt` 重塑用例 |
| A6 | 1D 输入给 `Trace`/`Inv` 会越界 panic；`RowNum` 非 2D 推断仍报 `[1]` | 直接下标 `shape[1]` | 推断返回 `None`，求值先校验秩；conv/pool 同样加秩校验 | `audit_wbtest.mbt` 秩校验用例 |
| A7 | `ScalarPow` 实为 `v ** s`，`PowScalar` 实为 `s ** v` | 两个分支操作数写反 | 纠正为 `s ** v` / `v ** s`，与 `ScalarSub`/`ScalarDiv`/`ScalarAtan2` 一致 | `value_oracle_wbtest.mbt`；变异 M15 |
| A8 | 依赖成环时 `eval_graph` 不报错，只报“取不到父值” | 拓扑排序靠 `visited` 静默断环 | 新增 `has_cycle(graph)`，`eval_graph` 先检测并抛 `InvalidArgument` | `audit_wbtest.mbt` 环检测；变异 M14 |
| A9 | 二元节点少连一条边时 `eval_node` 越界 panic | 无输入个数校验 | `_required_inputs` 按算子返回 1/2/3 并校验 | `audit_wbtest.mbt` 欠连线报错 |

### 已知遗留（不在 compute 层，未在本轮修复）

| 项 | 事实 | 影响 |
| --- | --- | --- |
| `ndarray.reshape` 不校验元素总数 | 传入与元素数不符的 `new_shape` 会保留原数据长度（`data.length != 产品`） | compute 层已用 `_resolve_reshape` 拦截；直接调用 `ndarray.reshape` 仍可能得到不一致数组 |
| `transpose_conv1d_backward_input/kernel` | 1D 包装沿用了 2D 的调用约定，最后一处 `reshape` 的元素数与目标 kernel 形状不一致（`[1,1,5,1]` → `[3,1,1]`），说明这两个 1D 反传实现的语义与命名尚需重写 | 现有测试仅断言长度为 4/大于 0，未覆盖数值正确性；已记入待办，不宣称已实现正确反传 |