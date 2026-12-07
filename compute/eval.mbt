///|
/// Evaluate a single node given its input values.
/// Returns the output ndarray.
///
/// Scalar-parameter ops take their scalar as an extra input node holding a
/// shape-[1] ndarray (Owl's original design); the scalar is element [0] of
/// that input.
///
/// Ops whose semantics cannot be expressed statelessly in this single-output
/// graph model raise `NotImplemented`:
/// - AD prime variants (MinPrime/MaxPrime/LogSumExpPrime/L1normPrime/
///   L2normPrime/L2NormSqrPrime): backward masks need the forward output.
/// - FusedAdagrad: needs accumulated per-parameter gradient state.
/// - CopyRowTo/CopyColTo: need a row/column index missing from the payload.
/// - ToRows/OfRows: produce/consume a list of row vectors, not one ndarray.
fn eval_node(
  op : Op,
  inputs : Array[@ndarray.Ndarray],
) -> @ndarray.Ndarray raise {
  let required = _required_inputs(op)
  if inputs.length() < required {
    raise @core.OwlError::InvalidArgument(
      "eval_node: op '\{op_to_str(op)}' expects at least \{required} input(s), got \{inputs.length()}",
    )
  }
  match op {
    Noop => inputs[0]
    Var => inputs[0]
    Const => inputs[0]
    Empty(s) => @ndarray.zeros(s)
    Zeros(s) => @ndarray.zeros(s)
    Ones(s) => @ndarray.ones(s)
    Create(s) => @ndarray.zeros(s)
    Sequential(s) => _sequential(s)
    Uniform(s) => @ndarray.uniform(s, a=0.0, b=1.0)
    Gaussian(s) => @ndarray.gaussian(s, mu=0.0, sigma=1.0)
    Bernoulli(s) => @ndarray.bernoulli(s, p=0.5)
    Get(idx) =>
      // The fetched element is wrapped as a shape-[1] ndarray.
      @ndarray.from_data([1], [@ndarray.get(inputs[0], idx)])
    Set(idx) => {
      // Returns a modified copy; the original input is left untouched.
      let copy = @ndarray.copy(inputs[0])
      @ndarray.set(copy, idx, @ndarray.get(inputs[1], [0]))
      copy
    }
    Copy => @ndarray.copy(inputs[0])
    Reset => @ndarray.zeros(@ndarray.shape(inputs[0]))
    Reshape(s) =>
      @ndarray.reshape(
        inputs[0],
        _resolve_reshape(s, @ndarray.numel(inputs[0])),
      )
    Reverse => _reverse(inputs[0])
    Tile(reps) => @ndarray.tile(inputs[0], reps)
    Repeat(reps) => @ndarray.repeat(inputs[0], reps)
    Concatenate(axis) => @ndarray.concatenate(inputs, axis~)
    Stack(axis) => @ndarray.stack(inputs, axis~)
    Split(axis, parts) =>
      // Owl's split is a multi-output op; this single-output graph model
      // cannot expose the individual slices, so the first slice (output 0 in
      // Owl) is returned. The parts-total check from @ndarray.split still
      // applies.
      @ndarray.split(inputs[0], parts, axis~)[0]
    Draw(axis, count) => {
      // @ndarray.draw misuses its drawn index list as a slice range when
      // count > 1 (nondeterministic output shape), so draw one slice at a
      // time (shape [1, ...rest] with a length-1 axis) and concatenate the
      // results along the axis.
      if count < 1 {
        raise @core.OwlError::InvalidArgument("Draw requires a positive count")
      }
      let slices = Array::make(count, inputs[0])
      for i in 0..<count {
        let (drawn, _) = @ndarray.draw(inputs[0], 1, axis~)
        slices[i] = drawn
      }
      @ndarray.concatenate(slices, axis~)
    }
    OneHot(depth) => _one_hot(depth, inputs[0])
    Abs => @ndarray.abs(inputs[0])
    Neg => @ndarray.neg(inputs[0])
    Floor => @ndarray.map_elem(inputs[0], fn(v) { v.floor() })
    Ceil => @ndarray.map_elem(inputs[0], fn(v) { v.ceil() })
    Round => @ndarray.map_elem(inputs[0], fn(v) { v.round() })
    Sqr => @ndarray.mul(inputs[0], inputs[0])
    Sqrt => @ndarray.sqrt(inputs[0])
    Log => @ndarray.log(inputs[0])
    Log2 => @ndarray.map_elem(inputs[0], fn(v) { @math.log2(v) })
    Log10 => @ndarray.map_elem(inputs[0], fn(v) { @math.log10(v) })
    Exp => @ndarray.exp(inputs[0])
    Sin => @ndarray.sin(inputs[0])
    Cos => @ndarray.cos(inputs[0])
    Tan => @ndarray.tan(inputs[0])
    Sinh => @ndarray.sinh(inputs[0])
    Cosh => @ndarray.cosh(inputs[0])
    Tanh => @ndarray.tanh(inputs[0])
    Asin => @ndarray.asin(inputs[0])
    Acos => @ndarray.acos(inputs[0])
    Atan => @ndarray.atan(inputs[0])
    Asinh => @ndarray.asinh(inputs[0])
    Acosh => @ndarray.acosh(inputs[0])
    Atanh => @ndarray.atanh(inputs[0])
    // Axis-aware reductions: the payload (keep_dims, axis) is passed straight
    // through to the ndarray reduction.
    Min(keep_dims, axis) => @ndarray.min(inputs[0], axis~, keep_dims~)
    Max(keep_dims, axis) => @ndarray.max(inputs[0], axis~, keep_dims~)
    Sum(keep_dims, axis) => @ndarray.sum(inputs[0], axis~, keep_dims~)
    SumReduce(axis) => @ndarray.sum_reduce(inputs[0], axis~)
    Signum => @ndarray.map_elem(inputs[0], fn(v) { v.signum() })
    Sigmoid => @ndarray.sigmoid(inputs[0])
    Relu =>
      @ndarray.map_elem(inputs[0], fn(v) { if v > 0.0 { v } else { 0.0 } })
    MinPrime =>
      raise @core.OwlError::NotImplemented(
        "MinPrime: backward mask needs the forward output",
      )
    MaxPrime =>
      raise @core.OwlError::NotImplemented(
        "MaxPrime: backward mask needs the forward output",
      )
    SumPrime => @ndarray.ones(@ndarray.shape(inputs[0]))
    LogSumExpPrime =>
      raise @core.OwlError::NotImplemented(
        "LogSumExpPrime: backward needs the forward output",
      )
    LogSumExp(keep_dims, axis) =>
      @ndarray.log_sum_exp(inputs[0], axis~, keep_dims~)
    L1normPrime =>
      raise @core.OwlError::NotImplemented(
        "L1normPrime: backward mask needs the forward output",
      )
    L2normPrime =>
      raise @core.OwlError::NotImplemented(
        "L2normPrime: backward mask needs the forward output",
      )
    L2NormSqrPrime =>
      raise @core.OwlError::NotImplemented(
        "L2NormSqrPrime: backward mask needs the forward output",
      )
    ClipByValue => {
      // inputs: [x, min, max] where min/max are shape-[1] ndarrays.
      let lo = @ndarray.get(inputs[1], [0])
      let hi = @ndarray.get(inputs[2], [0])
      @ndarray.map_elem(inputs[0], fn(v) {
        if v < lo {
          lo
        } else if v > hi {
          hi
        } else {
          v
        }
      })
    }
    ClipByL2norm => {
      // inputs: [x, c]; clip x to L2 norm c when its norm exceeds c.
      let x = inputs[0]
      let c = @ndarray.get(inputs[1], [0])
      let norm = @ndarray.get(@ndarray.sum(@ndarray.mul(x, x)), [0]).sqrt()
      if norm > c {
        let scale = c / norm
        @ndarray.map_elem(x, fn(v) { v * scale })
      } else {
        x
      }
    }
    Pow => @ndarray.pow(inputs[0], inputs[1])
    ScalarPow => {
      // Owl semantics: the scalar is the base, i.e. s ** v.
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { @math.pow(s, v) })
    }
    PowScalar => {
      // Owl semantics: the scalar is the exponent, i.e. v ** s.
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { @math.pow(v, s) })
    }
    Atan2 => @ndarray.atan2(inputs[0], inputs[1])
    ScalarAtan2 => {
      // Owl semantics: the scalar precedes the array, i.e. atan2(s, v).
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { @math.atan2(s, v) })
    }
    Atan2Scalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { @math.atan2(v, s) })
    }
    Hypot =>
      @ndarray.map_elem2(inputs[0], inputs[1], fn(a, b) { @math.hypot(a, b) })
    Min2 =>
      @ndarray.map_elem2(inputs[0], inputs[1], fn(a, b) {
        if a < b {
          a
        } else {
          b
        }
      })
    Max2 =>
      @ndarray.map_elem2(inputs[0], inputs[1], fn(a, b) {
        if a > b {
          a
        } else {
          b
        }
      })
    Add => @ndarray.add(inputs[0], inputs[1])
    Sub => @ndarray.sub(inputs[0], inputs[1])
    Mul => @ndarray.mul(inputs[0], inputs[1])
    Div => @ndarray.div(inputs[0], inputs[1])
    AddScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { v + s })
    }
    SubScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { v - s })
    }
    MulScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { v * s })
    }
    DivScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { v / s })
    }
    ScalarAdd => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { s + v })
    }
    ScalarSub => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { s - v })
    }
    ScalarMul => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { s * v })
    }
    ScalarDiv => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { s / v })
    }
    FMA => @ndarray.add(@ndarray.mul(inputs[0], inputs[1]), inputs[2])
    EltEqual => @ndarray.elt_equal(inputs[0], inputs[1])
    EltNotEqual =>
      @ndarray.map_elem2(
        @ndarray.elt_equal(inputs[0], inputs[1]),
        @ndarray.ones(@ndarray.shape(inputs[0])),
        fn(a, b) { b - a },
      )
    EltLess => @ndarray.elt_less(inputs[0], inputs[1])
    EltGreater => @ndarray.elt_greater(inputs[0], inputs[1])
    EltLessEqual => @ndarray.elt_less_equal(inputs[0], inputs[1])
    EltGreaterEqual => @ndarray.elt_greater_equal(inputs[0], inputs[1])
    EltEqualScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { if v == s { 1.0 } else { 0.0 } })
    }
    EltNotEqualScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { if v != s { 1.0 } else { 0.0 } })
    }
    EltLessScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { if v < s { 1.0 } else { 0.0 } })
    }
    EltGreaterScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { if v > s { 1.0 } else { 0.0 } })
    }
    EltLessEqualScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { if v <= s { 1.0 } else { 0.0 } })
    }
    EltGreaterEqualScalar => {
      let s = _scalar2(inputs)
      @ndarray.map_elem(inputs[0], fn(v) { if v >= s { 1.0 } else { 0.0 } })
    }
    Conv1d(padding, stride) => {
      _require_rank(inputs[0], 3, "Conv1d input")
      _require_rank(inputs[1], 3, "Conv1d kernel")
      @ndarray.conv1d(inputs[0], inputs[1], stride, padding~)
    }
    Conv2d(padding, stride) => {
      _require_rank(inputs[0], 4, "Conv2d input")
      _require_rank(inputs[1], 4, "Conv2d kernel")
      @ndarray.conv2d(inputs[0], inputs[1], stride, padding~)
    }
    Conv3d(padding, stride) => {
      _require_rank(inputs[0], 5, "Conv3d input")
      _require_rank(inputs[1], 5, "Conv3d kernel")
      @ndarray.conv3d(inputs[0], inputs[1], stride, padding~)
    }
    TransposeConv1d(padding, stride) => {
      _require_rank(inputs[0], 3, "TransposeConv1d input")
      _require_rank(inputs[1], 3, "TransposeConv1d kernel")
      @ndarray.transpose_conv1d(inputs[0], inputs[1], stride, padding~)
    }
    TransposeConv2d(padding, stride) => {
      _require_rank(inputs[0], 4, "TransposeConv2d input")
      _require_rank(inputs[1], 4, "TransposeConv2d kernel")
      @ndarray.transpose_conv2d(inputs[0], inputs[1], stride, padding~)
    }
    TransposeConv3d(padding, stride) => {
      _require_rank(inputs[0], 5, "TransposeConv3d input")
      _require_rank(inputs[1], 5, "TransposeConv3d kernel")
      @ndarray.transpose_conv3d(inputs[0], inputs[1], stride, padding~)
    }
    MaxPool1d(padding, kernel, stride) => {
      _require_rank(inputs[0], 3, "MaxPool1d input")
      @ndarray.max_pool1d(inputs[0], kernel, stride, padding~)
    }
    MaxPool2d(padding, kernel, stride) => {
      _require_rank(inputs[0], 4, "MaxPool2d input")
      @ndarray.max_pool2d(inputs[0], kernel, stride, padding~)
    }
    MaxPool3d(padding, kernel, stride) => {
      _require_rank(inputs[0], 5, "MaxPool3d input")
      @ndarray.max_pool3d(inputs[0], kernel, stride, padding~)
    }
    AvgPool1d(padding, kernel, stride) => {
      _require_rank(inputs[0], 3, "AvgPool1d input")
      @ndarray.avg_pool1d(inputs[0], kernel, stride, padding~)
    }
    AvgPool2d(padding, kernel, stride) => {
      _require_rank(inputs[0], 4, "AvgPool2d input")
      @ndarray.avg_pool2d(inputs[0], kernel, stride, padding~)
    }
    AvgPool3d(padding, kernel, stride) => {
      _require_rank(inputs[0], 5, "AvgPool3d input")
      @ndarray.avg_pool3d(inputs[0], kernel, stride, padding~)
    }
    UpSampling2d(scale) => @ndarray.upsampling2d(inputs[0], scale)
    RowNum => {
      let shape = @ndarray.shape(inputs[0])
      if shape.length() != 2 {
        raise @core.OwlError::InvalidArgument("RowNum requires a 2D input")
      }
      @ndarray.from_data([1], [shape[0].to_double()])
    }
    ColNum => {
      let shape = @ndarray.shape(inputs[0])
      if shape.length() != 2 {
        raise @core.OwlError::InvalidArgument("ColNum requires a 2D input")
      }
      @ndarray.from_data([1], [shape[1].to_double()])
    }
    Row => {
      // A 1D input is treated as a single row; a 2D input yields a
      // [1, cols] sub-matrix containing row 0.
      let shape = @ndarray.shape(inputs[0])
      match shape.length() {
        1 => @ndarray.reshape(inputs[0], [1, shape[0]])
        2 =>
          if shape[0] == 0 {
            raise @core.OwlError::InvalidArgument(
              "Row requires a non-empty input",
            )
          } else {
            @ndarray.rows(inputs[0], [0])
          }
        _ =>
          raise @core.OwlError::InvalidArgument("Row requires a 1D or 2D input")
      }
    }
    Rows(idxs) => {
      let shape = @ndarray.shape(inputs[0])
      if shape.length() != 2 {
        raise @core.OwlError::InvalidArgument("Rows requires a 2D input")
      }
      for idx in idxs {
        if idx < 0 || idx >= shape[0] {
          raise @core.OwlError::OutOfRange(index=idx, bound=shape[0])
        }
      }
      @ndarray.rows(inputs[0], idxs)
    }
    CopyRowTo =>
      raise @core.OwlError::NotImplemented(
        "CopyRowTo: needs a row index parameter missing from the op payload",
      )
    CopyColTo =>
      raise @core.OwlError::NotImplemented(
        "CopyColTo: needs a column index parameter missing from the op payload",
      )
    Dot(transa, transb) => {
      let x = if transa { @ndarray.transpose(inputs[0]) } else { inputs[0] }
      let y = if transb { @ndarray.transpose(inputs[1]) } else { inputs[1] }
      @ndarray.dot(x, y)
    }
    Inv => {
      _require_rank(inputs[0], 2, "Inv")
      @linalg.inv(inputs[0])
    }
    Trace => {
      _require_rank(inputs[0], 2, "Trace")
      @ndarray.from_data([1], [@linalg.trace(inputs[0])])
    }
    Transpose(axis) => @ndarray.transpose(inputs[0], axis~)
    ToRows =>
      raise @core.OwlError::NotImplemented(
        "ToRows: returns a list of row vectors, not a single ndarray",
      )
    OfRows =>
      raise @core.OwlError::NotImplemented(
        "OfRows: takes a list of row vectors, not a single ndarray",
      )
    FusedAdagrad(_, _) =>
      raise @core.OwlError::NotImplemented(
        "FusedAdagrad: needs accumulated per-parameter gradient state",
      )
  }
}

