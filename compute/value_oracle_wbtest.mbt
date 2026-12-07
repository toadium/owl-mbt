///|
/// Value-level oracle: verify that each op's eval maps to the intended
/// arithmetic, not merely that it returns *some* ndarray. This is the
/// value-side counterpart of `shape_oracle_wbtest.mbt`.

///|
fn _aud_assert_data(
  expected : Array[Double],
  got : @ndarray.Ndarray,
) -> Unit raise {
  @test.assert_eq(expected.length(), got.data.length())
  for i in 0..<expected.length() {
    if (expected[i] - got.data[i]).abs() > 1.0e-12 {
      fail(
        "value mismatch at \{i}: expected \{expected[i]}, got \{got.data[i]}",
      )
    }
  }
}

///|
test "oracle value: binary arithmetic and min/max" {
  let x = _arr([1.0, 2.0, 3.0])
  let y = _arr([4.0, 2.0, 1.0])
  _aud_assert_data([5.0, 4.0, 4.0], eval_node(Op::Add, [x, y]))
  _aud_assert_data([-3.0, 0.0, 2.0], eval_node(Op::Sub, [x, y]))
  _aud_assert_data([4.0, 4.0, 3.0], eval_node(Op::Mul, [x, y]))
  _aud_assert_data([0.25, 1.0, 3.0], eval_node(Op::Div, [x, y]))
  _aud_assert_data([1.0, 4.0, 3.0], eval_node(Op::Pow, [x, y]))
  _aud_assert_data([1.0, 2.0, 1.0], eval_node(Op::Min2, [x, y]))
  _aud_assert_data([4.0, 2.0, 3.0], eval_node(Op::Max2, [x, y]))
  _aud_assert_data([0.0, 1.0, 0.0], eval_node(Op::EltEqual, [x, y]))
  _aud_assert_data([1.0, 0.0, 1.0], eval_node(Op::EltNotEqual, [x, y]))
  _aud_assert_data([1.0, 0.0, 0.0], eval_node(Op::EltLess, [x, y]))
  _aud_assert_data([0.0, 0.0, 1.0], eval_node(Op::EltGreater, [x, y]))
  _aud_assert_data([1.0, 1.0, 0.0], eval_node(Op::EltLessEqual, [x, y]))
  _aud_assert_data([0.0, 1.0, 1.0], eval_node(Op::EltGreaterEqual, [x, y]))
  // Transcendental binary ops match the math library elementwise.
  let h = eval_node(Op::Hypot, [x, y])
  _aud_assert_data(
    [@math.hypot(1.0, 4.0), 2.0 * 2.0.sqrt(), @math.hypot(3.0, 1.0)],
    h,
  )
  let a = eval_node(Op::Atan2, [x, y])
  _aud_assert_data(
    [@math.atan2(1.0, 4.0), @math.atan2(2.0, 2.0), @math.atan2(3.0, 1.0)],
    a,
  )
}

///|
test "oracle value: unary ops" {
  let z = _arr([-2.0, -1.0, 0.0, 1.0, 4.0])
  _aud_assert_data([2.0, 1.0, 0.0, 1.0, 4.0], eval_node(Op::Abs, [z]))
  _aud_assert_data([2.0, 1.0, 0.0, -1.0, -4.0], eval_node(Op::Neg, [z]))
  _aud_assert_data([4.0, 1.0, 0.0, 1.0, 16.0], eval_node(Op::Sqr, [z]))
  _aud_assert_data([0.0, 0.0, 0.0, 1.0, 4.0], eval_node(Op::Relu, [z]))
  _aud_assert_data([-1.0, -1.0, 0.0, 1.0, 1.0], eval_node(Op::Signum, [z]))
  let pos = _arr([1.0, 4.0, 9.0])
  _aud_assert_data([1.0, 2.0, 3.0], eval_node(Op::Sqrt, [pos]))
  let frac = _arr([1.4, -1.4, 2.5])
  _aud_assert_data([1.0, -2.0, 2.0], eval_node(Op::Floor, [frac]))
  _aud_assert_data([2.0, -1.0, 3.0], eval_node(Op::Ceil, [frac]))
  _aud_assert_data([1.0, -1.0, 3.0], eval_node(Op::Round, [frac]))
  // exp/log are inverse on positive inputs.
  let e = eval_node(Op::Exp, [pos])
  _aud_assert_data([@math.exp(1.0), @math.exp(4.0), @math.exp(9.0)], e)
  let log_e = eval_node(Op::Log, [_arr([@math.exp(1.0), 1.0])])
  _aud_assert_data([1.0, 0.0], log_e)
  let s = eval_node(Op::Sigmoid, [_arr([0.0])])
  _aud_assert_data([0.5], s)
}

