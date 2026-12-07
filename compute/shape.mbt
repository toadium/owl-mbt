///|
/// Infer the output shape of an operation given input shapes.
/// Each shape is Array[Option[Array[Int]]] where None means unknown.
pub fn infer_shape(
  op : Op,
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match op {
    Noop => [None]
    Var => _infer_shape_01(input_shapes)
    Const => _infer_shape_01(input_shapes)
    Empty(s) => [Some(s.copy())]
    Zeros(s) => [Some(s.copy())]
    Ones(s) => [Some(s.copy())]
    Create(s) => [Some(s.copy())]
    Sequential(s) => [Some(s.copy())]
    Uniform(s) => [Some(s.copy())]
    Gaussian(s) => [Some(s.copy())]
    Bernoulli(s) => [Some(s.copy())]
    Get(_) => [Some([1])]
    Set(_) => _infer_shape_01(input_shapes)
    Copy => _infer_shape_01(input_shapes)
    Reset => _infer_shape_01(input_shapes)
    Reshape(s) => _infer_shape_reshape(s, input_shapes)
    Reverse => _infer_shape_01(input_shapes)
    Tile(reps) => _infer_shape_repeat(reps, input_shapes)
    Repeat(reps) => _infer_shape_repeat(reps, input_shapes)
    Concatenate(axis) => _infer_shape_concatenate(axis, input_shapes)
    Stack(axis) => _infer_shape_stack(axis, input_shapes)
    Split(axis, parts) => _infer_shape_split(axis, parts, input_shapes)
    Draw(axis, count) => _infer_shape_draw(axis, count, input_shapes)
    OneHot(depth) => _infer_shape_one_hot(depth, input_shapes)
    Abs
    | Neg
    | Floor
    | Ceil
    | Round
    | Sqr
    | Sqrt
    | Log
    | Log2
    | Log10
    | Exp
    | Sin
    | Cos
    | Tan
    | Sinh
    | Cosh
    | Tanh
    | Asin
    | Acos
    | Atan
    | Asinh
    | Acosh
    | Atanh
    | Signum
    | Sigmoid
    | Relu
    | ClipByValue => _infer_shape_01(input_shapes)
    Min(kd, ax) | Max(kd, ax) | Sum(kd, ax) | LogSumExp(kd, ax) =>
      _infer_shape_fold(kd, ax, input_shapes)
    SumReduce(axis) => _infer_shape_sum_reduce(axis, input_shapes)
    MinPrime
    | MaxPrime
    | SumPrime
    | LogSumExpPrime
    | L1normPrime
    | L2normPrime
    | L2NormSqrPrime => _infer_shape_01(input_shapes)
    ClipByL2norm => _infer_shape_01(input_shapes)
    Pow | ScalarPow | PowScalar | Atan2 | ScalarAtan2 | Atan2Scalar | Hypot =>
      _infer_shape_broadcast(input_shapes)
    Min2
    | Max2
    | Add
    | Sub
    | Mul
    | Div
    | EltEqual
    | EltNotEqual
    | EltLess
    | EltGreater
    | EltLessEqual
    | EltGreaterEqual => _infer_shape_broadcast(input_shapes)
    FMA => _infer_shape_broadcast_n(input_shapes)
    AddScalar
    | SubScalar
    | MulScalar
    | DivScalar
    | ScalarAdd
    | ScalarSub
    | ScalarMul
    | ScalarDiv => _infer_shape_01(input_shapes)
    EltEqualScalar
    | EltNotEqualScalar
    | EltLessScalar
    | EltGreaterScalar
    | EltLessEqualScalar
    | EltGreaterEqualScalar => _infer_shape_01(input_shapes)
    Conv1d(padding, stride) =>
      _infer_shape_conv(1, padding, stride, input_shapes)
    Conv2d(padding, stride) =>
      _infer_shape_conv(2, padding, stride, input_shapes)
    Conv3d(padding, stride) =>
      _infer_shape_conv(3, padding, stride, input_shapes)
    TransposeConv1d(padding, stride) =>
      _infer_shape_transpose_conv(1, padding, stride, input_shapes)
    TransposeConv2d(padding, stride) =>
      _infer_shape_transpose_conv(2, padding, stride, input_shapes)
    TransposeConv3d(padding, stride) =>
      _infer_shape_transpose_conv(3, padding, stride, input_shapes)
    MaxPool1d(padding, kernel, stride) =>
      _infer_shape_pool(1, padding, kernel, stride, input_shapes)
    MaxPool2d(padding, kernel, stride) =>
      _infer_shape_pool(2, padding, kernel, stride, input_shapes)
    MaxPool3d(padding, kernel, stride) =>
      _infer_shape_pool(3, padding, kernel, stride, input_shapes)
    AvgPool1d(padding, kernel, stride) =>
      _infer_shape_pool(1, padding, kernel, stride, input_shapes)
    AvgPool2d(padding, kernel, stride) =>
      _infer_shape_pool(2, padding, kernel, stride, input_shapes)
    AvgPool3d(padding, kernel, stride) =>
      _infer_shape_pool(3, padding, kernel, stride, input_shapes)
    UpSampling2d(scale) => _infer_shape_upsampling(scale, input_shapes)
    RowNum | ColNum => _infer_shape_row_col(input_shapes)
    Row => _infer_shape_row(input_shapes)
    Rows(idxs) => _infer_shape_rows(idxs, input_shapes)
    CopyRowTo | CopyColTo => _infer_shape_01(input_shapes)
    Dot(transa, transb) => _infer_shape_dot(transa, transb, input_shapes)
    Inv => _infer_shape_inv(input_shapes)
    Trace => _infer_shape_trace(input_shapes)
    Transpose(axis) => _infer_shape_transpose(axis, input_shapes)
    ToRows | OfRows => _infer_shape_01(input_shapes)
    FusedAdagrad(_, _) => _infer_shape_01(input_shapes)
  }
}

