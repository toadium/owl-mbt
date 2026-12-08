///|
/// Element-wise atan2(y, x) = atan(y / x) with broadcasting.
pub fn atan2(y : Ndarray, x : Ndarray) -> Ndarray raise {
  _broadcasted_op(y, x, fn(a, b) { @math.atan2(a, b) })
}

///|
/// atan2 of scalar and array: atan2(a, x).
pub fn scalar_atan2(a : Double, x : Ndarray) -> Ndarray {
  _map_elem(x, fn(v) { @math.atan2(a, v) })
}

///|
/// atan2 of array and scalar: atan2(x, a).
pub fn atan2_scalar(x : Ndarray, a : Double) -> Ndarray {
  _map_elem(x, fn(v) { @math.atan2(v, a) })
}

///|
/// Clip elements to [amin, amax].
pub fn clip_by_value(
  x : Ndarray,
  amin~ : Double = -1.7976931348623157e308,
  amax~ : Double = 1.7976931348623157e308,
) -> Ndarray {
  _map_elem(x, fn(v) {
    if v < amin {
      amin
    } else if v > amax {
      amax
    } else {
      v
    }
  })
}

///|
/// Clip array so its L2 norm does not exceed clip_norm.
pub fn clip_by_l2norm(clip_norm : Double, x : Ndarray) -> Ndarray {
  let l2 = l2norm_(x)
  if l2 > clip_norm {
    mul_scalar(x, clip_norm / l2)
  } else {
    x
  }
}

///|
/// Normalize an axis argument against a rank.
///
/// Negative axes count from the back (`-1` is the last axis). Out-of-range
/// values raise instead of silently folding into some other axis or indexing
/// past the shape array.
fn _normalize_axis(op : String, axis : Int32, rank : Int32) -> Int32 raise {
  let ax = if axis < 0 { rank + axis } else { axis }
  if ax < 0 || ax >= rank {
    raise @core.OwlError::InvalidArgument(
      "\{op}: axis \{axis} is out of range for rank \{rank}",
    )
  }
  ax
}

///|
/// Public form of the axis normalizer, for packages that reduce or permute
/// arrays themselves (e.g. `@algodiff.sum`) and must agree with `@ndarray`.
pub fn axis_index(op : String, axis : Int32, rank : Int32) -> Int32 raise {
  _normalize_axis(op, axis, rank)
}

///|
/// Sum over the leading axes up to and including `axis`; the result keeps
/// `dims[axis+1:]`. `axis` accepts negative values (`-1` is the last axis);
/// out-of-range values raise instead of indexing past the shape array.
pub fn sum_slices(x : Ndarray, axis~ : Int32 = 0) -> Ndarray raise {
  let dims = x.shape
  let rank = dims.length()
  let axis = _normalize_axis("sum_slices", axis, rank)
  let result_shape = Array::makei(rank - axis - 1, fn(i) { dims[axis + 1 + i] })
  let mut num_rows = 1
  for i in 0..<=axis {
    num_rows *= dims[i]
  }
  // A zero-length leading block (e.g. shape [0, 3]) has nothing to add up:
  // every output cell is the empty sum 0.0. Dividing by num_rows used to abort.
  if num_rows == 0 {
    let mut n = 1
    for v in result_shape {
      n *= v
    }
    return { shape: result_shape, data: FixedArray::make(n, 0.0), }
  }
  let num_cols = x.data.length() / num_rows
  let data = FixedArray::make(num_cols, 0.0)
  for j in 0..<num_cols {
    let mut s = 0.0
    for i in 0..<num_rows {
      s += x.data[i * num_cols + j]
    }
    data[j] = s
  }
  { shape: result_shape, data, }
}

///|
/// log(sum(exp(x))) scalar version.
pub fn log_sum_exp_(x : Ndarray) -> Double raise {
  let m = max_(x)
  let mut s = 0.0
  for i in 0..<x.data.length() {
    s += @math.exp(x.data[i] - m)
  }
  m + @math.ln(s)
}

