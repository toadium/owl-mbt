# sparse

稀疏矩阵（CSR）：三元组/稠密构造、矩阵乘法、matvec、转置、缩放、三角求解、共轭梯度、回写稠密。

[← 返回总览](../README.md)

## 安装

```bash
moon add walkzzz/owl_mbt@0.3.41
```

```moonbit
// moon.pkg
import {
  "walkzzz/owl_mbt/sparse" as @sparse
}
```

## 主要接口

| 接口 | 说明 |
|---|---|
| `from_triplets(rows, cols, row_idx, col_idx, vals)` | 由 (i, j, v) 构造 CSR；同列相加、精确零丢弃、越界拒绝 |
| `from_dense(x)` / `to_dense(a)` | 与 2 维 `Ndarray` 互转（往返保序） |
| `matmul(a, b)` | 稀疏 × 稀疏，逐行累加；乘积中抵消为 0 的位置不落结构 |
| `matmul_dense(a, x)` | 稀疏 × 稠密（2 维），要求 `x` 的行数等于 `a` 的列数 |
| `matvec(a, v)` | 稀疏矩阵 × 稠密向量，长度不匹配拒绝 |
| `solve_triangular(a, b, lower, unit_diag)` | 三角求解（前代/后代）；非三角结构或缺对角项拒绝 |
| `cg(a, b, tol, max_iter)` | 共轭梯度，只承诺对称正定；`pAp <= 0` 与不收敛均抛错 |
| `transpose(a)` | 转置，非零结构随值搬运 |
| `scale(a, k)` | 按标量缩放，返回新对象 |
| `get(a, i, j)` | 取单个元素，行内二分；未命中返回 `0.0` |
| `nnz(a)` / `density(a)` | 真实非零个数 / 稀疏度 |
| `row_entries(a, i)` | 该行 `(列, 值)` 列表，按列升序 |
| `num_rows(a)` / `num_cols(a)` | 形状 |

## 示例

```moonbit
// [[1, 0, 2], [0, 0, 3], [4, 5, 0]]
let a = @sparse.from_triplets(
  3, 3,
  [0, 0, 1, 2, 2],
  [0, 2, 2, 0, 1],
  [1.0, 2.0, 3.0, 4.0, 5.0],
)
let y = @sparse.matvec(a, @ndarray.of_array([1.0, 2.0, 3.0], [3]))
// y = [7, 9, 14]

let c = @sparse.to_dense(@sparse.matmul(a, a))       // a·a，3×3 稠密矩阵
let d = @sparse.matmul_dense(a, @ndarray.of_arrays([[1.0], [2.0], [3.0]]))
let back = @sparse.to_dense(@sparse.transpose(a))   // 3×3 稠密矩阵

// 三角求解：[[1,0],[3,2]] x = [1, 8] → x = [-1, 5.5]
let l = @sparse.from_triplets(2, 2, [0, 1, 1], [0, 0, 1], [1.0, 3.0, 2.0])
let xt = @sparse.solve_triangular(l, @ndarray.of_array([1.0, 8.0], [2]), true, false)

// 共轭梯度：三对角 SPD，tol = 1e-12
let spd = @sparse.from_triplets(
  3, 3, [0, 0, 1, 1, 1, 2, 2], [0, 1, 0, 1, 2, 1, 2],
  [4.0, -1.0, -1.0, 4.0, -1.0, -1.0, 4.0],
)
let xs = @sparse.cg(spd, @ndarray.of_array([1.0, 1.0, 1.0], [3]), 1.0e-12, 100)
```

## 行为说明

- 构造后不变量：`indptr` 单调、行内列号严格递增、`values` 不含精确 `0.0`。
  因此 `nnz` 是真实非零数，`get` 可以二分。
- 形状为负、三个数组不等长、下标越界、`from_dense` 收到非 2 维、`matvec` 向量长度
  或秩不对、`matmul` 的 `a.cols != b.rows`、`matmul_dense` 的行数不等于 `a.cols`，
  一律抛 `InvalidArgument`，不做静默截断。
- 行内合并用插入排序：单行非零数很大时退化为 O(k²)。CSR 的典型行非零数很小，
  真出现长行再换堆排序。
- `solve_triangular` 要求结构上真的是三角：下三角遇 `j > i`、上三角遇 `j < i` 抛错，
  不静默忽略；非 `unit_diag` 时对角项必须存在（构造不变量已保证不会存 0.0，故只查存在性）。
- `cg` 只承诺对称正定：`pAp <= 0` 立刻抛错，`max_iter` 次不收敛也抛错（带残差）；
  `tol` 必须为正有限值。非对称或不定系统请 `to_dense` + `@linalg.linsolve_lu`。
- 不提供稀疏 LU/Cholesky 等专用分解（README「尚未移植」仍有记录；需要时 `to_dense` + `linsolve_lu`）。

## 相关

- [接口契约](./pkg.generated.mbti)
- [N 维数组](../ndarray/README.md)
- [线性代数](../linalg/README.md)