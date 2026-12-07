# algodiff

自动微分：正向 / 反向模式、标量与数组梯度、算子与构建器。

[← 返回总览](../README.md)

## 安装

```bash
moon add walkzzz/owl_mbt@0.3.11
```

```moonbit
// moon.pkg
import {
  "walkzzz/owl_mbt/algodiff" as @algodiff,
  "walkzzz/owl_mbt/ndarray" as @ndarray
}
```

## 主要接口

| 接口 | 说明 |
|---|---|
| `grad(f, x)` | 标量函数梯度（支持嵌套） |
| `grad_prime(f, x)` | 同时返回函数值与梯度 |
| `diff(f, x)` | 标量求导 |
| `diff_prime(f, x)` | 返回函数值与导数 |
| `pack_arr(x)` / `pack_flt(x)` | 包装成可微节点 |
| `unpack_arr(t)` / `unpack_flt(t)` | 取回底层数组 / 标量 |
| `add` / `mul` / `div` / `matmul` / `sin` / `exp` 等 | 可微算子 |
| `sum_(t)` / `mean_(t)` | 归约算子 |

## 示例

```moonbit
let f = fn(x : @algodiff.T) -> @algodiff.T raise {
  @algodiff.sum_(@algodiff.mul(x, x))
}

let x = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0], [2]))
let g = @algodiff.grad(f, x)
let g_arr = @algodiff.unpack_arr(g)
// g_arr.data = [2.0, 4.0]
```

## 行为说明

- 梯度类型 `T` 统一承载标量与 `Ndarray`，通过 `pack_*` / `unpack_*` 进出边界。
- 反向模式基于 tape；`grad` 内部可嵌套以获得高阶导。
- 未注册的可微操作会抛 `OwlError`，新增算子需同步导数规则。
- **混合模式的 tag 序**：`DF`/`DR` 节点带一个自增 tag，表示嵌套深度。两个节点做二元运算时，tag 小的一侧视为常量、tag 大的一侧主导模式（`DR×DR` 且同 tag 才双向传播梯度），`DF` 与 `DR` 同 tag 直接抛 `InvalidArgument`。
- **`relu` 的次梯度**：`x = 0` 处取 0；数组路径按元素生成掩码，不做整块清零。
- **归约默认轴**：`sum(t)` 的默认 `axis = -1` 表示全归约，`keep_dims` 仅在显式轴下生效。
- **`hessian`** 由 `jacobian(grad(f), x)` 拼成，输入需为 2D 行向量（`[1, n]`），属实验性接口。

## 质量

- 测试：`moon test -p algodiff --target all`，14 项差分测试覆盖一元/二元算子的数组分支、混合 tag 序、广播收缩与 `matmul` 四种操作数组合；一元/二元梯度均与中心差分（`h = 1e-6`，相对 1e-4）逐元素对比。
- 覆盖率：`ops_siso.mbt` 99.3%、`ops_piso.mbt` 98.3%、`builder.mbt` 95.9%、`api.mbt` 93.9%、`ops_arr.mbt` 93.3%。
- 变异：`scripts/mutation_test.mjs` 的 M23 覆盖 ReLU 数组掩码。

## 相关

- [接口契约](./pkg.generated.mbti)
- [神经网络](../neural/README.md)
- [优化器](../optimise/README.md)