///|
fn _infer_shape_01(
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  if input_shapes.length() > 0 && input_shapes[0].length() > 0 {
    match input_shapes[0][0] {
      Some(s) => [Some(s.copy())]
      None => [None]
    }
  } else {
    [None]
  }
}

///|
fn _infer_shape_broadcast(
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  if input_shapes.length() < 2 {
    return [None]
  }
  let s0 = if input_shapes[0].length() > 0 { input_shapes[0][0] } else { None }
  let s1 = if input_shapes[1].length() > 0 { input_shapes[1][0] } else { None }
  match (s0, s1) {
    (Some(a), Some(b)) =>
      match _broadcast_shapes(a, b) {
        Some(s) => [Some(s)]
        None => [None]
      }
    _ => [None]
  }
}

///|
/// Shape of `FMA(a, b, c)`: all three operands are broadcast together.
fn _infer_shape_broadcast_n(
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(first) => {
      let mut acc = first
      for i in 1..<input_shapes.length() {
        match _input_shape(input_shapes, i) {
          None => return [None]
          Some(b) =>
            match _broadcast_shapes(acc, b) {
              Some(s) => acc = s
              None => return [None]
            }
        }
      }
      [Some(acc)]
    }
  }
}

///|
/// Shape of `Reshape(new_shape)`. `ndarray.reshape` accepts a single `-1`
/// placeholder; resolve it from the element count when it is known.
fn _infer_shape_reshape(
  new_shape : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  let mut unknown = 0
  let mut product : Int32 = 1
  for d in new_shape {
    if d == -1 {
      unknown += 1
    } else if d < 0 {
      return [None]
    } else {
      product = product * d
    }
  }
  if unknown > 1 {
    return [None]
  }
  if unknown == 0 {
    return [Some(new_shape.copy())]
  }
  match _input_shape(input_shapes, 0) {
    Some(s) => {
      let total = _shape_numel(s)
      if product == 0 || total % product != 0 {
        return [None]
      }
      let dim = total / product
      [Some(new_shape.copy().map(fn(d) { if d == -1 { dim } else { d } }))]
    }
    None => [None]
  }
}

