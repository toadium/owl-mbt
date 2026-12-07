///|
/// Shape-oracle tests: for every op covered by inference, the inferred output
/// shape must equal the shape actually produced by `eval_node`. This is the
/// differential check that the reported transpose defect was hiding behind.

///|
/// Build a one-op graph, infer the output shape, evaluate it, then assert that
/// inferred shape == evaluated shape. Returns the evaluated shape.
fn _oracle_shape(
  op : Op,
  inputs : Array[@ndarray.Ndarray],
) -> Array[Int32] raise {
  let g = make_graph("oracle")
  let nodes : Array[Node] = []
  for i in 0..<inputs.length() {
    let n = make_node(g, Op::Var, "in\{i}")
    set_node_value(n, inputs[i])
    nodes.push(n)
  }
  let out = make_node(g, op, "out")
  for n in nodes {
    connect(n, out)
  }
  set_inputs(g, nodes)
  set_outputs(g, [out])
  infer_shapes(g)
  let inferred = get_node_shape(out)[0]
  eval_graph(g)
  let value = get_node_value(out)
  let actual = @ndarray.shape(value)
  match inferred {
    None => {
      println("inferred shape is unknown for \{op_to_str(op)}")
      @test.assert_eq(false, true)
    }
    Some(s) => @test.assert_eq(actual, s)
  }
  // The evaluated node's shape must also be in sync with its value.
  match get_node_shape(out)[0] {
    Some(s) => @test.assert_eq(actual, s)
    None => @test.assert_eq(false, true)
  }
  actual
}

///|
test "oracle: elementwise and layout ops" {
  let x23 = @ndarray.zeros([2, 3])
  let x234 = @ndarray.zeros([2, 3, 4])
  let cases : Array[(Op, Array[@ndarray.Ndarray])] = [
    (Op::Abs, [x23]),
    (Op::Neg, [x23]),
    (Op::Sigmoid, [x23]),
    (Op::Transpose([]), [x23]),
    (Op::Transpose([2, 0, 1]), [x234]),
    (Op::Transpose([1, 0]), [x23]),
    (Op::Reshape([3, 2]), [x23]),
    (Op::Reverse, [x23]),
    (Op::Tile([2, 3]), [x23]),
    (Op::Repeat([2, 2]), [x23]),
    (Op::Copy, [x23]),
    (Op::Reset, [x23]),
    (Op::Get([0, 0]), [x23]),
    (Op::Set([0, 0]), [x23, @ndarray.of_array([9.0], [1])]),
  ]
  for c in cases {
    let _ = _oracle_shape(c.0, c.1)
  }
}

///|
test "oracle: joining and splitting ops" {
  let x23 = @ndarray.zeros([2, 3])
  let x43 = @ndarray.zeros([4, 3])
  let x22 = @ndarray.zeros([2, 2])
  let x34 = @ndarray.zeros([3, 4])
  let cases : Array[(Op, Array[@ndarray.Ndarray])] = [
    (Op::Concatenate(0), [x23, x43]),
    (Op::Concatenate(1), [x23, x22]),
    (Op::Stack(0), [x23, x23]),
    (Op::Stack(1), [x23, x23]),
    (Op::Stack(-1), [x23, x23]),
    (Op::Split(0, [2, 1]), [x34]),
    (Op::Split(1, [1, 3]), [x34]),
    (Op::OneHot(3), [@ndarray.of_array([0.0, 1.0, 2.0, 1.0], [4])]),
    (Op::Draw(0, 2), [@ndarray.zeros([5, 3])]),
    (Op::Draw(1, 4), [@ndarray.zeros([5, 3])]),
    (Op::Row, [@ndarray.zeros([4])]),
    (Op::Row, [@ndarray.zeros([4, 5])]),
    (Op::Rows([0, 2]), [x34]),
  ]
  for c in cases {
    let _ = _oracle_shape(c.0, c.1)
  }
}

///|
test "oracle: reductions and linear algebra" {
  let x23 = @ndarray.zeros([2, 3])
  let eye = @ndarray.of_array([1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0], [
    3, 3,
  ])
  let cases : Array[(Op, Array[@ndarray.Ndarray])] = [
    (Op::Sum(true, 0), [x23]),
    (Op::Sum(false, 0), [x23]),
    (Op::Sum(true, 1), [x23]),
    (Op::Sum(false, 1), [x23]),
    (Op::Sum(true, -1), [x23]),
    (Op::SumReduce([0]), [x23]),
    (Op::Min(true, 0), [x23]),
    (Op::Max(false, 1), [x23]),
    (Op::LogSumExp(true, 0), [x23]),
    (Op::RowNum, [x23]),
    (Op::ColNum, [x23]),
    (Op::Trace, [eye]),
    (Op::Inv, [eye]),
    (Op::Dot(false, false), [x23, @ndarray.zeros([3, 4])]),
  ]
  for c in cases {
    let _ = _oracle_shape(c.0, c.1)
  }
}