///|
/// Minimum number of inputs an op indexes into. Used to turn a mis-wired graph
/// (too few `connect` calls) into a clear `InvalidArgument` instead of an
/// out-of-bounds panic deep inside the op.
fn _required_inputs(op : Op) -> Int32 {
  match op {
    FMA | ClipByValue => 3
    Empty(_)
    | Zeros(_)
    | Ones(_)
    | Create(_)
    | Sequential(_)
    | Uniform(_)
    | Gaussian(_)
    | Bernoulli(_)
    | CopyRowTo
    | CopyColTo
    | ToRows
    | OfRows
    | FusedAdagrad(_, _) => 0
    Add
    | Sub
    | Mul
    | Div
    | Pow
    | Atan2
    | Hypot
    | Min2
    | Max2
    | EltEqual
    | EltNotEqual
    | EltLess
    | EltGreater
    | EltLessEqual
    | EltGreaterEqual
    | Dot(_, _)
    | AddScalar
    | SubScalar
    | MulScalar
    | DivScalar
    | ScalarAdd
    | ScalarSub
    | ScalarMul
    | ScalarDiv
    | ScalarPow
    | PowScalar
    | ScalarAtan2
    | Atan2Scalar
    | EltEqualScalar
    | EltNotEqualScalar
    | EltLessScalar
    | EltGreaterScalar
    | EltLessEqualScalar
    | EltGreaterEqualScalar
    | Set(_)
    | Conv1d(_, _)
    | Conv2d(_, _)
    | Conv3d(_, _)
    | TransposeConv1d(_, _)
    | TransposeConv2d(_, _)
    | TransposeConv3d(_, _) => 2
    _ => 1
  }
}

