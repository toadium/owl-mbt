///|
/// Number of rows (assumes 2D).
pub fn row_num(x : Ndarray) -> Int32 {
  x.shape[0]
}

///|
/// Number of columns (assumes 2D).
pub fn col_num(x : Ndarray) -> Int32 {
  x.shape[1]
}

///|
/// Extract a single row.
/// Raises `InvalidArgument` for a non-2D input and `OutOfRange` when `i` is
/// outside `0 ..< row_num(x)`; previously the index was used unguarded and a
/// bad value read past the buffer.
pub fn row(x : Ndarray, i : Int32) -> Ndarray raise {
  if x.shape.length() != 2 {
    raise @core.OwlError::InvalidArgument("row: input must be 2-D")
  }
  let r = x.shape[0]
  if i < 0 || i >= r {
    raise @core.OwlError::OutOfRange(index=i, bound=r)
  }
  let cols = x.shape[1]
  let data = FixedArray::make(cols, 0.0)
  for j in 0..<cols {
    data[j] = x.data[i * cols + j]
  }
  { shape: [cols], data, }
}

///|
/// Extract multiple rows.
/// Every index is validated (`OutOfRange`) before any element is read, so a bad
/// index can no longer read past the buffer; non-2D input raises
/// `InvalidArgument`.
pub fn rows(x : Ndarray, indices : Array[Int32]) -> Ndarray raise {
  if x.shape.length() != 2 {
    raise @core.OwlError::InvalidArgument("rows: input must be 2-D")
  }
  let cols = x.shape[1]
  let r = x.shape[0]
  for k in 0..<indices.length() {
    let idx = indices[k]
    if idx < 0 || idx >= r {
      raise @core.OwlError::OutOfRange(index=idx, bound=r)
    }
  }
  let out = indices.length()
  let data = FixedArray::make(out * cols, 0.0)
  for k in 0..<out {
    for j in 0..<cols {
      data[k * cols + j] = x.data[indices[k] * cols + j]
    }
  }
  { shape: [out, cols], data, }
}

///|
/// Extract diagonal.
/// Raises `InvalidArgument` for a non-2D input (a 1-D input used to reach
/// `shape[1]` and panic; `diag` of a vector is not defined here).
pub fn diag(x : Ndarray, k~ : Int32 = 0) -> Ndarray raise {
  if x.shape.length() != 2 {
    raise @core.OwlError::InvalidArgument("diag: input must be 2-D")
  }
  let rows = x.shape[0]
  let cols = x.shape[1]
  let kv = k
  let mut n = 0
  if kv >= 0 {
    n = if rows < cols - kv { rows } else { cols - kv }
  } else {
    n = if rows + kv < cols { rows + kv } else { cols }
  }
  if n < 0 {
    n = 0
  }
  let data = FixedArray::make(n, 0.0)
  for i in 0..<n {
    let r = if kv >= 0 { i } else { i - kv }
    let c = if kv >= 0 { i + kv } else { i }
    data[i] = x.data[r * cols + c]
  }
  { shape: [n], data, }
}

///|
/// Convert 2D array to array of row ndarrays.
/// A non-2-D input used to read `shape[1]` and panic (1-D) or silently trim
/// (3-D); it now raises `InvalidArgument`.
pub fn to_rows(x : Ndarray) -> Array[Ndarray] raise {
  if x.shape.length() != 2 {
    raise @core.OwlError::InvalidArgument("to_rows: input must be 2-D")
  }
  let r = x.shape[0]
  let c = x.shape[1]
  Array::makei(r, fn(i) {
    let data = FixedArray::make(c, 0.0)
    for j in 0..<c {
      data[j] = x.data[i * c + j]
    }
    { shape: [c], data, }
  })
}

///|
/// Convert array of row ndarrays to 2D array.
/// Every element must be a 1-D vector of the same length; otherwise the result
/// would either drop tail elements (the old code took the *row count* of the
/// first element as the column width) or read past a shorter row. Both cases
/// now raise `InvalidArgument`. An empty list yields `[0, 0]`.
pub fn of_rows(arrs : Array[Ndarray]) -> Ndarray raise {
  let r = arrs.length()
  if r == 0 {
    return { shape: [0, 0], data: FixedArray::make(0, 0.0), }
  }
  if arrs[0].shape.length() != 1 {
    raise @core.OwlError::InvalidArgument("of_rows: rows must be 1-D")
  }
  let c = arrs[0].shape[0]
  for i in 1..<r {
    if arrs[i].shape.length() != 1 || arrs[i].shape[0] != c {
      raise @core.OwlError::InvalidArgument(
        "of_rows: rows must all have the same length",
      )
    }
  }
  let data = FixedArray::make(r * c, 0.0)
  for i in 0..<r {
    for j in 0..<c {
      data[i * c + j] = arrs[i].data[j]
    }
  }
  { shape: [r, c], data, }
}