///|
test "oracle: broadcasting and scalar-parameter ops" {
  let x23 = @ndarray.zeros([2, 3])
  let s1 = @ndarray.of_array([2.0], [1])
  let cases : Array[(Op, Array[@ndarray.Ndarray])] = [
    (Op::Add, [x23, @ndarray.zeros([3])]),
    (Op::Mul, [x23, @ndarray.zeros([2, 1])]),
    (Op::Pow, [x23, x23]),
    (Op::FMA, [x23, x23, x23]),
    (Op::AddScalar, [x23, s1]),
    (Op::MulScalar, [x23, s1]),
    (Op::ScalarSub, [x23, s1]),
    (Op::EltLessScalar, [x23, s1]),
    (Op::ClipByValue, [x23, s1, @ndarray.of_array([9.0], [1])]),
    (Op::ClipByL2norm, [x23, s1]),
  ]
  for c in cases {
    let _ = _oracle_shape(c.0, c.1)
  }
}

///|
test "oracle: convolution and pooling ops" {
  let c1 = @ndarray.zeros([2, 5, 3])
  let k1 = @ndarray.zeros([3, 3, 4])
  let c2 = @ndarray.zeros([2, 5, 6, 3])
  let k2 = @ndarray.zeros([3, 3, 3, 4])
  let c3 = @ndarray.zeros([2, 5, 6, 4, 3])
  let k3 = @ndarray.zeros([3, 3, 3, 3, 4])
  let cases : Array[(Op, Array[@ndarray.Ndarray])] = [
    (Op::Conv1d(@core.Padding::Same, [1]), [c1, k1]),
    (Op::Conv1d(@core.Padding::Valid, [2]), [c1, k1]),
    (Op::Conv2d(@core.Padding::Same, [1, 1]), [c2, k2]),
    (Op::Conv2d(@core.Padding::Valid, [2, 2]), [c2, k2]),
    (Op::Conv3d(@core.Padding::Same, [1, 1, 1]), [c3, k3]),
    (Op::MaxPool1d(@core.Padding::Same, [2], [2]), [c1]),
    (Op::MaxPool2d(@core.Padding::Valid, [2, 2], [2, 2]), [c2]),
    (Op::AvgPool3d(@core.Padding::Same, [2, 2, 2], [2, 2, 2]), [c3]),
    (Op::UpSampling2d([2, 3]), [c2]),
    (Op::TransposeConv1d(@core.Padding::Same, [2]), [c1, k1]),
    (Op::TransposeConv1d(@core.Padding::Valid, [2]), [c1, k1]),
    (Op::TransposeConv2d(@core.Padding::Same, [2, 2]), [c2, k2]),
    (Op::TransposeConv2d(@core.Padding::Valid, [2, 2]), [c2, k2]),
    (Op::TransposeConv3d(@core.Padding::Same, [2, 2, 2]), [c3, k3]),
  ]
  for c in cases {
    let _ = _oracle_shape(c.0, c.1)
  }
}

///|
test "oracle: shapes follow input value updates" {
  let g = make_graph("shape_refresh")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Transpose([]), "y")
  connect(x, y)
  set_inputs(g, [x])
  set_outputs(g, [y])
  set_node_value(x, @ndarray.zeros([2, 3]))
  infer_shapes(g)
  match get_node_shape(y)[0] {
    Some(s) => @test.assert_eq([3, 2], s)
    None => @test.assert_eq(false, true)
  }
  // Change the input shape; inference must not keep the old answer.
  set_node_value(x, @ndarray.zeros([4, 5]))
  infer_shapes(g)
  match get_node_shape(y)[0] {
    Some(s) => @test.assert_eq([5, 4], s)
    None => @test.assert_eq(false, true)
  }
  eval_graph(g)
  @test.assert_eq([5, 4], @ndarray.shape(get_node_value(y)))
}

///|
test "oracle: reading a stale value raises instead of lying" {
  let g = make_graph("stale_read")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Neg, "y")
  connect(x, y)
  set_inputs(g, [x])
  set_outputs(g, [y])
  set_node_value(x, @ndarray.of_array([1.0], [1]))
  eval_graph(g)
  @test.assert_eq(-1.0, @ndarray.get(get_node_value(y), [0]))
  set_node_value(x, @ndarray.of_array([2.0], [1]))
  @test.assert_eq(false, is_valid(y))
  let mut raised = false
  try {
    let _ = get_node_value(y)
  } catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  }
  @test.assert_eq(true, raised)
  eval_graph(g)
  @test.assert_eq(true, is_valid(y))
  @test.assert_eq(-2.0, @ndarray.get(get_node_value(y), [0]))
}

///|
test "oracle: eval without input value reports the node name" {
  let g = make_graph("missing_input")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Neg, "y")
  connect(x, y)
  set_inputs(g, [x])
  set_outputs(g, [y])
  let mut raised = false
  eval_graph(g) catch {
    @core.OwlError::InvalidArgument(msg) => raised = msg.contains("x")
    _ => ()
  }
  @test.assert_eq(true, raised)
}