///|
fn _shape_numel(s : Array[Int32]) -> Int32 {
  let mut n : Int32 = 1
  for d in s {
    n = n * d
  }
  n
}

///|
/// Shape of `SumReduce(axes)`, mirroring `@ndarray.sum_reduce`: with an empty
/// axis list the rank is preserved and every dimension becomes 1; otherwise
/// each reduced axis becomes 1 (dims are kept).
fn _infer_shape_sum_reduce(
  axes : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(s) => {
      let rank = s.length()
      let out = s.copy()
      if axes.length() == 0 {
        for i in 0..<rank {
          out[i] = 1
        }
        return [Some(out)]
      }
      for ax in axes {
        if ax < 0 || ax >= rank {
          return [None]
        }
        out[ax.to_int()] = 1
      }
      [Some(out)]
    }
  }
}

///|
fn _infer_shape_row_col(
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    Some(s) => if s.length() == 2 { [Some([1])] } else { [None] }
    None => [None]
  }
}

///|
fn _infer_shape_trace(
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    Some(s) => if s.length() == 2 { [Some([1])] } else { [None] }
    None => [None]
  }
}

///|
fn _infer_shape_inv(
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    Some(s) =>
      if s.length() == 2 && s[0] == s[1] {
        [Some(s.copy())]
      } else {
        [None]
      }
    None => [None]
  }
}

///|
/// Reduction along one axis. `axis < 0` reduces everything to a shape-[1]
/// array (matching @ndarray.min/max/sum); otherwise the axis dimension becomes
/// 1 when `keep_dims` is set and is removed when it is not.
fn _infer_shape_fold(
  keep_dims : Bool,
  axis : Int32,
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  let ax = axis.to_int()
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(s) => {
      let rank = s.length()
      if ax < 0 {
        return [Some([1])]
      }
      if ax >= rank {
        return [None]
      }
      if keep_dims {
        let out = s.copy()
        out[ax] = 1
        [Some(out)]
      } else {
        let out = Array::make(rank - 1, 0)
        for i in 0..<ax {
          out[i] = s[i]
        }
        for i in ax..<(rank - 1) {
          out[i] = s[i + 1]
        }
        [Some(out)]
      }
    }
  }
}

///|
/// Fetch the inferred shape of input `i`, or `None` when absent/unknown.
fn _input_shape(
  input_shapes : Array[Array[Array[Int32]?]],
  i : Int32,
) -> Array[Int32]? {
  if i < input_shapes.length() && input_shapes[i].length() > 0 {
    input_shapes[i][0]
  } else {
    None
  }
}

///|
/// Transpose permutes the axes: `out[i] = in[perm[i]]`. An empty permutation
/// means "reverse all axes", matching @ndarray.transpose. Invalid
/// permutations yield `None` (the actual evaluation raises instead).
fn _infer_shape_transpose(
  axis : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(s) => {
      let rank = s.length()
      let ax : Array[Int32] = []
      for p in axis {
        ax.push(p.to_int())
      }
      if ax.length() != 0 && ax.length() != rank {
        return [None]
      }
      if ax.length() != 0 {
        let seen = Array::make(rank, false)
        for p in ax {
          if p < 0 || p >= rank {
            return [None]
          }
          if seen[p] {
            return [None]
          }
          seen[p] = true
        }
      }
      let out = Array::make(rank, 0)
      for i in 0..<rank {
        let src = if ax.length() == 0 { rank - 1 - i } else { ax[i] }
        out[i] = s[src]
      }
      [Some(out)]
    }
  }
}

///|
/// Concatenate sums the dimension along `axis`; every other dimension must
/// match across inputs. Unknown or inconsistent inputs yield `None`.
fn _infer_shape_concatenate(
  axis : Int32,
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  if input_shapes.length() == 0 {
    return [None]
  }
  let ax = axis.to_int()
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(first) => {
      let rank = first.length()
      if ax < 0 || ax >= rank {
        return [None]
      }
      let out = first.copy()
      out[ax] = 0
      for shapes in input_shapes {
        if shapes.length() == 0 {
          return [None]
        }
        match shapes[0] {
          None => return [None]
          Some(s) => {
            if s.length() != rank {
              return [None]
            }
            for i in 0..<rank {
              if i == ax {
                out[i] = out[i] + s[i]
              } else if s[i] != first[i] {
                return [None]
              }
            }
          }
        }
      }
      [Some(out)]
    }
  }
}