///|
/// Extract the scalar carried by the second input (a shape-[1] ndarray),
/// following Owl's design where scalar parameters are extra input nodes.
fn _scalar2(inputs : Array[@ndarray.Ndarray]) -> Double raise {
  @ndarray.get(inputs[1], [0])
}

///|
/// Resolve `Reshape`'s target shape against the actual element count, so that
/// a mis-sized reshape is rejected instead of silently keeping a data buffer
/// of a different length than the requested shape.
fn _resolve_reshape(s : Array[Int32], n : Int32) -> Array[Int32] raise {
  let mut unknown = 0
  let mut product : Int32 = 1
  for d in s {
    if d == -1 {
      unknown += 1
    } else if d < 0 {
      raise @core.OwlError::InvalidArgument(
        "Reshape: dimensions must be non-negative or -1",
      )
    } else {
      product = product * d
    }
  }
  if unknown > 1 {
    raise @core.OwlError::InvalidArgument(
      "Reshape: can only infer one dimension (-1)",
    )
  }
  if unknown == 1 {
    if product == 0 || n % product != 0 {
      raise @core.OwlError::InvalidArgument(
        "Reshape: cannot infer the -1 dimension for \{n} elements",
      )
    }
    return s.copy().map(fn(d) { if d == -1 { n / product } else { d } })
  }
  if product != n {
    raise @core.OwlError::InvalidArgument(
      "Reshape: cannot reshape \{n} elements into the requested shape",
    )
  }
  s.copy()
}

