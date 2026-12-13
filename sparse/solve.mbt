///|
/// 稀疏求解器：三角求解与共轭梯度。
///
/// 边界（写在契约里，不在实现里猜）：
/// - `solve_triangular` 只接受**结构上真的是**下/上三角的矩阵。行内出现反向的非零
///   （下三角里 j > i，或上三角里 j < i）会抛 `InvalidArgument`，而不是静默忽略——
///   忽略会返回一个不报错的错误解。
/// - `cg` 只承诺对称正定（SPD）。`pAp <= 0` 说明矩阵非正定或非对称，立刻抛错；
///   不收敛也抛错，错误信息带迭代次数与残差。非对称系统请 `to_dense` + `linsolve_lu`。

///|
/// 三角求解：解 `A x = b`，`A` 为 `n × n` 三角阵。
///
/// - `lower = true` 走前代，`false` 走后代；
/// - `unit_diag = true` 时对角按 1 处理，不读取存储值（也不要求对角非零）；
/// - 方阵、一维右端、长度一致、结构真的是三角、非单位对角时对角项存在，五项任一不满足即抛错。
pub fn SparseMatrix::solve_triangular(
  self : SparseMatrix,
  b : @ndarray.Ndarray,
  lower : Bool,
  unit_diag : Bool,
) -> @ndarray.Ndarray raise {
  let n = self.rows
  if self.cols != n {
    raise @core.OwlError::InvalidArgument(
      "sparse: solve_triangular requires a square matrix, got \{self.rows} x \{self.cols}",
    )
  }
  let bs = b.shape
  if bs.length() != 1 || bs[0].to_int() != n {
    raise @core.OwlError::InvalidArgument(
      "sparse: solve_triangular expects a vector of length \{n}",
    )
  }
  let x = Array::make(n, 0.0)
  if lower {
    for i in 0..<n {
      let mut sum = b.data[i]
      let mut diag = 0.0
      let mut has_diag = false
      for k in self.indptr[i]..<self.indptr[i + 1] {
        let j = self.indices[k]
        let a = self.values[k]
        if j > i {
          raise @core.OwlError::InvalidArgument(
            "sparse: solve_triangular(lower) got an entry above the diagonal at row \{i}",
          )
        } else if j == i {
          diag = a
          has_diag = true
        } else {
          sum = sum - a * x[j]
        }
      }
      if unit_diag {
        x[i] = sum
      } else {
        // 构造不变量保证 `values` 不含 0.0，因此这里只可能是「缺项」而不是「存了零」
        if !has_diag {
          raise @core.OwlError::InvalidArgument(
            "sparse: solve_triangular found no diagonal entry at row \{i}",
          )
        }
        x[i] = sum / diag
      }
    }
  } else {
    for step in 0..<n {
      let i = n - 1 - step
      let mut sum = b.data[i]
      let mut diag = 0.0
      let mut has_diag = false
      for k in self.indptr[i]..<self.indptr[i + 1] {
        let j = self.indices[k]
        let a = self.values[k]
        if j < i {
          raise @core.OwlError::InvalidArgument(
            "sparse: solve_triangular(upper) got an entry below the diagonal at row \{i}",
          )
        } else if j == i {
          diag = a
          has_diag = true
        } else {
          sum = sum - a * x[j]
        }
      }
      if unit_diag {
        x[i] = sum
      } else {
        // 构造不变量保证 `values` 不含 0.0，因此这里只可能是「缺项」而不是「存了零」
        if !has_diag {
          raise @core.OwlError::InvalidArgument(
            "sparse: solve_triangular found no diagonal entry at row \{i}",
          )
        }
        x[i] = sum / diag
      }
    }
  }
  @ndarray.of_array(x, [n])
}

///|
/// 共轭梯度：解对称正定系统 `A x = b`，从零初值出发。
///
/// - 停止判据 `||r||₂ <= tol * max(1, ||b||₂)`，`tol` 必须为正有限值；
/// - 零右端直接返回零解（0 次迭代）；
/// - `pAp <= 0` 抛错（非正定 / 非对称）；`max_iter` 次后仍不收敛也抛错，信息带残差。
pub fn SparseMatrix::cg(
  self : SparseMatrix,
  b : @ndarray.Ndarray,
  tol : Double,
  max_iter : Int32,
) -> @ndarray.Ndarray raise {
  let n = self.rows
  if self.cols != n {
    raise @core.OwlError::InvalidArgument(
      "sparse: cg requires a square matrix, got \{self.rows} x \{self.cols}",
    )
  }
  let bs = b.shape
  if bs.length() != 1 || bs[0].to_int() != n {
    raise @core.OwlError::InvalidArgument(
      "sparse: cg expects a vector of length \{n}",
    )
  }
  if !(tol > 0.0) || tol > 1.0e6 {
    raise @core.OwlError::InvalidArgument(
      "sparse: cg tolerance must be positive and finite",
    )
  }
  if max_iter < 0 {
    raise @core.OwlError::InvalidArgument(
      "sparse: cg max_iter must be non-negative",
    )
  }
  let x = Array::make(n, 0.0)
  let r = Array::make(n, 0.0)
  let mut bnorm2 = 0.0
  for i in 0..<n {
    r[i] = b.data[i]
    bnorm2 = bnorm2 + r[i] * r[i]
  }
  let scale = if bnorm2 > 1.0 { bnorm2.sqrt() } else { 1.0 }
  let target = tol * scale
  let mut rs = bnorm2
  if rs.sqrt() <= target {
    return @ndarray.of_array(x, [n])
  }
  let p = Array::make(n, 0.0)
  for i in 0..<n {
    p[i] = r[i]
  }
  for _it in 1..<=max_iter {
    let ap = Array::make(n, 0.0)
    for i in 0..<n {
      let mut s = 0.0
      for k in self.indptr[i]..<self.indptr[i + 1] {
        s = s + self.values[k] * p[self.indices[k]]
      }
      ap[i] = s
    }
    let mut pap = 0.0
    for i in 0..<n {
      pap = pap + p[i] * ap[i]
    }
    if pap <= 0.0 {
      raise @core.OwlError::InvalidArgument(
        "sparse: cg requires a positive-definite matrix (pAp = \{pap})",
      )
    }
    let alpha = rs / pap
    for i in 0..<n {
      x[i] = x[i] + alpha * p[i]
      r[i] = r[i] - alpha * ap[i]
    }
    let mut rs_new = 0.0
    for i in 0..<n {
      rs_new = rs_new + r[i] * r[i]
    }
    if rs_new.sqrt() <= target {
      return @ndarray.of_array(x, [n])
    }
    let beta = rs_new / rs
    for i in 0..<n {
      p[i] = r[i] + beta * p[i]
    }
    rs = rs_new
  }
  raise @core.OwlError::InvalidArgument(
    "sparse: cg did not converge in \{max_iter} iterations (residual \{rs.sqrt()})",
  )
}