///|
/// Stack inserts a new axis of length `#inputs` at `axis`. All inputs must
/// share the same shape.
fn _infer_shape_stack(
  axis : Int32,
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  let n = input_shapes.length()
  if n == 0 {
    return [None]
  }
  let ax = axis.to_int()
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(first) => {
      let rank = first.length()
      let insert = if ax < 0 { rank + 1 + ax } else { ax }
      if insert < 0 || insert > rank {
        return [None]
      }
      for i in 1..<n {
        match _input_shape(input_shapes, i) {
          None => return [None]
          Some(s) =>
            if s.length() != rank {
              return [None]
            } else {
              for j in 0..<rank {
                if s[j] != first[j] {
                  return [None]
                }
              }
            }
        }
      }
      let mut stacked : Int32 = 0
      for _ in input_shapes {
        stacked = stacked + 1
      }
      let out = Array::make(rank + 1, 0)
      for i in 0..<insert {
        out[i] = first[i]
      }
      out[insert] = stacked
      for i in insert..<rank {
        out[i + 1] = first[i]
      }
      [Some(out)]
    }
  }
}

///|
/// Tile and Repeat multiply each dimension by the corresponding repetition
/// count; `reps` must have the same length as the input rank.
fn _infer_shape_repeat(
  reps : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(s) => {
      if reps.length() != s.length() {
        return [None]
      }
      let out = Array::make(s.length(), 0)
      for i in 0..<s.length() {
        if reps[i] < 0 {
          return [None]
        }
        out[i] = s[i] * reps[i]
      }
      [Some(out)]
    }
  }
}

///|
/// Split produces one output per entry of `parts`; this graph exposes output
/// 0 only, whose size along `axis` is `parts[0]`. The parts must add up to the
/// input size along that axis.
fn _infer_shape_split(
  axis : Int32,
  parts : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  let ax = axis.to_int()
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(s) => {
      if ax < 0 || ax >= s.length() || parts.length() == 0 {
        return [None]
      }
      let mut total : Int32 = 0
      for p in parts {
        total = total + p
      }
      if total != s[ax] {
        return [None]
      }
      let out = s.copy()
      out[ax] = parts[0]
      [Some(out)]
    }
  }
}

///|
/// Draw concatenates `count` single-slice draws along `axis`, so the output
/// keeps the input shape except that the axis dimension becomes `count`.
fn _infer_shape_draw(
  axis : Int32,
  count : Int32,
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  let ax = axis.to_int()
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(s) => {
      if ax < 0 || ax >= s.length() || count <= 0 {
        return [None]
      }
      let out = s.copy()
      out[ax] = count
      [Some(out)]
    }
  }
}

///|
/// One-hot encoding of a 1D index array: [n] -> [n, depth].
fn _infer_shape_one_hot(
  depth : Int32,
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(s) =>
      if s.length() != 1 || depth <= 0 {
        [None]
      } else {
        [Some([s[0], depth])]
      }
  }
}

///|
/// Row: a 1D input becomes [1, n]; a 2D input yields its first row [1, cols].
fn _infer_shape_row(
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(s) =>
      match s.length() {
        1 => [Some([1, s[0]])]
        // A 2-D input with zero rows has no row 0 to take: report `None`
        // instead of the impossible `[1, cols]`.
        2 => if s[0] > 0 { [Some([1, s[1]])] } else { [None] }
        _ => [None]
      }
  }
}

///|
/// Rows selects `#idxs` rows from a 2D input: [rows, cols] -> [#idxs, cols].
fn _infer_shape_rows(
  idxs : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(s) => {
      if s.length() != 2 {
        return [None]
      }
      for idx in idxs {
        if idx < 0 || idx >= s[0] {
          return [None]
        }
      }
      let mut picked : Int32 = 0
      for _ in idxs {
        picked = picked + 1
      }
      [Some([picked, s[1]])]
    }
  }
}