///|
/// Convert 2D array to array of column ndarrays.
/// Same rank contract as `to_rows`.
pub fn to_cols(x : Ndarray) -> Array[Ndarray] raise {
  if x.shape.length() != 2 {
    raise @core.OwlError::InvalidArgument("to_cols: input must be 2-D")
  }
  let r = x.shape[0]
  let c = x.shape[1]
  Array::makei(c, fn(j) {
    let data = FixedArray::make(r, 0.0)
    for i in 0..<r {
      data[i] = x.data[i * c + j]
    }
    { shape: [r], data, }
  })
}

///|
/// Convert array of column ndarrays to 2D array.
/// Same contract as `of_rows`: every element must be a 1-D vector of equal
/// length, otherwise `InvalidArgument` (a ragged column used to read past the
/// shorter buffer). An empty list yields `[0, 0]`.
pub fn of_cols(arrs : Array[Ndarray]) -> Ndarray raise {
  let c = arrs.length()
  if c == 0 {
    return { shape: [0, 0], data: FixedArray::make(0, 0.0), }
  }
  if arrs[0].shape.length() != 1 {
    raise @core.OwlError::InvalidArgument("of_cols: columns must be 1-D")
  }
  let r = arrs[0].shape[0]
  for j in 1..<c {
    if arrs[j].shape.length() != 1 || arrs[j].shape[0] != r {
      raise @core.OwlError::InvalidArgument(
        "of_cols: columns must all have the same length",
      )
    }
  }
  let data = FixedArray::make(r * c, 0.0)
  for j in 0..<c {
    for i in 0..<r {
      data[i * c + j] = arrs[j].data[i]
    }
  }
  { shape: [r, c], data, }
}

///|
/// Matrix dot product.
/// For 1D x 1D: scalar (inner product).
/// For 2D x 2D: matrix multiplication.
/// For 1D x 2D: vector-matrix product.
/// For 2D x 1D: matrix-vector product.
/// Note: `algodiff.matmul` is the AD-wrapped equivalent.
pub fn dot(x : Ndarray, y : Ndarray) -> Ndarray raise {
  let ndx = x.shape.length()
  let ndy = y.shape.length()
  match ndx {
    1 =>
      match ndy {
        // inner product
        1 => {
          let n = x.data.length()
          if y.data.length() != n {
            raise @core.OwlError::InvalidArgument(
              "dot: vector lengths must match",
            )
          }
          let mut s = 0.0
          for i in 0..<n {
            s += x.data[i] * y.data[i]
          }
          create([1], s)
        }
        // vector @ matrix
        2 => {
          let n = x.data.length()
          if y.shape[0] != n {
            raise @core.OwlError::InvalidArgument("dot: dimension mismatch")
          }
          let m = y.shape[1]
          let data = FixedArray::make(m, 0.0)
          for j in 0..<m {
            let mut s = 0.0
            for i in 0..<n {
              s += x.data[i] * y.data[i * m + j]
            }
            data[j] = s
          }
          { shape: [m], data, }
        }
        _ =>
          raise @core.OwlError::InvalidArgument("dot: unsupported dimensions")
      }
    2 =>
      match ndy {
        // matrix @ vector
        1 => {
          let r = x.shape[0]
          let c = x.shape[1]
          if y.data.length() != c {
            raise @core.OwlError::InvalidArgument("dot: dimension mismatch")
          }
          let data = FixedArray::make(r, 0.0)
          for i in 0..<r {
            let mut s = 0.0
            for j in 0..<c {
              s += x.data[i * c + j] * y.data[j]
            }
            data[i] = s
          }
          { shape: [r], data, }
        }
        // matrix @ matrix (i-p-j order for cache locality)
        2 => {
          let r = x.shape[0]
          let k = x.shape[1]
          let c = y.shape[1]
          if y.shape[0] != k {
            raise @core.OwlError::InvalidArgument("dot: dimension mismatch")
          }
          let data = FixedArray::make(r * c, 0.0)
          let xd = x.data
          let yd = y.data
          for i in 0..<r {
            let row_off = i * c
            for p in 0..<k {
              let x_ip = xd[i * k + p]
              let y_off = p * c
              for j in 0..<c {
                data[row_off + j] += x_ip * yd[y_off + j]
              }
            }
          }
          { shape: [r, c], data, }
        }
        _ =>
          raise @core.OwlError::InvalidArgument("dot: unsupported dimensions")
      }
    _ => raise @core.OwlError::InvalidArgument("dot: unsupported dimensions")
  }
}

///|
/// Trace of a 2D matrix.
/// Raises `InvalidArgument` for a non-2D input.
pub fn trace(x : Ndarray) -> Double raise {
  if x.shape.length() != 2 {
    raise @core.OwlError::InvalidArgument("trace: input must be 2-D")
  }
  let n = if x.shape[0] < x.shape[1] { x.shape[0] } else { x.shape[1] }
  let c = x.shape[1]
  let mut s = 0.0
  for i in 0..<n {
    s += x.data[i * c + i]
  }
  s
}
