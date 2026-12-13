///|
/// 稀疏矩阵（CSR 格式）。
///
/// 只做 Owl_sparse 里最常用的一块：由三元组或稠密矩阵构造、与向量相乘、
/// 转置、按标量缩放、回写稠密。目的是先把「稀疏结构 → 数值结果」这条路
/// 走通并有测试兜住，而不是一次性把 SuiteSparse 那套全搬过来。
///
/// 存储不变量（构造后恒成立，外部无法破坏）：
/// - `indptr.length() == rows + 1`，`indptr[0] == 0`，`indptr[rows] == nnz`；
/// - `indices` 在每行内严格递增（同列重复项已在构造时相加合并）；
/// - `values` 不含精确的 0.0 项（`x + (-x)` 这类抵消会被丢掉）。
///
/// 因此 `nnz` 就是真正的非零个数，行内查找可以二分。

///|
pub struct SparseMatrix {
  rows : Int32
  cols : Int32
  indptr : Array[Int32]
  indices : Array[Int32]
  values : Array[Double]
}

///|
/// 行数。
pub fn SparseMatrix::num_rows(self : SparseMatrix) -> Int32 {
  self.rows
}

///|
/// 列数。
pub fn SparseMatrix::num_cols(self : SparseMatrix) -> Int32 {
  self.cols
}

///|
/// 非零元素个数（构造时已合并同列、丢弃精确零，故与存储长度一致）。
pub fn SparseMatrix::nnz(self : SparseMatrix) -> Int32 {
  self.values.length()
}

///|
/// 稀疏度：非零个数 / 总元素数。空矩阵定义为 0.0。
pub fn SparseMatrix::density(self : SparseMatrix) -> Double {
  let total = self.rows * self.cols
  if total == 0 {
    return 0.0
  }
  self.nnz().to_double() / total.to_double()
}

///|
/// 由三元组 (i, j, v) 构造 CSR。
///
/// - 形状必须非负；三个数组必须等长；下标必须落在形状内，否则抛 InvalidArgument。
/// - 同一 (i, j) 的重复项相加；相加后恰为 0.0 的项被丢弃。
/// - 计数排序建 `indptr`，行内再按列插入排序并合并，复杂度 O(nnz + Σ 行内 nnz²)。
pub fn from_triplets(
  rows : Int32,
  cols : Int32,
  row_idx : Array[Int32],
  col_idx : Array[Int32],
  vals : Array[Double],
) -> SparseMatrix raise {
  if rows < 0 || cols < 0 {
    raise @core.OwlError::InvalidArgument(
      "sparse: shape must be non-negative, got \{rows} x \{cols}",
    )
  }
  let n = row_idx.length()
  if col_idx.length() != n || vals.length() != n {
    raise @core.OwlError::InvalidArgument(
      "sparse: triplet arrays must have the same length",
    )
  }
  for k in 0..<n {
    let i = row_idx[k]
    let j = col_idx[k]
    if i < 0 || i >= rows || j < 0 || j >= cols {
      raise @core.OwlError::InvalidArgument(
        "sparse: triplet (\{i}, \{j}) is out of bounds for \{rows} x \{cols}",
      )
    }
  }
  // 计数排序：count[r] 就是第 r 行的起始偏移
  let count = Array::make(rows + 1, 0)
  for k in 0..<n {
    count[row_idx[k] + 1] = count[row_idx[k] + 1] + 1
  }
  for r in 0..<rows {
    count[r + 1] = count[r + 1] + count[r]
  }
  let cursor = Array::make(rows, 0)
  let idx = Array::make(n, 0)
  let val = Array::make(n, 0.0)
  for k in 0..<n {
    let r = row_idx[k]
    let pos = count[r] + cursor[r]
    idx[pos] = col_idx[k]
    val[pos] = vals[k]
    cursor[r] = cursor[r] + 1
  }
  let indptr = Array::make(rows + 1, 0)
  let out_idx : Array[Int32] = []
  let out_val : Array[Double] = []
  for r in 0..<rows {
    let start = count[r]
    let end = count[r + 1]
    // 行内按列插入排序：一行通常只有少数非零，比整表排序更划算
    if end > start + 1 {
      for a in (start + 1)..<end {
        let col = idx[a]
        let v = val[a]
        let mut b = a
        while b > start && idx[b - 1] > col {
          idx[b] = idx[b - 1]
          val[b] = val[b - 1]
          b = b - 1
        }
        idx[b] = col
        val[b] = v
      }
    }
    // 合并同列、丢弃精确零：这一步保证 indices 行内严格递增
    let mut p = start
    while p < end {
      let col = idx[p]
      let mut sum = val[p]
      p = p + 1
      while p < end && idx[p] == col {
        sum = sum + val[p]
        p = p + 1
      }
      if sum != 0.0 {
        out_idx.push(col)
        out_val.push(sum)
      }
    }
    indptr[r + 1] = out_idx.length()
  }
  { rows, cols, indptr, indices: out_idx, values: out_val, }
}

