///|
/// BLAS 核心子集（稠密）：`axpy` / `gemv` / `gemm`。
///
/// 边界：
/// - 只做 `y + alpha·x`、`A·x`、`A·B` 三种运算，不含 alpha/beta 的组合形式
///   （`gemm` 就是 `A·B`；要 `A·B + C` 由调用方叠加）。
/// - 稀疏左操作数不走这里：稀疏 × 稠密向量用 `@sparse.matvec`，稀疏 × 稠密矩阵用
///   `@sparse.matmul_dense`——两者都把结构留在 CSR 上，不先 `to_dense`，也不复制这里的循环。
/// - 形状不匹配一律抛 `InvalidArgument`，不做静默截断或按行数当行长。
/// - 零长度维度合法：`m×0` 的 `gemv` 返回 `m` 个 0，`m×0` 乘 `0×n` 的 `gemm` 返回 `m×n` 的 0。

///|
/// `y + alpha * x`，逐元素，返回新向量。
pub fn axpy(
  alpha : Double,
  x : @ndarray.Ndarray,
  y : @ndarray.Ndarray,
) -> @ndarray.Ndarray raise {
  let xs = x.shape
  let ys = y.shape
  if xs.length() != 1 || ys.length() != 1 {
    raise @core.OwlError::InvalidArgument("axpy: x and y must be 1-D")
  }
  if xs[0] != ys[0] {
    raise @core.OwlError::InvalidArgument(
      "axpy: x and y must have the same length, got \{xs[0]} and \{ys[0]}",
    )
  }
  let n = xs[0].to_int()
  let out = Array::make(n, 0.0)
  for i in 0..<n {
    out[i] = y.data[i] + alpha * x.data[i]
  }
  @ndarray.of_array(out, [n])
}

///|
/// `A·x`：`A` 为 `m × n` 稠密矩阵，`x` 为长度 `n` 的向量，返回长度 `m`。
pub fn gemv(
  a : @ndarray.Ndarray,
  x : @ndarray.Ndarray,
) -> @ndarray.Ndarray raise {
  let as_ = a.shape
  let xs = x.shape
  if as_.length() != 2 {
    raise @core.OwlError::InvalidArgument("gemv: a must be 2-D")
  }
  if xs.length() != 1 || xs[0] != as_[1] {
    raise @core.OwlError::InvalidArgument(
      "gemv: x must be a vector of length \{as_[1]}, got rank \{xs.length()}",
    )
  }
  let m = as_[0].to_int()
  let n = as_[1].to_int()
  let out = Array::make(m, 0.0)
  for i in 0..<m {
    let mut s = 0.0
    for j in 0..<n {
      s = s + a.data[i * n + j] * x.data[j]
    }
    out[i] = s
  }
  @ndarray.of_array(out, [m])
}

///|
/// `A·B`：`A` 为 `m × k`、`B` 为 `k × n`，返回 `m × n`。
pub fn gemm(
  a : @ndarray.Ndarray,
  b : @ndarray.Ndarray,
) -> @ndarray.Ndarray raise {
  let as_ = a.shape
  let bs = b.shape
  if as_.length() != 2 || bs.length() != 2 {
    raise @core.OwlError::InvalidArgument("gemm: a and b must be 2-D")
  }
  let m = as_[0].to_int()
  let k = as_[1].to_int()
  let k2 = bs[0].to_int()
  let n = bs[1].to_int()
  if k != k2 {
    raise @core.OwlError::InvalidArgument(
      "gemm: inner dimensions disagree, a is \{as_[0]} x \{as_[1]}, b is \{bs[0]} x \{bs[1]}",
    )
  }
  let out = Array::make(m * n, 0.0)
  for i in 0..<m {
    for l in 0..<k {
      let av = a.data[i * k + l]
      for j in 0..<n {
        out[i * n + j] = out[i * n + j] + av * b.data[l * n + j]
      }
    }
  }
  @ndarray.of_array(out, [m, n])
}
