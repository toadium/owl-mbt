///|
/// Reshape an ndarray. Supports -1 for inferred dimension.
pub fn reshape(x : Ndarray, new_shape : Array[Int32]) -> Ndarray raise {
  let minus_one_count = new_shape.iter().filter(fn(v) { v == -1 }).count()
  if minus_one_count > 1 {
    raise @core.OwlError::InvalidArgument(
      "can only specify one unknown dimension",
    )
  }
  let n = numel(x)
  let shape = if minus_one_count == 0 {
    new_shape.copy()
  } else {
    let mut product = 1
    for v in new_shape {
      if v != -1 {
        product *= v
      }
    }
    if product == 0 || n % product != 0 {
      raise @core.OwlError::InvalidArgument(
        "reshape: cannot infer the -1 dimension for this size",
      )
    }
    new_shape.copy().map(fn(v) { if v == -1 { n / product } else { v } })
  }
  let mut total = 1
  for v in shape {
    if v < 0 {
      raise @core.OwlError::InvalidArgument(
        "reshape: dimensions must be non-negative",
      )
    }
    total *= v
  }
  if total != n {
    raise @core.OwlError::InvalidArgument(
      "reshape: cannot reshape \{n} elements into a shape of \{total}",
    )
  }
  { shape, data: x.data.copy(), }
}

///|
/// Flatten to 1D array.
pub fn flatten(x : Ndarray) -> Ndarray {
  { shape: [x.data.length()], data: x.data.copy(), }
}

///|
/// Reverse element order.
pub fn reverse(x : Ndarray) -> Ndarray {
  let n = x.data.length()
  let data = FixedArray::make(n, 0.0)
  for i in 0..<n {
    data[i] = x.data[n - 1 - i]
  }
  { shape: x.shape.copy(), data, }
}

///|
/// Squeeze dimensions of size 1. If axis is given, only squeeze those axes.
///
/// Explicit axes follow the same contract as the reductions: negative values
/// count back from the end, out-of-range values raise, and an axis whose
/// length is not 1 raises instead of silently dropping data.
pub fn squeeze(x : Ndarray, axis~ : Array[Int32] = []) -> Ndarray raise {
  let rank = x.shape.length()
  let new_shape = if axis.length() == 0 {
    x.shape.iter().filter(fn(v) { v != 1 }).to_array()
  } else {
    let drop = Array::make(rank, false)
    for a in axis {
      let ax = _normalize_axis("squeeze", a, rank)
      if x.shape[ax] != 1 {
        raise @core.OwlError::InvalidArgument(
          "squeeze: axis \{ax} has length \{x.shape[ax]}; only length-1 axes can be squeezed",
        )
      }
      drop[ax] = true
    }
    let result = []
    for i in 0..<rank {
      if !drop[i] {
        result.push(x.shape[i])
      }
    }
    result
  }
  { shape: new_shape, data: x.data.copy(), }
}

///|
/// Insert a length-1 dimension at position `d`.
///
/// `d` is an insertion index in `0..=rank` and accepts negative values
/// (`-1` = last position) using the same normalizer as the reductions.
/// `hi=true` keeps the historical "append at the end" shorthand and takes
/// precedence over `d`.
pub fn expand(x : Ndarray, d : Int32, hi~ : Bool = false) -> Ndarray raise {
  let rank = x.shape.length()
  let pos = if hi { rank } else { _normalize_axis("expand", d, rank + 1) }
  let new_shape = []
  for i in 0..<pos {
    new_shape.push(x.shape[i])
  }
  new_shape.push(1)
  for i in pos..<rank {
    new_shape.push(x.shape[i])
  }
  { shape: new_shape, data: x.data.copy(), }
}

