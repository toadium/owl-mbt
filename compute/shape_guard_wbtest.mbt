///|
/// Shape-inference guard tests (0.3.8): `infer_shape` must answer `None` — never
/// a plausible-but-wrong shape — when an op's inputs are malformed. Each case
/// is paired with a positive control so the test cannot pass vacuously, and the
/// graph-level checks confirm that "unknown shape" surfaces as an
/// `InvalidArgument` from `eval_graph` rather than a silent wrong result.

///|
/// Convert an Int shape to the Int32 shape used by inference.

///|
/// Infer the first output shape of `op` from fully known input shapes.
fn _sg_infer(op : Op, inputs : Array[Array[Int32]]) -> Array[Int32]? {
  let wrapped = Array::makei(inputs.length(), fn(i) { [Some(inputs[i])] })
  infer_shape(op, wrapped)[0]
}

///|
/// Infer with raw (possibly unknown) input shapes.
fn _sg_infer_raw(
  op : Op,
  inputs : Array[Array[Array[Int32]?]],
) -> Array[Int32]? {
  infer_shape(op, inputs)[0]
}

///|
/// Assert that inference reports an unknown shape.
fn _sg_none(
  label : String,
  op : Op,
  inputs : Array[Array[Int32]],
) -> Unit raise {
  match _sg_infer(op, inputs) {
    None => ()
    Some(s) =>
      fail("\{label}: expected an unknown shape, got a \{s.length()}-dim shape")
  }
}

///|
/// Assert the inferred shape equals the expected one.
fn _sg_some(
  label : String,
  op : Op,
  inputs : Array[Array[Int32]],
  expected : Array[Int32],
) -> Unit raise {
  let want = expected
  match _sg_infer(op, inputs) {
    None => fail("\{label}: expected a shape, got unknown")
    Some(s) =>
      if s != want {
        fail(
          "\{label}: expected a \{want.length()}-dim shape, got \{s.length()}",
        )
      }
  }
}

///|
fn _sg_raises_invalid(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    @core.OwlError::InvalidArgument(_) => true
    _ => false
  } noraise {
    _ => false
  }
}

///|
test "shape guard: concatenate" {
  _sg_some("concat axis0", Op::Concatenate(0), [[2, 3], [4, 3]], [6, 3])
  _sg_some("concat axis1", Op::Concatenate(1), [[2, 3], [2, 4]], [2, 7])
  _sg_none("concat axis out of range", Op::Concatenate(2), [[2, 3], [4, 3]])
  _sg_none("concat empty input list", Op::Concatenate(0), [])
  _sg_none("concat rank mismatch", Op::Concatenate(0), [[2, 3], [4]])
  _sg_none("concat non-axis dim mismatch", Op::Concatenate(0), [[2, 3], [2, 4]])
  // Unknown shapes propagate as unknown rather than as a default.
  @test.assert_eq(
    None,
    _sg_infer_raw(Op::Concatenate(0), [[None], [Some([4, 3])]]),
  )
  @test.assert_eq(None, _sg_infer_raw(Op::Concatenate(0), [[]]))
}

///|
test "shape guard: stack" {
  _sg_some("stack axis0", Op::Stack(0), [[2, 3], [2, 3]], [2, 2, 3])
  _sg_some("stack axis1", Op::Stack(1), [[2, 3], [2, 3]], [2, 2, 3])
  _sg_some("stack axis -1", Op::Stack(-1), [[2, 3], [2, 3]], [2, 3, 2])
  _sg_some("stack axis -2", Op::Stack(-2), [[2, 3], [2, 3]], [2, 2, 3])
  _sg_none("stack empty input list", Op::Stack(0), [])
  _sg_none("stack axis too large", Op::Stack(5), [[2, 3], [2, 3]])
  _sg_none("stack axis too negative", Op::Stack(-5), [[2, 3], [2, 3]])
  _sg_none("stack rank mismatch", Op::Stack(0), [[2, 3], [2]])
  _sg_none("stack shape mismatch", Op::Stack(0), [[2, 3], [2, 4]])
}

///|
test "shape guard: tile, repeat, split" {
  _sg_some("tile", Op::Tile([2, 2]), [[2, 3]], [4, 6])
  _sg_some("repeat", Op::Repeat([2, 1]), [[2, 3]], [4, 3])
  _sg_none("tile reps rank mismatch", Op::Tile([2]), [[2, 3]])
  _sg_none("tile negative reps", Op::Tile([2, -1]), [[2, 3]])
  _sg_some("split axis0", Op::Split(0, [2, 4]), [[6, 3]], [2, 3])
  _sg_none("split axis out of range", Op::Split(5, [2, 4]), [[6, 3]])
  _sg_none("split empty parts", Op::Split(0, []), [[6, 3]])
  _sg_none("split parts do not add up", Op::Split(0, [2, 2]), [[6, 3]])
}

