# compute

计算图：节点/形状推导、图求值与输出获取。

[← 返回总览](../README.md)

## 安装

```bash
moon add walkzzz/owl_mbt@0.3.33
```

```moonbit
// moon.pkg
import {
  "walkzzz/owl_mbt/compute" as @compute
}
```

## 主要接口

| 接口 | 说明 |
|---|---|
| `connect(a, b)` | 建立节点依赖 |
| `get_nodes(graph)` / `get_inputs(graph)` / `get_outputs(graph)` | 图结构查询 |
| `get_node_shape(node)` | 形状推导（未决为 `None`） |
| `get_node_value(node)` | 读取节点值；节点陈旧时抛 `InvalidArgument` |
| `eval_graph(graph)` | 就地求值：只重算失效节点 |
| `eval_outputs(graph)` | 求值并返回输出数组 |
| `invalidate(node)` | 手动使某节点的全部后代失效 |
| `is_valid(node)` | 节点当前值是否与上游一致 |
| `has_cycle(graph)` | 输出可达子图是否存在依赖环 |
| `op_transpose_axis(axis)` | 构造带维度排列的转置节点（空数组=逆序） |

## 示例

```moonbit
// graph 由算子在构造阶段自动登记
@compute.eval_graph(graph)

let outputs = @compute.eval_outputs(graph)
let shapes = @compute.get_node_shape(output_node)

// 更新输入后直接再次求值：下游节点已自动失效，会重算
@compute.set_node_value(input_node, new_value)
let fresh = @compute.eval_outputs(graph)
```

## 行为说明

- 计算图是惰性的：构造只记录结构，`eval_*` 才执行。
- 求值是增量的：节点保值 `Valid/Invalid` 状态，`set_node_value` 会把全部后代置 `Invalid`，`eval_graph` 只重算 `Invalid` 节点，`Valid` 节点复用缓存——输入变化后不会返回旧结果。
- 读取安全：`get_node_value` 不会返回陈旧值；节点已失效但尚未重算时抛 `OwlError::InvalidArgument`。
- 图完整性：`eval_graph` 先用 `has_cycle` 检查输出可达子图，存在依赖环时抛 `InvalidArgument`；`eval_node` 校验最小输入数（`FMA`/`ClipByValue` 为 3，二元算子为 2），少连边不会越界 panic。
- 形状推导：`infer_shapes` 按算子语义推导（转置按排列重排维度；拼接沿轴求和；堆叠插入新轴；Tile/Repeat 逐维乘；Split 取 `parts[0]`；OneHot 得 `[n, depth]`；归约按 `keep_dims`/`axis`；卷积/池化/上采样按 `ndarray` 实际布局）。源节点优先取自身值形状，否则保留 `set_node_shape` 声明的形状。
- 点积：`Dot(transa, transb)` 会先按标志转置操作数再求值；形状规则为 1D×1D → `[1]`、1D×2D → `[n]`、2D×1D → `[m]`、2D×2D → `[m, n]`，内维不匹配或秩 >2 得 `None`。注意 `@ndarray.dot` 的 1D×1D 返回 shape `[1]`（不是标量）。
- 归约：`SumReduce(axes)` 与 `@ndarray.sum_reduce` 一致——空轴列表保秩且各维为 1（`[2,3] → [1,1]`），非空轴把被归约维置 1（`[2,3]` 沿 0 → `[1,3]`）。
- 广播：逐元素二元算子要求维度兼容（相等或为 1），不相容或任一输入形状未知时推断为 `None`，求值由 `ndarray` 抛 `InvalidArgument`；`FMA` 三个输入共同广播。
- 重塑：`Reshape` 支持一个 `-1`（按元素数反推），拒绝多个 `-1`、负维与元素数不匹配；推断形状返回解析后的真实维度。
- 标量算子：`ScalarPow = s ** v`、`PowScalar = v ** s`，与 `ScalarSub`/`ScalarDiv`/`ScalarAtan2` 的“标量在前”约定一致。
- 秩约束：`RowNum`/`ColNum`/`Trace` 要求 2D，`Inv` 要求 2D 方阵；Conv/TransposeConv/MaxPool/AvgPool 按 1d/2d/3d 校验输入与卷积核秩。违反时形状为 `None`、求值抛 `InvalidArgument`。
- 形状与求值一致性：`compute/shape_oracle_wbtest.mbt` 对推断形状与实际求值形状做差分断言，`compute/value_oracle_wbtest.mbt` 逐元素核对算子映射；缺陷记录见 [docs/defects.md](../docs/defects.md)。
- 张量运算实际复用 `ndarray` / `linalg` / `algodiff` 的实现，不做第二套数值内核。

## 相关

- [接口契约](./pkg.generated.mbti)
- [N 维数组](../ndarray/README.md)
- [自动微分](../algodiff/README.md)