///|
/// 由稠密矩阵构造（只接受 2 维）；精确 0.0 不进结构。
pub fn from_dense(x : @ndarray.Ndarray) -> SparseMatrix raise {
  let shape = x.shape
  if shape.length() != 2 {
    raise @core.OwlError::InvalidArgument(
      "sparse: from_dense expects a 2-D matrix, got rank \{shape.length()}",
    )
  }
  let rows = shape[0].to_int()
  let cols = shape[1].to_int()
  let ri : Array[Int32] = []
  let ci : Array[Int32] = []
  let vv : Array[Double] = []
  for i in 0..<rows {
    for j in 0..<cols {
      let v = x.data[i * cols + j]
      if v != 0.0 {
        ri.push(i)
        ci.push(j)
        vv.push(v)
      }
    }
  }
  from_triplets(rows, cols, ri, ci, vv)
}

///|
/// 回写稠密（行主序）。
pub fn SparseMatrix::to_dense(self : SparseMatrix) -> @ndarray.Ndarray raise {
  let total = self.rows * self.cols
  let data = Array::make(total, 0.0)
  for i in 0..<self.rows {
    for k in self.indptr[i]..<self.indptr[i + 1] {
      data[i * self.cols + self.indices[k]] = self.values[k]
    }
  }
  @ndarray.of_array(data, [self.rows, self.cols])
}

///|
/// 取单个元素；行内二分查找，未命中返回 0.0（稀疏矩阵的零不存储）。
pub fn SparseMatrix::get(
  self : SparseMatrix,
  row : Int32,
  col : Int32,
) -> Double raise {
  if row < 0 || row >= self.rows || col < 0 || col >= self.cols {
    raise @core.OwlError::InvalidArgument(
      "sparse: (\{row}, \{col}) is out of bounds for \{self.rows} x \{self.cols}",
    )
  }
  let mut lo = self.indptr[row]
  let mut hi = self.indptr[row + 1] - 1
  while lo <= hi {
    let mid = (lo + hi) / 2
    let c = self.indices[mid]
    if c == col {
      return self.values[mid]
    } else if c < col {
      lo = mid + 1
    } else {
      hi = mid - 1
    }
  }
  0.0
}

///|
/// 稀疏矩阵 × 稠密向量。向量必须是一维且长度等于列数。
pub fn SparseMatrix::matvec(
  self : SparseMatrix,
  v : @ndarray.Ndarray,
) -> @ndarray.Ndarray raise {
  let vs = v.shape
  if vs.length() != 1 || vs[0].to_int() != self.cols {
    raise @core.OwlError::InvalidArgument(
      "sparse: matvec expects a vector of length \{self.cols}",
    )
  }
  let out = Array::make(self.rows, 0.0)
  for i in 0..<self.rows {
    let mut acc = 0.0
    for k in self.indptr[i]..<self.indptr[i + 1] {
      acc = acc + self.values[k] * v.data[self.indices[k]]
    }
    out[i] = acc
  }
  @ndarray.of_array(out, [self.rows])
}