///|
test "shape guard: draw, one_hot, row, rows" {
  _sg_some("draw axis0", Op::Draw(0, 2), [[5, 3]], [2, 3])
  _sg_none("draw axis out of range", Op::Draw(9, 2), [[5, 3]])
  _sg_none("draw zero count", Op::Draw(0, 0), [[5, 3]])
  _sg_some("one_hot", Op::OneHot(3), [[4]], [4, 3])
  _sg_none("one_hot zero depth", Op::OneHot(0), [[4]])
  _sg_none("one_hot rank 2", Op::OneHot(3), [[4, 2]])
  _sg_some("row from vector", Op::Row, [[4]], [1, 4])
  _sg_some("row from matrix", Op::Row, [[4, 5]], [1, 5])
  _sg_none("row rank 3", Op::Row, [[4, 5, 6]])
  _sg_some("rows", Op::Rows([0, 2]), [[3, 4]], [2, 4])
  _sg_none("rows rank 1", Op::Rows([0]), [[3]])
  _sg_none("rows index out of range", Op::Rows([9]), [[3, 4]])
  _sg_none("rows negative index", Op::Rows([-1]), [[3, 4]])
}

///|
test "shape guard: conv and pooling windows" {
  // conv1d [b, cols, ch] * [k, ch, out]
  _sg_some(
    "conv1d valid",
    Op::Conv1d(@core.Padding::Valid, [1]),
    [[1, 8, 3], [3, 3, 4]],
    [1, 6, 4],
  )
  _sg_some(
    "conv1d same",
    Op::Conv1d(@core.Padding::Same, [2]),
    [[1, 8, 3], [3, 3, 4]],
    [1, 4, 4],
  )
  _sg_none(
    "conv1d stride rank mismatch",
    Op::Conv1d(@core.Padding::Valid, [1, 1]),
    [[1, 8, 3], [3, 3, 4]],
  )
  _sg_none(
    "conv1d kernel rank mismatch",
    Op::Conv1d(@core.Padding::Valid, [1]),
    [[1, 8, 3], [3, 4]],
  )
  _sg_none(
    "conv1d window larger than input",
    Op::Conv1d(@core.Padding::Valid, [1]),
    [[1, 3, 3], [5, 3, 4]],
  )
  // max_pool2d [b, cols, rows, ch]
  _sg_some(
    "pool2d valid",
    Op::MaxPool2d(@core.Padding::Valid, [2, 2], [2, 2]),
    [[1, 4, 4, 2]],
    [1, 2, 2, 2],
  )
  _sg_none(
    "pool2d kernel rank mismatch",
    Op::MaxPool2d(@core.Padding::Valid, [2], [2, 2]),
    [[1, 4, 4, 2]],
  )
  _sg_none(
    "pool2d stride rank mismatch",
    Op::MaxPool2d(@core.Padding::Valid, [2, 2], [2]),
    [[1, 4, 4, 2]],
  )
  _sg_none(
    "pool2d window larger than input",
    Op::MaxPool2d(@core.Padding::Valid, [5, 5], [1, 1]),
    [[1, 4, 4, 2]],
  )
}

///|
test "shape guard: transpose conv" {
  // transpose_conv1d [b, cols, ch] * [k, ch, out]
  _sg_some(
    "tconv1d same",
    Op::TransposeConv1d(@core.Padding::Same, [2]),
    [[1, 4, 3], [3, 3, 4]],
    [1, 8, 4],
  )
  _sg_none(
    "tconv1d stride rank mismatch",
    Op::TransposeConv1d(@core.Padding::Same, [2, 2]),
    [[1, 4, 3], [3, 3, 4]],
  )
  _sg_none(
    "tconv1d non-positive stride",
    Op::TransposeConv1d(@core.Padding::Same, [0]),
    [[1, 4, 3], [3, 3, 4]],
  )
  _sg_none(
    "tconv1d channel mismatch",
    Op::TransposeConv1d(@core.Padding::Same, [2]),
    [[1, 4, 3], [3, 5, 4]],
  )
}

///|
test "shape guard: unknown shape stays unknown at graph level" {
  // A source node with no value and no shape rule keeps `None` instead of
  // fabricating a shape.
  let g = make_graph("unknown_source")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Neg, "y")
  connect(x, y)
  set_inputs(g, [x])
  set_outputs(g, [y])
  infer_shapes(g)
  @test.assert_eq(None, get_node_shape(x)[0])
  @test.assert_eq(None, get_node_shape(y)[0])
  // Evaluating without a value must name the node, not crash or return junk.
  @test.assert_eq(true, _sg_raises_invalid(fn() raise { eval_graph(g) }))
}

