///|
/// Sum of all elements (scalar).
pub fn sum_(x : Ndarray) -> Double {
  let mut s = 0.0
  for i in 0..<x.data.length() {
    s += x.data[i]
  }
  s
}

///|
/// Minimum element (scalar).
pub fn min_(x : Ndarray) -> Double raise {
  if x.data.length() == 0 {
    raise @core.OwlError::InvalidArgument("min_: empty array")
  }
  let mut m = x.data[0]
  for i in 1..<x.data.length() {
    if x.data[i] < m {
      m = x.data[i]
    }
  }
  m
}

///|
/// Maximum element (scalar).
pub fn max_(x : Ndarray) -> Double raise {
  if x.data.length() == 0 {
    raise @core.OwlError::InvalidArgument("max_: empty array")
  }
  let mut m = x.data[0]
  for i in 1..<x.data.length() {
    if x.data[i] > m {
      m = x.data[i]
    }
  }
  m
}

///|
/// Generic fold along an axis.
fn _fold_along(
  f : (Double, Double) -> Double,
  m : Int32,
  n : Int32,
  o : Int32,
  x : Ndarray,
  out_shape : Array[Int32],
  init : Double,
) -> Ndarray {
  let total = _numel_shape(out_shape)
  let data = FixedArray::make(total, init)
  let mut src_idx = 0
  let mut dst_idx = 0
  for _ in 0..<m {
    let mut incy = 0
    for j in 0..<n {
      data[dst_idx + incy] = f(data[dst_idx + incy], x.data[src_idx + j])
      if incy + 1 == o {
        incy = 0
      } else {
        incy += 1
      }
    }
    src_idx += n
    dst_idx += o
  }
  { shape: out_shape, data, }
}

///|
/// Sum along an axis.
///
/// `axis` defaults to `None`, meaning "sum the whole array" (shape `[1]`).
/// An explicit axis — including a negative one — is normalized and bounds
/// checked, so `axis=Some(-1)` sums the last axis instead of everything.
pub fn sum(
  x : Ndarray,
  axis~ : Int32? = None,
  keep_dims~ : Bool = true,
) -> Ndarray raise {
  match axis {
    None => create([1], sum_(x))
    Some(axis) => {
      let ax = _normalize_axis("sum", axis, x.shape.length())
      let (m, n, o, out_shape) = reduce_params(ax, x.shape)
      let result = _fold_along(fn(a, b) { a + b }, m, n, o, x, out_shape, 0.0)
      if keep_dims {
        result
      } else {
        squeeze(result)
      }
    }
  }
}

///|
/// Min along an axis. `None` means "the whole array"; explicit axes accept
/// negative values and are bounds checked.
pub fn min(
  x : Ndarray,
  axis~ : Int32? = None,
  keep_dims~ : Bool = true,
) -> Ndarray raise {
  match axis {
    None => create([1], min_(x))
    Some(axis) => {
      let ax = _normalize_axis("min", axis, x.shape.length())
      if x.shape[ax] == 0 {
        raise @core.OwlError::InvalidArgument(
          "min: cannot reduce a zero-length axis",
        )
      }
      let (m, n, o, out_shape) = reduce_params(ax, x.shape)
      let init_val = @core.max_float64
      let result = _fold_along(
        fn(a, b) { if a < b { a } else { b } },
        m,
        n,
        o,
        x,
        out_shape,
        init_val,
      )
      if keep_dims {
        result
      } else {
        squeeze(result)
      }
    }
  }
}

///|
/// Max along an axis. `None` means "the whole array"; explicit axes accept
/// negative values and are bounds checked.
pub fn max(
  x : Ndarray,
  axis~ : Int32? = None,
  keep_dims~ : Bool = true,
) -> Ndarray raise {
  match axis {
    None => create([1], max_(x))
    Some(axis) => {
      let ax = _normalize_axis("max", axis, x.shape.length())
      if x.shape[ax] == 0 {
        raise @core.OwlError::InvalidArgument(
          "max: cannot reduce a zero-length axis",
        )
      }
      let (m, n, o, out_shape) = reduce_params(ax, x.shape)
      let init_val = @core.min_float64
      let result = _fold_along(
        fn(a, b) { if a > b { a } else { b } },
        m,
        n,
        o,
        x,
        out_shape,
        init_val,
      )
      if keep_dims {
        result
      } else {
        squeeze(result)
      }
    }
  }
}

///|
/// Mean of all elements (scalar).
pub fn mean_(x : Ndarray) -> Double raise {
  if x.data.length() == 0 {
    raise @core.OwlError::InvalidArgument("mean_: empty array")
  }
  sum_(x) / x.data.length().to_double()
}

///|
/// L1 norm (scalar).
pub fn l1norm_(x : Ndarray) -> Double {
  let mut s = 0.0
  for i in 0..<x.data.length() {
    s += x.data[i].abs()
  }
  s
}

///|
/// L2 norm squared (scalar).
pub fn l2norm_sqr_(x : Ndarray) -> Double {
  let mut s = 0.0
  for i in 0..<x.data.length() {
    s += x.data[i] * x.data[i]
  }
  s
}

///|
/// L2 norm (scalar).
pub fn l2norm_(x : Ndarray) -> Double {
  l2norm_sqr_(x).sqrt()
}