///|
/// ceil(a / b) for positive b.
fn _ceil_div(a : Int32, b : Int32) -> Int32 {
  (a + b - 1) / b
}

///|
/// Output length of a convolution/pooling window along one axis.
fn _window_out(
  padding : @core.Padding,
  input : Int32,
  kernel : Int32,
  stride : Int32,
) -> Int32 {
  match padding {
    @core.Padding::Same => _ceil_div(input, stride)
    @core.Padding::Valid => _ceil_div(input - kernel + 1, stride)
  }
}

///|
/// Conv output shape, derived from the layouts used by @ndarray:
/// conv1d [b, cols, ch] * [k, ch, out] -> [b, ocols, out]
/// conv2d [b, cols, rows, ch] * [k, k, ch, out] -> [b, ocols, orows, out]
/// conv3d [b, cols, rows, dpts, ch] * [k, k, k, ch, out]
///        -> [b, ocols, orows, odpts, out]
fn _infer_shape_conv(
  rank : Int32,
  padding : @core.Padding,
  stride : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  let in_shape = _input_shape(input_shapes, 0)
  let k_shape = _input_shape(input_shapes, 1)
  match (in_shape, k_shape) {
    (Some(x), Some(k)) =>
      if x.length() != rank + 2 ||
        k.length() != rank + 2 ||
        stride.length() != rank {
        [None]
      } else {
        let out = Array::make(rank + 2, 0)
        out[0] = x[0]
        for i in 0..<rank {
          out[i + 1] = _window_out(padding, x[i + 1], k[i], stride[i])
        }
        out[rank + 1] = k[rank + 1]
        let mut valid = true
        for i in 0..<rank {
          if out[i + 1] <= 0 {
            valid = false
          }
        }
        if valid {
          [Some(out)]
        } else {
          [None]
        }
      }
    _ => [None]
  }
}

///|
/// Pooling keeps batch and channel, shrinking the spatial axes like a conv.
fn _infer_shape_pool(
  rank : Int32,
  padding : @core.Padding,
  kernel : Array[Int32],
  stride : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(x) =>
      if x.length() != rank + 2 ||
        kernel.length() != rank ||
        stride.length() != rank {
        [None]
      } else {
        let out = Array::make(rank + 2, 0)
        out[0] = x[0]
        for i in 0..<rank {
          out[i + 1] = _window_out(padding, x[i + 1], kernel[i], stride[i])
        }
        out[rank + 1] = x[rank + 1]
        let mut valid = true
        for i in 0..<rank {
          if out[i + 1] <= 0 {
            valid = false
          }
        }
        if valid {
          [Some(out)]
        } else {
          [None]
        }
      }
  }
}

///|
/// Upsampling2d is implemented as repeat([1, sc, sr, 1]): the spatial axes are
/// multiplied, batch/channel untouched.
fn _infer_shape_upsampling(
  scale : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  match _input_shape(input_shapes, 0) {
    None => [None]
    Some(x) =>
      if x.length() != 4 ||
        scale.length() != 2 ||
        scale[0] <= 0 ||
        scale[1] <= 0 {
        [None]
      } else {
        [Some([x[0], x[1] * scale[0], x[2] * scale[1], x[3]])]
      }
  }
}

///|
/// Transpose convolution. 1D/2D upsample (out = in * stride for Same,
/// (in - 1) * stride + kernel for Valid). 3D in this port reuses the forward
/// conv formula (see @ndarray.transpose_conv3d), so it mirrors conv3d.
fn _infer_shape_transpose_conv(
  rank : Int32,
  padding : @core.Padding,
  stride : Array[Int32],
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  let in_shape = _input_shape(input_shapes, 0)
  let k_shape = _input_shape(input_shapes, 1)
  match (in_shape, k_shape) {
    (Some(x), Some(k)) =>
      if x.length() != rank + 2 ||
        k.length() != rank + 2 ||
        stride.length() != rank {
        [None]
      } else {
        let out = Array::make(rank + 2, 0)
        out[0] = x[0]
        let mut valid = k[rank] == x[rank + 1]
        for i in 0..<rank {
          if stride[i] <= 0 {
            valid = false
          }
          out[i + 1] = match padding {
            @core.Padding::Same => x[i + 1] * stride[i]
            @core.Padding::Valid => (x[i + 1] - 1) * stride[i] + k[i]
          }
        }
        out[rank + 1] = k[rank + 1]
        for i in 0..<rank {
          if out[i + 1] <= 0 {
            valid = false
          }
        }
        if valid {
          [Some(out)]
        } else {
          [None]
        }
      }
    _ => [None]
  }
}