///|
/// log(sum(exp(x))) along an axis.
///
/// `axis` defaults to `None`, which reduces the whole array (Owl-compatible).
/// An explicit axis — including a negative one — is honored and bounds-checked,
/// so `axis=-1` reduces the last axis rather than the entire array.
pub fn log_sum_exp(
  x : Ndarray,
  axis~ : Int32? = None,
  keep_dims~ : Bool = true,
) -> Ndarray raise {
  match axis {
    None => create([1], log_sum_exp_(x))
    Some(axis) => {
      let ax = _normalize_axis("log_sum_exp", axis, x.shape.length())
      let m = max(x, axis=Some(ax), keep_dims~)
      let shifted = sub(x, m)
      let exp_shifted = exp(shifted)
      let s = sum(exp_shifted, axis=Some(ax), keep_dims~)
      let log_s = _map_elem(s, fn(v) { @math.ln(v) })
      add(m, log_s)
    }
  }
}

///|
/// Softmax along an axis.
///
/// `axis` defaults to the last dimension and accepts negative values, matching
/// `log_sum_exp`'s explicit-axis form. `log_sum_exp` can also reduce the whole
/// array (`axis=None`); softmax has no such mode because a scalar has nothing
/// to normalize against — instead a rank-0 input returns the scalar `1.0`.
pub fn softmax(x : Ndarray, axis~ : Int32 = -1) -> Ndarray raise {
  // A rank-0 array has a single element, so its softmax is 1.0 by definition.
  // This used to raise from the axis normalizer, which made softmax(scalar)
  // fail while log_sum_exp(scalar) succeeded.
  if x.shape.length() == 0 {
    return { shape: x.shape.copy(), data: FixedArray::make(1, 1.0), }
  }
  let ax = _normalize_axis("softmax", axis, x.shape.length())
  // Fast path: 1D softmax (most common in ML)
  if x.shape.length() == 1 {
    let n = x.data.length()
    if n == 0 {
      return { shape: x.shape.copy(), data: FixedArray::make(0, 0.0), }
    }
    let data = FixedArray::make(n, 0.0)
    let xd = x.data
    // Find max for numerical stability
    let mut m = xd[0]
    for i in 1..<n {
      if xd[i] > m {
        m = xd[i]
      }
    }
    // exp(x - max) and sum in one pass
    let mut s = 0.0
    for i in 0..<n {
      let e = @math.exp(xd[i] - m)
      data[i] = e
      s += e
    }
    // Normalize in-place
    for i in 0..<n {
      data[i] /= s
    }
    return { shape: x.shape.copy(), data, }
  }
  let m = max(x, axis=Some(ax), keep_dims=true)
  let shifted = sub(x, m)
  let e = exp(shifted)
  let s = sum(e, axis=Some(ax), keep_dims=true)
  div(e, s)
}

///|
/// Check if all elements are approximately equal to a scalar.
pub fn approx_equal_scalar(
  x : Ndarray,
  b : Double,
  eps~ : Double = 1.0e-6,
) -> Bool {
  for i in 0..<x.data.length() {
    if (x.data[i] - b).abs() >= eps {
      return false
    }
  }
  true
}

///|
/// Element-wise approximate equality. Returns boolean array (1.0 if approx equal, 0.0 otherwise).
pub fn approx_elt_equal(
  x : Ndarray,
  y : Ndarray,
  eps~ : Double = 1.0e-6,
) -> Ndarray raise {
  _broadcasted_op(x, y, fn(a, b) { if (a - b).abs() < eps { 1.0 } else { 0.0 } })
}

///|
/// Element-wise approximate equality with a scalar. Returns boolean array.
pub fn approx_elt_equal_scalar(
  x : Ndarray,
  a : Double,
  eps~ : Double = 1.0e-6,
) -> Ndarray {
  _map_elem(x, fn(v) { if (v - a).abs() < eps { 1.0 } else { 0.0 } })
}
