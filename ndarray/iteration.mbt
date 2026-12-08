///|
/// Iterate over elements with 1D index.
pub fn iteri(f : (Int32, Double) -> Unit, x : Ndarray) -> Unit {
  for i in 0..<x.data.length() {
    f(i, x.data[i])
  }
}

///|
/// Iterate over elements.
pub fn iter(f : (Double) -> Unit, x : Ndarray) -> Unit {
  for i in 0..<x.data.length() {
    f(x.data[i])
  }
}

///|
/// Map with 1D index.
pub fn mapi(f : (Int32, Double) -> Double, x : Ndarray) -> Ndarray {
  let data = FixedArray::makei(x.data.length(), fn(i) { f(i, x.data[i]) })
  { shape: x.shape.copy(), data, }
}

///|
/// Map elements: apply `f` to each element, returning a new ndarray.
/// Same as `map_elem` but with argument order `(f, x)`.
pub fn map(f : (Double) -> Double, x : Ndarray) -> Ndarray {
  let data = FixedArray::makei(x.data.length(), fn(i) { f(x.data[i]) })
  { shape: x.shape.copy(), data, }
}

///|
/// Filter elements, returning indices where predicate is true.
pub fn filteri(f : (Int32, Double) -> Bool, x : Ndarray) -> Array[Int32] {
  let result = []
  for i in 0..<x.data.length() {
    if f(i, x.data[i]) {
      result.push(i)
    }
  }
  result
}

///|
/// Filter elements.
pub fn filter(f : (Double) -> Bool, x : Ndarray) -> Array[Int32] {
  filteri(fn(_i, v) { f(v) }, x)
}

///|
/// Fold over all elements (no axis or along axis).
pub fn foldi(
  f : (Int32, Double, Double) -> Double,
  init : Double,
  x : Ndarray,
  axis~ : Int32 = -1,
) -> Ndarray raise {
  let ax = axis
  if ax < 0 {
    let mut acc = init
    for i in 0..<x.data.length() {
      acc = f(i, acc, x.data[i])
    }
    create([1], acc)
  } else {
    let (m, n, o, out_shape) = reduce_params(ax, x.shape)
    let total = _numel_shape(out_shape)
    let data = FixedArray::make(total, init)
    let mut src_idx = 0
    let mut dst_idx = 0
    for _ in 0..<m {
      let mut incy = 0
      for j in 0..<n {
        data[dst_idx + incy] = f(
          src_idx,
          data[dst_idx + incy],
          x.data[src_idx + j],
        )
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
}

///|
/// Fold over all elements.
pub fn fold(
  f : (Double, Double) -> Double,
  init : Double,
  x : Ndarray,
  axis~ : Int32 = -1,
) -> Ndarray raise {
  foldi(fn(_i, a, b) { f(a, b) }, init, x, axis~)
}

///|
/// Scan (cumulative operation) along an axis.
///
/// `f(index, acc, cur)` receives the 1-based coordinate along `axis` of the
/// element being produced, the previous (already scanned) value and the current
/// raw value. Each lane along `axis` is scanned independently.
///
/// `axis` accepts negative values counting from the last dimension. An axis
/// outside `[-rank, rank)` used to index `shape` directly (`PanicError` on
/// native) and any negative axis used to mean "last" regardless of magnitude;
/// both now raise `InvalidArgument`.
pub fn scani(
  f : (Int32, Double, Double) -> Double,
  x : Ndarray,
  axis~ : Int32 = -1,
) -> Ndarray raise {
  let n = x.shape.length()
  let ax = if axis < 0 { n + axis } else { axis }
  if n > 0 && (ax < 0 || ax >= n) {
    raise @core.OwlError::InvalidArgument(
      "scani: axis \{axis} out of bounds for rank \{n}",
    )
  }
  let total = _numel_shape(x.shape)
  let ax_len = if n == 0 { 1 } else { x.shape[ax] }
  let stride = if n == 0 { 1 } else { calc_strides(x.shape)[ax] }
  let data = FixedArray::make(total, 0.0)
  for i in 0..<total {
    data[i] = x.data[i]
  }
  // One lane is a run of `ax_len` elements spaced `stride` apart; lanes tile
  // the buffer in contiguous blocks of `ax_len * stride` elements.
  if ax_len > 1 && stride > 0 {
    let block = ax_len * stride
    let mut base = 0
    while base < total {
      for off in 0..<stride {
        let mut idx = base + off
        for j in 1..<ax_len {
          let cur = idx + stride
          data[cur] = f(j, data[idx], data[cur])
          idx = cur
        }
      }
      base += block
    }
  }
  { shape: x.shape.copy(), data, }
}

///|
/// Scan along an axis.
/// Same axis contract as `scani`.
pub fn scan(
  f : (Double, Double) -> Double,
  x : Ndarray,
  axis~ : Int32 = -1,
) -> Ndarray raise {
  scani(fn(_i, a, b) { f(a, b) }, x, axis~)
}
