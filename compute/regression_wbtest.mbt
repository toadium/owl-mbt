///|
/// Regression tests for the two defects reported by the November hackathon
/// review:
///   1. shape inference for Transpose returned the input shape unchanged;
///   2. re-evaluating after an input was updated returned a stale result.

///|
test "regression transpose shape inference matches eval (2D)" {
  let g = make_graph("repro_transpose")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Transpose([]), "y")
  connect(x, y)
  set_inputs(g, [x])
  set_outputs(g, [y])
  set_node_value(x, @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3]))
  infer_shapes(g)
  let inferred = get_node_shape(y)[0]
  eval_graph(g)
  let actual = @ndarray.shape(get_node_value(y))
  match inferred {
    Some(s) => @test.assert_eq([3, 2], s)
    None => @test.assert_eq(true, false)
  }
  @test.assert_eq([3, 2], actual)
  let v = get_node_value(y)
  @test.assert_eq(1.0, @ndarray.get(v, [0, 0]))
  @test.assert_eq(4.0, @ndarray.get(v, [0, 1]))
}

///|
test "regression transpose shape inference honours permutation" {
  let g = make_graph("repro_transpose_perm")
  let x = make_node(g, Op::Zeros([2, 3, 4]), "x")
  let y = make_node(g, Op::Transpose([2, 0, 1]), "y")
  connect(x, y)
  set_outputs(g, [y])
  infer_shapes(g)
  let inferred = get_node_shape(y)[0]
  eval_graph(g)
  let actual = @ndarray.shape(get_node_value(y))
  match inferred {
    Some(s) => @test.assert_eq([4, 2, 3], s)
    None => @test.assert_eq(true, false)
  }
  @test.assert_eq([4, 2, 3], actual)
}

///|
test "regression eval reuses result when nothing changed" {
  let g = make_graph("repro_cache_hit")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Neg, "y")
  connect(x, y)
  set_inputs(g, [x])
  set_outputs(g, [y])
  set_node_value(x, _arr([1.0, 2.0]))
  eval_graph(g)
  @test.assert_eq(-1.0, @ndarray.get(get_node_value(y), [0]))
  // Nothing changed: a second eval must still yield the same value.
  eval_graph(g)
  @test.assert_eq(-1.0, @ndarray.get(get_node_value(y), [0]))
}

///|
test "regression eval recomputes after input update" {
  let g = make_graph("repro_stale")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Neg, "y")
  connect(x, y)
  set_inputs(g, [x])
  set_outputs(g, [y])
  set_node_value(x, _arr([1.0, 2.0]))
  eval_graph(g)
  @test.assert_eq(-1.0, @ndarray.get(get_node_value(y), [0]))
  // Update the input: downstream nodes must be invalidated and recomputed.
  set_node_value(x, _arr([5.0, 6.0]))
  eval_graph(g)
  @test.assert_eq(-5.0, @ndarray.get(get_node_value(y), [0]))
  @test.assert_eq(-6.0, @ndarray.get(get_node_value(y), [1]))
  let outs = eval_outputs(g)
  @test.assert_eq(-5.0, @ndarray.get(outs[0], [0]))
}

///|
test "regression eval recomputes deep chain and diamond" {
  let g = make_graph("repro_diamond")
  let x = make_node(g, Op::Var, "x")
  let a = make_node(g, Op::Add, "a")
  let b = make_node(g, Op::Mul, "b")
  let y = make_node(g, Op::Add, "y")
  // y = (x + x) + (x * x)
  connect(x, a)
  connect(x, a)
  connect(x, b)
  connect(x, b)
  connect(a, y)
  connect(b, y)
  set_inputs(g, [x])
  set_outputs(g, [y])
  set_node_value(x, _arr([2.0]))
  eval_graph(g)
  @test.assert_eq(8.0, @ndarray.get(get_node_value(y), [0]))
  set_node_value(x, _arr([3.0]))
  eval_graph(g)
  @test.assert_eq(15.0, @ndarray.get(get_node_value(y), [0]))
}

///|
test "regression long chain re-evaluates without stale values" {
  let g = make_graph("deep_chain")
  let x = make_node(g, Op::Var, "x")
  let mut cur = x
  let depth = 1000
  for i in 0..<depth {
    let n = make_node(g, Op::Neg, "n\{i}")
    connect(cur, n)
    cur = n
  }
  set_inputs(g, [x])
  set_outputs(g, [cur])
  set_node_value(x, _arr([2.0]))
  eval_graph(g)
  // 1000 negations cancel out.
  @test.assert_eq(2.0, @ndarray.get(get_node_value(cur), [0]))
  set_node_value(x, _arr([3.0]))
  eval_graph(g)
  @test.assert_eq(3.0, @ndarray.get(get_node_value(cur), [0]))
}

///|
test "regression repeated updates match closed form" {
  let g = make_graph("repeat_updates")
  let x = make_node(g, Op::Var, "x")
  let a = make_node(g, Op::Add, "a")
  let y = make_node(g, Op::Neg, "y")
  connect(x, a)
  connect(x, a)
  connect(a, y)
  set_inputs(g, [x])
  set_outputs(g, [y])
  for k in 1..<50 {
    let v = k.to_double()
    set_node_value(x, _arr([v]))
    let outs = eval_outputs(g)
    // y = -(x + x) = -2x
    @test.assert_eq(-2.0 * v, @ndarray.get(outs[0], [0]))
  }
}