///|
/// 稀疏 × 稀疏。按行累加：对 A 的每个非零 (i, k)，把 A_ik 乘到 B 的第 k 行上，
/// 用 `stamp` 记录本行被触到的列，避免重复扫描整行宽度。
/// 乘积中恰好抵消为 0.0 的位置不落结构（交给 `from_triplets` 过滤并排序）。
pub fn SparseMatrix::matmul(
  self : SparseMatrix,
  other : SparseMatrix,
) -> SparseMatrix raise {
  if self.cols != other.rows {
    raise @core.OwlError::InvalidArgument(
      "sparse: matmul dimension mismatch, \{self.rows} x \{self.cols} times \{other.rows} x \{other.cols}",
    )
  }
  let ri : Array[Int32] = []
  let ci : Array[Int32] = []
  let vv : Array[Double] = []
  let acc = Array::make(other.cols, 0.0)
  let stamp = Array::make(other.cols, -1)
  for i in 0..<self.rows {
    let touched : Array[Int32] = []
    for k in self.indptr[i]..<self.indptr[i + 1] {
      let row_b = self.indices[k]
      let a_ik = self.values[k]
      for m in other.indptr[row_b]..<other.indptr[row_b + 1] {
        let j = other.indices[m]
        if stamp[j] != i {
          stamp[j] = i
          touched.push(j)
        }
        acc[j] = acc[j] + a_ik * other.values[m]
      }
    }
    for j in touched {
      let v = acc[j]
      if v != 0.0 {
        ri.push(i)
        ci.push(j)
        vv.push(v)
      }
      acc[j] = 0.0
    }
  }
  from_triplets(self.rows, other.cols, ri, ci, vv)
}

///|
/// 稀疏 × 稠密（2 维）。稠密矩阵的行数必须等于本矩阵的列数。
pub fn SparseMatrix::matmul_dense(
  self : SparseMatrix,
  dense : @ndarray.Ndarray,
) -> @ndarray.Ndarray raise {
  let shape = dense.shape
  if shape.length() != 2 || shape[0].to_int() != self.cols {
    raise @core.OwlError::InvalidArgument(
      "sparse: matmul_dense expects a \{self.cols}-row matrix",
    )
  }
  let k = shape[1].to_int()
  let out = Array::make(self.rows * k, 0.0)
  for i in 0..<self.rows {
    for p in self.indptr[i]..<self.indptr[i + 1] {
      let row_b = self.indices[p]
      let a_ik = self.values[p]
      for j in 0..<k {
        out[i * k + j] = out[i * k + j] + a_ik * dense.data[row_b * k + j]
      }
    }
  }
  @ndarray.of_array(out, [self.rows, k])
}

///|
/// 转置：行列互换，非零结构随下标一起搬。CSR 转置等价于对 (j, i) 再建一次。
pub fn SparseMatrix::transpose(self : SparseMatrix) -> SparseMatrix raise {
  let ri : Array[Int32] = []
  let ci : Array[Int32] = []
  let vv : Array[Double] = []
  for i in 0..<self.rows {
    for k in self.indptr[i]..<self.indptr[i + 1] {
      ri.push(self.indices[k])
      ci.push(i)
      vv.push(self.values[k])
    }
  }
  from_triplets(self.cols, self.rows, ri, ci, vv)
}

///|
/// 按标量缩放（返回新对象，不改原矩阵）。
pub fn SparseMatrix::scale(self : SparseMatrix, a : Double) -> SparseMatrix {
  let values = Array::make(self.nnz(), 0.0)
  for k in 0..<self.nnz() {
    values[k] = self.values[k] * a
  }
  {
    rows: self.rows,
    cols: self.cols,
    indptr: self.indptr.copy(),
    indices: self.indices.copy(),
    values,
  }
}

///|
/// 行切片（调试与测试用）：返回该行的 (列, 值) 对，按列升序。
pub fn SparseMatrix::row_entries(
  self : SparseMatrix,
  row : Int32,
) -> Array[(Int32, Double)] raise {
  if row < 0 || row >= self.rows {
    raise @core.OwlError::InvalidArgument(
      "sparse: row \{row} is out of bounds for \{self.rows} rows",
    )
  }
  let out : Array[(Int32, Double)] = []
  for k in self.indptr[row]..<self.indptr[row + 1] {
    out.push((self.indices[k], self.values[k]))
  }
  out
}
