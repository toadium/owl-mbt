# compute

计算图：节点/形状推导、图求值与输出获取。

[← 返回总览](../README.md)

## 安装

```bash
moon add walkzzz/owl_mbt@0.3.3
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
- 形状推导：`infer_shapes` 按算子语义推导（转置按排列重排维度；拼接沿轴求和；堆叠插入新轴；Tile/Repeat 逐维乘；Split 取 `parts[0]`；OneHot 得 `[n, depth]`；归约按 `keep_dims`/`axis`；卷积/池化/上采样按 `ndarray` 实际布局）。源节点优先取自身值形状，否则保留 `set_node_shape` 声明的形状。
- 形状与求值一致性：`compute/shape_oracle_wbtest.mbt` 对推断形状与实际求值形状做差分断言；缺陷记录见 [docs/defects.md](../docs/defects.md)。
- 张量运算实际复用 `ndarray` / `linalg` / `algodiff` 的实现，不做第二套数值内核。

## 相关

- [接口契约](./pkg.generated.mbti)
- [N 维数组](../ndarray/README.md)
- [自动微分](../algodiff/README.md)