///|
test "oracle value: scalar ops keep Owl operand order" {
  let x = _arr([1.0, 2.0, 3.0])
  let s = _arr([2.0])
  // SubScalar: x - s; ScalarSub: s - x
  _aud_assert_data([-1.0, 0.0, 1.0], eval_node(Op::SubScalar, [x, s]))
  _aud_assert_data([1.0, 0.0, -1.0], eval_node(Op::ScalarSub, [x, s]))
  // DivScalar: x / s; ScalarDiv: s / x
  _aud_assert_data([0.5, 1.0, 1.5], eval_node(Op::DivScalar, [x, s]))
  _aud_assert_data([2.0, 1.0, 2.0 / 3.0], eval_node(Op::ScalarDiv, [x, s]))
  // PowScalar: x ** s; ScalarPow: s ** x
  _aud_assert_data([1.0, 4.0, 9.0], eval_node(Op::PowScalar, [x, s]))
  _aud_assert_data([2.0, 4.0, 8.0], eval_node(Op::ScalarPow, [x, s]))
  // Atan2 family: scalar first vs array first.
  let sa = eval_node(Op::ScalarAtan2, [x, s])
  _aud_assert_data(
    [@math.atan2(2.0, 1.0), @math.atan2(2.0, 2.0), @math.atan2(2.0, 3.0)],
    sa,
  )
  let as_ = eval_node(Op::Atan2Scalar, [x, s])
  _aud_assert_data(
    [@math.atan2(1.0, 2.0), @math.atan2(2.0, 2.0), @math.atan2(3.0, 2.0)],
    as_,
  )
}

///|
test "oracle value: clipping" {
  let x = _arr([-2.0, 0.0, 5.0])
  let lo = _arr([-1.0])
  let hi = _arr([3.0])
  _aud_assert_data([-1.0, 0.0, 3.0], eval_node(Op::ClipByValue, [x, lo, hi]))
  // L2 clip: [3,4] has norm 5, clipped to 2 -> [1.2, 1.6]
  let v = _arr([3.0, 4.0])
  let c = _arr([2.0])
  _aud_assert_data([1.2, 1.6], eval_node(Op::ClipByL2norm, [v, c]))
  // Under the limit the array is returned unchanged.
  let small = _arr([0.3, 0.4])
  _aud_assert_data([0.3, 0.4], eval_node(Op::ClipByL2norm, [small, c]))
}

///|
test "oracle shape: broadcast node shape matches evaluated value" {
  let g = make_graph("broadcast_shape")
  let x = make_node(g, op_var(), "x")
  let y = make_node(g, op_var(), "y")
  let z = make_node(g, op_add(), "z")
  connect(x, z)
  connect(y, z)
  set_inputs(g, [x, y])
  set_outputs(g, [z])
  set_node_value(x, @ndarray.of_array([1.0, 2.0], [2, 1]))
  set_node_value(y, @ndarray.of_array([10.0, 20.0, 30.0], [1, 3]))
  infer_shapes(g)
  match get_node_shape(z)[0] {
    Some(s) => @test.assert_eq([2, 3], s)
    None => fail("expected a broadcast shape")
  }
  eval_graph(g)
  let value = get_node_value(z)
  @test.assert_eq(@ndarray.shape(value), [2, 3])
  match get_node_shape(z)[0] {
    Some(s) => @test.assert_eq(@ndarray.shape(value), s)
    None => fail("expected a shape after eval")
  }
}
