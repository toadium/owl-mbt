# linalg

线性代数：LU / Cholesky / SVD 分解、行列式、求逆、线性求解，以及 BLAS 子集（`axpy` / `gemv` / `gemm`）。

[← 返回总览](../README.md)

## 安装

```bash
moon add walkzzz/owl_mbt@0.3.43
```

```moonbit
// moon.pkg
import {
  "walkzzz/owl_mbt/linalg" as @linalg,
  "walkzzz/owl_mbt/ndarray" as @ndarray
}
```

## 主要接口

| 接口 | 说明 |
|---|---|
| `det(x)` | 行列式 |
| `inv(x)` | 求逆 |
| `lu(x)` | LU 分解，返回 `(L, U, perm)` |
| `chol(x, upper?)` | Cholesky 分解 |
| `svd(x)` | SVD，返回 `(U, S, V)` |
| `linsolve_lu(a, b)` | 用 LU 求解 `Ax = b` |
| `is_symmetric` / `is_diag` / `is_triu` / `is_tril` | 矩阵性质判定 |
| `axpy(alpha, x, y)` | `y + alpha·x`，1-D 等长，返回新数组 |
| `gemv(a, x)` | 稠密 `A·x`：`A` 为 `m×k`、`x` 长度 `k`，返回长度 `m` |
| `gemm(a, b)` | 稠密 `A·B`：`A` 为 `m×k`、`B` 为 `k×n`，返回 `m×n`；不含 alpha/beta |

## 示例

```moonbit
let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])

let d = @linalg.det(a)          // -2.0
let inv_a = @linalg.inv(a)
let (l, u, perm) = @linalg.lu(a)
let (u_mat, s, v) = @linalg.svd(a)
```

求解：

```moonbit
let b = @ndarray.of_arrays([[5.0], [11.0]])
let x = @linalg.linsolve_lu(a, b)
```

## 行为说明

- 奇异矩阵的 `det`/`inv`/`lu` 可能抛 `OwlError`，调用前可先用 `is_diag` 等做形状检查。
- 数值容差与基准见 `docs/benchmark.md`；32×32 求逆、16×16 SVD 有性能基线。
- 输入统一为 `Ndarray`（二维矩阵），不做自动展平；`axpy` 只接受 1-D。
- `gemv` / `gemm` 只做稠密；稀疏左操作数用 `@sparse.matvec` / `@sparse.matmul_dense`，
  它们把结构留在 CSR 上，不先 `to_dense`。
- 形状不符（含内维不一致）一律抛 `InvalidArgument`；零长度维度合法（`m×0` 乘 `0×n` 得 `m×n` 的全零）。

## 相关

- [接口契约](./pkg.generated.mbti)
- [N 维数组](../ndarray/README.md)
- [基准报告](../docs/benchmark.md)