///|
fn _infer_shape_dot(
  transa : Bool,
  transb : Bool,
  input_shapes : Array[Array[Array[Int32]?]],
) -> Array[Array[Int32]?] {
  if input_shapes.length() < 2 {
    return [None]
  }
  match (_input_shape(input_shapes, 0), _input_shape(input_shapes, 1)) {
    (Some(a0), Some(b0)) => {
      let a = if transa { _transpose_shape(a0) } else { a0 }
      let b = if transb { _transpose_shape(b0) } else { b0 }
      let ra = a.length()
      let rb = b.length()
      // Mirrors @ndarray.dot: 1D*1D -> [1], 1D*2D -> [n], 2D*1D -> [m],
      // 2D*2D -> [m, n]; everything else is unsupported.
      if ra == 1 && rb == 1 {
        if a[0] == b[0] {
          [Some([1])]
        } else {
          [None]
        }
      } else if ra == 1 && rb == 2 {
        if a[0] == b[0] {
          [Some([b[1]])]
        } else {
          [None]
        }
      } else if ra == 2 && rb == 1 {
        if a[1] == b[0] {
          [Some([a[0]])]
        } else {
          [None]
        }
      } else if ra == 2 && rb == 2 {
        if a[1] == b[0] {
          [Some([a[0], b[1]])]
        } else {
          [None]
        }
      } else {
        [None]
      }
    }
    _ => [None]
  }
}

///|
/// Reverse the dimensions, matching `@ndarray.transpose`'s default permutation.
fn _transpose_shape(s : Array[Int32]) -> Array[Int32] {
  let n = s.length()
  Array::makei(n, fn(i) { s[n - 1 - i] })
}

///|
fn _broadcast_shapes(s0 : Array[Int32], s1 : Array[Int32]) -> Array[Int32]? {
  let n = if s0.length() > s1.length() { s0.length() } else { s1.length() }
  let result = Array::make(n, 1)
  let offset0 = n - s0.length()
  let offset1 = n - s1.length()
  for i in 0..<n {
    let d0 = if i >= offset0 { s0[i - offset0] } else { 1 }
    let d1 = if i >= offset1 { s1[i - offset1] } else { 1 }
    if d0 != d1 && d0 != 1 && d1 != 1 {
      // Incompatible: numpy/Owl semantics cannot broadcast these dims.
      return None
    }
    result[i] = if d0 > d1 { d0 } else { d1 }
  }
  Some(result)
}

///|
/// Propagate shapes through the graph in topological order.
pub fn infer_shapes(graph : Graph) -> Unit {
  let topo = topological_sort(graph)
  for n in topo {
    if n.prev.val.length() == 0 {
      // Source nodes: prefer the shape of the value they currently hold.
      // Otherwise fall back to the op's own shape rule (Zeros/Ones/...); if
      // there is none, keep the shape declared through `set_node_shape`.
      match n.value.val {
        Some(v) => n.shape.val = [Some(@ndarray.shape(v))]
        None => {
          let inferred = infer_shape(n.op.val, [])
          match inferred[0] {
            Some(_) => set_node_shape(n, inferred)
            None => ()
          }
        }
      }
    } else {
      let input_shapes = Array::makei(n.prev.val.length(), fn(i) {
        get_node_shape(n.prev.val[i])
      })
      let output_shape = infer_shape(n.op.val, input_shapes)
      set_node_shape(n, output_shape)
    }
  }
}