///|
test "shape guard: invalid graphs fail at eval, not with a wrong shape" {
  // Concatenate along axis 0 with mismatched non-axis dims: inference says
  // "unknown", eval must reject it.
  let g = make_graph("concat_bad")
  let a = make_node(g, Op::Var, "a")
  set_node_value(a, @ndarray.zeros([2, 3]))
  let b = make_node(g, Op::Var, "b")
  set_node_value(b, @ndarray.zeros([2, 4]))
  let out = make_node(g, Op::Concatenate(0), "out")
  connect(a, out)
  connect(b, out)
  set_inputs(g, [a, b])
  set_outputs(g, [out])
  infer_shapes(g)
  @test.assert_eq(None, get_node_shape(out)[0])
  @test.assert_eq(true, _sg_raises_invalid(fn() raise { eval_graph(g) }))
  // Stack with differing shapes: same contract.
  let g2 = make_graph("stack_bad")
  let c = make_node(g2, Op::Var, "c")
  set_node_value(c, @ndarray.zeros([2, 3]))
  let d = make_node(g2, Op::Var, "d")
  set_node_value(d, @ndarray.zeros([2, 4]))
  let out2 = make_node(g2, Op::Stack(0), "out")
  connect(c, out2)
  connect(d, out2)
  set_inputs(g2, [c, d])
  set_outputs(g2, [out2])
  infer_shapes(g2)
  @test.assert_eq(None, get_node_shape(out2)[0])
  @test.assert_eq(true, _sg_raises_invalid(fn() raise { eval_graph(g2) }))
}

///|
test "shape guard: mixed known and unknown inputs" {
  // Input 0 known, a later input unknown: the result must be unknown, not the
  // shape implied by input 0 alone.
  @test.assert_eq(
    None,
    _sg_infer_raw(Op::Concatenate(0), [[Some([2, 3])], [None]]),
  )
  @test.assert_eq(None, _sg_infer_raw(Op::Stack(0), [[Some([2, 3])], [None]]))
  // An input with no recorded outputs at all is also unknown.
  @test.assert_eq(None, _sg_infer_raw(Op::Concatenate(0), [[Some([2, 3])], []]))
  @test.assert_eq(None, _sg_infer_raw(Op::Stack(0), [[Some([2, 3])], []]))
  // A single unknown operand stays unknown.
  @test.assert_eq(None, _sg_infer_raw(Op::RowNum, [[None]]))
  @test.assert_eq(None, _sg_infer_raw(Op::ColNum, [[None]]))
  // FMA broadcasts three operands; a later unknown operand is unknown.
  @test.assert_eq(
    None,
    _sg_infer_raw(Op::FMA, [[Some([2, 1])], [Some([2, 3])], [None]]),
  )
  @test.assert_eq(
    None,
    _sg_infer_raw(Op::FMA, [[None], [Some([2, 3])], [Some([2, 3])]]),
  )
}

///|
test "shape guard: dot contract" {
  _sg_some("dot 1d*1d", Op::Dot(false, false), [[3], [3]], [1])
  _sg_some("dot 1d*2d", Op::Dot(false, false), [[3], [3, 4]], [4])
  _sg_some("dot 2d*1d", Op::Dot(false, false), [[2, 3], [3]], [2])
  _sg_some("dot 2d*2d", Op::Dot(false, false), [[2, 3], [3, 4]], [2, 4])
  _sg_some("dot 2d*2d transa", Op::Dot(true, false), [[3, 2], [3, 4]], [2, 4])
  _sg_some("dot 2d*2d transb", Op::Dot(false, true), [[2, 3], [4, 3]], [2, 4])
  // Inner dimensions must agree; otherwise the answer is unknown, not a guess.
  _sg_none("dot 1d*1d mismatch", Op::Dot(false, false), [[3], [4]])
  _sg_none("dot 1d*2d mismatch", Op::Dot(false, false), [[3], [4, 5]])
  _sg_none("dot 2d*1d mismatch", Op::Dot(false, false), [[2, 3], [4]])
  _sg_none("dot 2d*2d mismatch", Op::Dot(false, false), [[2, 3], [4, 5]])
  _sg_none("dot 2d*2d transa mismatch", Op::Dot(true, false), [[3, 2], [1, 4]])
  // Rank 3+ is not supported by dot: must be unknown.
  _sg_none("dot rank 3", Op::Dot(false, false), [[2, 2, 3], [3, 4]])
}
