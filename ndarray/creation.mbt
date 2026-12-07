///|
/// Return the shape of an ndarray.
pub fn shape(x : Ndarray) -> Array[Int32] {
  x.shape
}

///|
/// Return the total number of elements.
pub fn numel(x : Ndarray) -> Int32 {
  _numel_shape(x.shape)
}

///|
/// Validate every index component against the matching shape dimension.
/// Without this, indices such as `[0, 3, 0]` on shape `[2, 3, 4]` flatten to a
/// valid offset and silently alias a different element.
fn _check_index(shape : Array[Int32], index : Array[Int32]) -> Unit raise {
  for i in 0..<index.length() {
    if index[i] < 0 || index[i] >= shape[i] {
      raise @core.OwlError::InvalidArgument("index out of bounds")
    }
  }
}

///|
/// Get element at multi-dimensional index.
pub fn get(x : Ndarray, index : Array[Int32]) -> Double raise {
  let nd = x.shape.length()
  if index.length() != nd {
    raise @core.OwlError::InvalidArgument(
      "get: index rank \{index.length()} != array rank \{nd}",
    )
  }
  _check_index(x.shape, index)
  // Fast paths for 1D and 2D (avoid calc_strides allocation)
  let idx = match nd {
    1 => index[0]
    2 => index[0] * x.shape[1] + index[1]
    _ => {
      let st = calc_strides(x.shape)
      flat_index(index, st)
    }
  }
  x.data[idx]
}

///|
/// Set element at multi-dimensional index.
pub fn set(x : Ndarray, index : Array[Int32], value : Double) -> Unit raise {
  let nd = x.shape.length()
  if index.length() != nd {
    raise @core.OwlError::InvalidArgument(
      "set: index rank \{index.length()} != array rank \{nd}",
    )
  }
  _check_index(x.shape, index)
  // Fast paths for 1D and 2D (avoid calc_strides allocation)
  let idx = match nd {
    1 => index[0]
    2 => index[0] * x.shape[1] + index[1]
    _ => {
      let st = calc_strides(x.shape)
      flat_index(index, st)
    }
  }
  x.data[idx] = value
}

///|
/// Create an ndarray from existing FixedArray data and shape.
/// The data length must match the product of shape dimensions.
pub fn from_data(shape : Array[Int32], data : FixedArray[Double]) -> Ndarray {
  { shape: shape.copy(), data, }
}

///|
/// Create an ndarray filled with a constant value.
pub fn create(shape : Array[Int32], value : Double) -> Ndarray {
  let n = _numel_shape(shape)
  { shape: shape.copy(), data: FixedArray::make(n, value), }
}

///|
/// Create an ndarray filled with zeros.
pub fn zeros(shape : Array[Int32]) -> Ndarray {
  create(shape, 0.0)
}

///|
/// Create an ndarray filled with ones.
pub fn ones(shape : Array[Int32]) -> Ndarray {
  create(shape, 1.0)
}

///|
/// Create an ndarray using a 1D flat-index init function.
fn from_fn(shape : Array[Int32], f : (Int32) -> Double) -> Ndarray {
  let n = _numel_shape(shape)
  let data = FixedArray::makei(n, f)
  { shape: shape.copy(), data, }
}

///|
/// Reset all elements to zero.
pub fn reset(x : Ndarray) -> Unit {
  for i in 0..<x.data.length() {
    x.data[i] = 0.0
  }
}

///|
/// Create a sequential ndarray: a, a+step, a+2*step, ...
pub fn sequential(
  shape : Array[Int32],
  a~ : Double = 0.0,
  step~ : Double = 1.0,
) -> Ndarray {
  from_fn(shape, fn(i) { a + step * i.to_double() })
}

///|
/// Create an ndarray from a flat array with given shape.
/// The source must have exactly `numel(shape)` elements: a shorter array used
/// to read past its end (native `PanicError`), a longer one silently dropped
/// its tail. Both now raise `InvalidArgument`.
pub fn of_array(arr : Array[Double], shape : Array[Int32]) -> Ndarray raise {
  let n = _numel_shape(shape)
  if arr.length() != n {
    raise @core.OwlError::InvalidArgument(
      "of_array: source has \{arr.length()} elements but shape needs \{n}",
    )
  }
  let data = FixedArray::make(n, 0.0)
  for i in 0..<n {
    data[i] = arr[i]
  }
  { shape: shape.copy(), data, }
}

///|
/// Create a 2D ndarray from an array of arrays (rows).
/// Every row must have the same length as the first one. A shorter row used to
/// read past its end (native `PanicError`) and a longer one silently lost its
/// tail; both now raise `InvalidArgument`. An empty list yields `[0, 0]`.
pub fn of_arrays(arrays : Array[Array[Double]]) -> Ndarray raise {
  let rows = arrays.length()
  let cols = if rows > 0 { arrays[0].length() } else { 0 }
  for i in 1..<rows {
    if arrays[i].length() != cols {
      raise @core.OwlError::InvalidArgument(
        "of_arrays: row \{i} has \{arrays[i].length()} elements, row 0 has \{cols}",
      )
    }
  }
  let n = rows * cols
  let data = FixedArray::make(n, 0.0)
  for i in 0..<rows {
    for j in 0..<cols {
      data[i * cols + j] = arrays[i][j]
    }
  }
  { shape: [rows, cols], data, }
}

///|
/// Create an identity matrix.
pub fn eye(n : Int32) -> Ndarray {
  let m = zeros([n, n])
  for i in 0..<n {
    m.data[i * n + i] = 1.0
  }
  m
}

///|
/// Copy an ndarray.
pub fn copy(x : Ndarray) -> Ndarray {
  let n = x.data.length()
  let data = FixedArray::make(n, 0.0)
  for i in 0..<n {
    data[i] = x.data[i]
  }
  { shape: x.shape.copy(), data, }
}