///|
/// Transpose (reverse all axes). For 2D this is matrix transpose.
pub fn transpose(x : Ndarray, axis~ : Array[Int32] = []) -> Ndarray raise {
  let n = x.shape.length()
  // Fast path: 2D transpose (most common case)
  if n == 2 && axis.length() == 0 {
    let r = x.shape[0]
    let c = x.shape[1]
    let data = FixedArray::make(r * c, 0.0)
    let xd = x.data
    for i in 0..<r {
      for j in 0..<c {
        data[j * r + i] = xd[i * c + j]
      }
    }
    return { shape: [c, r], data, }
  }
  if axis.length() > 0 {
    if axis.length() != n {
      raise @core.OwlError::InvalidArgument(
        "transpose: axis length must match array rank",
      )
    }
    let seen = Array::make(n, false)
    for p in axis {
      if p < 0 || p >= n {
        raise @core.OwlError::InvalidArgument(
          "transpose: axis index out of bounds",
        )
      }
      if seen[p] {
        raise @core.OwlError::InvalidArgument(
          "transpose: axis permutation must not repeat indices",
        )
      }
      seen[p] = true
    }
  }
  let perm = if axis.length() == 0 {
    Array::makei(n, fn(i) { n - 1 - i })
  } else {
    axis
  }
  let new_shape = Array::makei(n, fn(i) { x.shape[perm[i]] })
  let old_strides = calc_strides(x.shape)
  let new_strides = calc_strides(new_shape)
  let total = _numel_shape(x.shape)
  let data = FixedArray::make(total, 0.0)
  // An empty source has nothing to copy. The loop below still runs its body once
  // (next_index only stops after the last index), which would write past an
  // empty buffer — a native panic that no try/catch can catch.
  if total == 0 {
    return { shape: new_shape, data, }
  }
  let old_idx = Array::make(n, 0)
  // Pre-allocate new_idx to avoid per-iteration allocation
  let new_idx = Array::make(n, 0)
  let mut should_stop = false
  while !should_stop {
    for i in 0..<n {
      new_idx[i] = old_idx[perm[i]]
    }
    let old_flat = flat_index(old_idx, old_strides)
    let new_flat = flat_index(new_idx, new_strides)
    data[new_flat] = x.data[old_flat]
    if !next_index(old_idx, x.shape) {
      should_stop = true
    }
  }
  { shape: new_shape, data, }
}

///|
/// Concatenate arrays along an axis.
///
/// `axis` accepts negative values (`-1` = last axis). Zero-length inputs are
/// shape-checked and skipped instead of being copied, so
/// `concatenate([zeros([0, 3]), ones([2, 3])])` returns a `[2, 3]` array
/// rather than reading past an empty buffer.
pub fn concatenate(arrs : Array[Ndarray], axis~ : Int32 = 0) -> Ndarray raise {
  if arrs.length() == 0 {
    raise @core.OwlError::InvalidArgument("cannot concatenate empty array")
  }
  let n_dims = arrs[0].shape.length()
  let ax = _normalize_axis("concatenate", axis, n_dims)
  for arr in arrs {
    if arr.shape.length() != n_dims {
      raise @core.OwlError::InvalidArgument(
        "concatenate: all arrays must have the same number of dimensions",
      )
    }
    for i in 0..<n_dims {
      if i != ax && arr.shape[i] != arrs[0].shape[i] {
        raise @core.OwlError::InvalidArgument(
          "concatenate: shapes must match except along the concatenation axis",
        )
      }
    }
  }
  let new_shape = arrs[0].shape.copy()
  let mut total_along_axis = 0
  for arr in arrs {
    total_along_axis += arr.shape[ax]
  }
  new_shape[ax] = total_along_axis
  let total = _numel_shape(new_shape)
  let data = FixedArray::make(total, 0.0)
  let new_strides = calc_strides(new_shape)
  let mut offset = 0
  for arr in arrs {
    // A zero-length input contributes no elements; the generic copy loop would
    // read index 0 of an empty buffer, so only the offset accounting runs.
    if arr.data.length() > 0 {
      let arr_strides = calc_strides(arr.shape)
      let arr_idx = Array::make(n_dims, 0)
      // Pre-allocate out_idx and reuse
      let out_idx = Array::make(n_dims, 0)
      let mut should_stop = false
      while !should_stop {
        for i in 0..<n_dims {
          out_idx[i] = arr_idx[i]
        }
        out_idx[ax] += offset
        let arr_flat = flat_index(arr_idx, arr_strides)
        let out_flat = flat_index(out_idx, new_strides)
        data[out_flat] = arr.data[arr_flat]
        if !next_index(arr_idx, arr.shape) {
          should_stop = true
        }
      }
    }
    offset += arr.shape[ax]
  }
  { shape: new_shape, data, }
}