///|
/// Raise a clean `InvalidArgument` instead of letting an op index past the end
/// of `shape` when it is handed an array of the wrong rank.
fn _require_rank(
  x : @ndarray.Ndarray,
  expected : Int32,
  what : String,
) -> Unit raise {
  let actual = @ndarray.shape(x).length()
  if actual != expected {
    raise @core.OwlError::InvalidArgument(
      "\{what} requires a \{expected}D input, got \{actual}D",
    )
  }
}

///|
/// One-hot encode a 1D integer-valued array: row i is the one-hot vector of
/// element i. Indices outside [0, depth) raise.
fn _one_hot(depth : Int32, x : @ndarray.Ndarray) -> @ndarray.Ndarray raise {
  if @ndarray.shape(x).length() != 1 {
    raise @core.OwlError::InvalidArgument("OneHot requires a 1D input")
  }
  let bound = depth.to_double()
  let n = @ndarray.numel(x)
  for i in 0..<n {
    let v = @ndarray.get(x, [i])
    if v < 0.0 || v >= bound {
      raise @core.OwlError::InvalidArgument(
        "OneHot index \{v} out of range for depth \{depth}",
      )
    }
  }
  @ndarray.one_hot(depth, x)
}

///|
fn _sequential(shape : Array[Int32]) -> @ndarray.Ndarray {
  let total = _array_prod(shape)
  let data = FixedArray::makei(total, fn(i) { i.to_double() })
  @ndarray.from_data(shape, data)
}