///|
/// Stack arrays along a new axis (insertion index in `0..=rank`, negative
/// values allowed). Zero-length inputs produce a zero-length result instead of
/// reading past an empty buffer.
pub fn stack(arrs : Array[Ndarray], axis~ : Int32 = 0) -> Ndarray raise {
  if arrs.length() == 0 {
    raise @core.OwlError::InvalidArgument("cannot stack empty array")
  }
  let n_dims = arrs[0].shape.length()
  let insert_pos = _normalize_axis("stack", axis, n_dims + 1)
  for arr in arrs {
    if arr.shape.length() != n_dims {
      raise @core.OwlError::InvalidArgument(
        "stack: all arrays must have the same shape",
      )
    }
    for i in 0..<n_dims {
      if arr.shape[i] != arrs[0].shape[i] {
        raise @core.OwlError::InvalidArgument(
          "stack: all arrays must have the same shape",
        )
      }
    }
  }
  let new_shape = Array::make(n_dims + 1, 1)
  new_shape[insert_pos] = arrs.length()
  for i in 0..<n_dims {
    let target = if i < insert_pos { i } else { i + 1 }
    new_shape[target] = arrs[0].shape[i]
  }
  let total = _numel_shape(new_shape)
  let data = FixedArray::make(total, 0.0)
  let new_strides = calc_strides(new_shape)
  for k in 0..<arrs.length() {
    let arr = arrs[k]
    // Zero-length inputs contribute nothing; copying would index an empty buffer.
    if arr.data.length() == 0 {
      continue
    }
    let arr_strides = calc_strides(arr.shape)
    let arr_idx = Array::make(n_dims, 0)
    // Pre-allocate out_idx and reuse
    let out_idx = Array::make(n_dims + 1, 0)
    out_idx[insert_pos] = k
    let mut should_stop = false
    while !should_stop {
      for i in 0..<n_dims {
        let target = if i < insert_pos { i } else { i + 1 }
        out_idx[target] = arr_idx[i]
      }
      let arr_flat = flat_index(arr_idx, arr_strides)
      let out_flat = flat_index(out_idx, new_strides)
      data[out_flat] = arr.data[arr_flat]
      if !next_index(arr_idx, arr.shape) {
        should_stop = true
      }
    }
  }
  { shape: new_shape, data, }
}

///|
/// Tile an ndarray by repeating along each dimension.
pub fn tile(x : Ndarray, reps : Array[Int32]) -> Ndarray raise {
  let n = x.shape.length()
  if reps.length() != n {
    raise @core.OwlError::InvalidArgument(
      "tile: reps length must match array rank",
    )
  }
  let new_shape = Array::make(n, 0)
  for i in 0..<n {
    if reps[i] < 0 {
      raise @core.OwlError::InvalidArgument(
        "tile: reps must be non-negative, got \{reps[i]} at axis \{i}",
      )
    }
    new_shape[i] = x.shape[i] * reps[i]
  }
  let total = _numel_shape(new_shape)
  if total == 0 {
    // Zero-length output (a zero rep, or an empty source dimension): the copy
    // loop would divide by `x.shape[i]` and write `data[0]` on an empty buffer,
    // both of which crash natively.
    return { shape: new_shape, data: FixedArray::make(0, 0.0), }
  }
  let data = FixedArray::make(total, 0.0)
  let new_strides = calc_strides(new_shape)
  let old_strides = calc_strides(x.shape)
  let out_idx = Array::make(n, 0)
  // Pre-allocate old_idx to avoid per-iteration allocation
  let old_idx = Array::make(n, 0)
  let mut should_stop = false
  while !should_stop {
    for i in 0..<n {
      old_idx[i] = out_idx[i] % x.shape[i]
    }
    let old_flat = flat_index(old_idx, old_strides)
    let out_flat = flat_index(out_idx, new_strides)
    data[out_flat] = x.data[old_flat]
    if !next_index(out_idx, new_shape) {
      should_stop = true
    }
  }
  { shape: new_shape, data, }
}

///|
/// Repeat elements along each dimension.
pub fn repeat(x : Ndarray, reps : Array[Int32]) -> Ndarray raise {
  let n = x.shape.length()
  if reps.length() != n {
    raise @core.OwlError::InvalidArgument(
      "repeat: reps length must match array rank",
    )
  }
  let new_shape = Array::make(n, 0)
  for i in 0..<n {
    if reps[i] < 0 {
      raise @core.OwlError::InvalidArgument(
        "repeat: reps must be non-negative, got \{reps[i]} at axis \{i}",
      )
    }
    new_shape[i] = x.shape[i] * reps[i]
  }
  let total = _numel_shape(new_shape)
  if total == 0 {
    // Same guard as `tile`: with a zero rep the index mapping below divides by
    // zero (native STATUS_INTEGER_DIVIDE_BY_ZERO), and an empty source dim
    // leaves the copy loop reading past the end.
    return { shape: new_shape, data: FixedArray::make(0, 0.0), }
  }
  let data = FixedArray::make(total, 0.0)
  let new_strides = calc_strides(new_shape)
  let old_strides = calc_strides(x.shape)
  let out_idx = Array::make(n, 0)
  // Pre-allocate old_idx to avoid per-iteration allocation
  let old_idx = Array::make(n, 0)
  let mut should_stop = false
  while !should_stop {
    for i in 0..<n {
      old_idx[i] = out_idx[i] / reps[i]
    }
    let old_flat = flat_index(old_idx, old_strides)
    let out_flat = flat_index(out_idx, new_strides)
    data[out_flat] = x.data[old_flat]
    if !next_index(out_idx, new_shape) {
      should_stop = true
    }
  }
  { shape: new_shape, data, }
}