///|
fn _array_prod(arr : Array[Int32]) -> Int32 {
  let mut p = 1
  for v in arr {
    p = p * v
  }
  p
}

///|
/// Reverse the element order of an ndarray.
/// Note: directly accesses `x.data` assuming contiguous row-major layout.
/// This bypasses ndarray's stride/shape abstraction.
fn _reverse(x : @ndarray.Ndarray) -> @ndarray.Ndarray {
  let shape = @ndarray.shape(x)
  let n = @ndarray.numel(x)
  let data = FixedArray::makei(n, fn(i) { x.data[n - 1 - i] })
  @ndarray.from_data(shape, data)
}

///|
/// Evaluate the entire graph in topological order.
///
/// A node is recomputed when it is `Invalid`: either it has never been
/// computed, or an upstream value changed and `set_node_value` invalidated it.
/// Nodes that are still `Valid` reuse their cached value.
pub fn eval_graph(graph : Graph) -> Unit raise {
  if has_cycle(graph) {
    raise @core.OwlError::InvalidArgument(
      "eval_graph: dependency cycle detected in graph '\{graph.name.val}'",
    )
  }
  let topo = topological_sort(graph)
  for n in topo {
    if !is_valid(n) {
      match n.prev.val.length() {
        0 =>
          match n.op.val {
            // These ops carry their value in an input node, so an empty
            // predecessor list means the caller forgot to assign it.
            Var | Noop | Const =>
              raise @core.OwlError::InvalidArgument(
                "eval_graph: input node '\{node_name(n)}' has no value",
              )
            _ => ()
          }
        _ => ()
      }
      let inputs = Array::makei(n.prev.val.length(), fn(i) raise {
        get_node_value(n.prev.val[i])
      })
      let result = eval_node(n.op.val, inputs)
      set_node_value(n, result)
    }
  }
}

///|
/// Evaluate the graph and return the output values.
pub fn eval_outputs(graph : Graph) -> Array[@ndarray.Ndarray] raise {
  eval_graph(graph)
  Array::makei(graph.output.val.length(), fn(i) raise {
    get_node_value(graph.output.val[i])
  })
}
