///|
/// Tests added by the 0.3.4 gap audit: shape rules vs. eval, Dot/SumReduce
/// payload semantics, scalar op operand order, graph robustness (cycles,
/// multi-output, intermediate overrides, manual invalidation, arity errors)
/// and constructor coverage.

///|
fn _aud_some(s : Array[Int32]) -> Array[Int32]? {
  Some(s)
}

///|
/// Infer the first output shape of `op` from the given input shapes.
fn _aud_shape(op : Op, inputs : Array[Array[Int32]?]) -> Array[Int32]? {
  let wrapped = Array::makei(inputs.length(), fn(i) { [inputs[i]] })
  infer_shape(op, wrapped)[0]
}

///|
fn _aud_raises_invalid(f : () -> Unit raise) -> Bool {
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
fn _aud_mat(d : Array[Double], r : Int32, c : Int32) -> @ndarray.Ndarray raise {
  @ndarray.of_array(d, [r, c])
}

///|
test "audit reshape resolves the -1 placeholder" {
  @test.assert_eq(
    _aud_some([6]),
    _aud_shape(Op::Reshape([-1]), [_aud_some([2, 3])]),
  )
  @test.assert_eq(
    _aud_some([2, 3]),
    _aud_shape(Op::Reshape([2, -1]), [_aud_some([2, 3])]),
  )
  @test.assert_eq(
    _aud_some([3, 2, 1]),
    _aud_shape(Op::Reshape([3, -1, 1]), [_aud_some([2, 3])]),
  )
  // Not divisible, two placeholders, unknown input: all unknown.
  @test.assert_eq(None, _aud_shape(Op::Reshape([4, -1]), [_aud_some([2, 3])]))
  @test.assert_eq(None, _aud_shape(Op::Reshape([-1, -1]), [_aud_some([2, 3])]))
  @test.assert_eq(None, _aud_shape(Op::Reshape([-1]), [None]))
  // Negative dims other than -1 are rejected.
  @test.assert_eq(None, _aud_shape(Op::Reshape([-2, 3]), [_aud_some([2, 3])]))
  // A concrete shape passes through untouched.
  @test.assert_eq(_aud_some([6]), _aud_shape(Op::Reshape([6]), [None]))

  // Eval resolves -1 and keeps the row-major data order.
  let m = _aud_mat([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], 2, 3)
  let flat = eval_node(Op::Reshape([-1]), [m])
  @test.assert_eq([6], @ndarray.shape(flat))
  @test.assert_eq(1.0, flat.data[0])
  @test.assert_eq(6.0, flat.data[5])
  let swapped = eval_node(Op::Reshape([3, 2]), [m])
  @test.assert_eq([3, 2], @ndarray.shape(swapped))
  @test.assert_eq(3.0, swapped.data[2])
  // A mis-sized reshape is rejected instead of silently keeping a buffer of
  // the wrong length.
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise { ignore(eval_node(Op::Reshape([5]), [m])) }),
  )
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise {
      ignore(eval_node(Op::Reshape([4, -1]), [m]))
    }),
  )
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise {
      ignore(eval_node(Op::Reshape([-1, -1]), [m]))
    }),
  )
}

///|
test "audit sum_reduce keeps rank and honours axes" {
  // Empty axis list: rank preserved, every dim becomes 1.
  @test.assert_eq(
    _aud_some([1, 1]),
    _aud_shape(Op::SumReduce([]), [_aud_some([2, 3])]),
  )
  @test.assert_eq(
    _aud_some([1, 3]),
    _aud_shape(Op::SumReduce([0]), [_aud_some([2, 3])]),
  )
  @test.assert_eq(
    _aud_some([2, 1]),
    _aud_shape(Op::SumReduce([1]), [_aud_some([2, 3])]),
  )
  @test.assert_eq(
    _aud_some([1, 1]),
    _aud_shape(Op::SumReduce([0, 1]), [_aud_some([2, 3])]),
  )
  @test.assert_eq(None, _aud_shape(Op::SumReduce([2]), [_aud_some([2, 3])]))
  @test.assert_eq(None, _aud_shape(Op::SumReduce([-1]), [_aud_some([2, 3])]))

  let x = _aud_mat([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], 2, 3)
  let r0 = eval_node(Op::SumReduce([0]), [x])
  @test.assert_eq([1, 3], @ndarray.shape(r0))
  @test.assert_eq(5.0, r0.data[0])
  @test.assert_eq(7.0, r0.data[1])
  @test.assert_eq(9.0, r0.data[2])
  let r1 = eval_node(Op::SumReduce([1]), [x])
  @test.assert_eq([2, 1], @ndarray.shape(r1))
  @test.assert_eq(6.0, r1.data[0])
  @test.assert_eq(15.0, r1.data[1])
  // Empty axes reduce everything but keep the rank (Owl's sum_reduce).
  let r2 = eval_node(Op::SumReduce([]), [x])
  @test.assert_eq([1, 1], @ndarray.shape(r2))
  @test.assert_eq(21.0, r2.data[0])
}

///|
test "audit broadcast shapes reject incompatible dims" {
  @test.assert_eq(
    None,
    _aud_shape(Op::Add, [_aud_some([2, 3]), _aud_some([4, 5])]),
  )
  @test.assert_eq(
    None,
    _aud_shape(Op::Mul, [_aud_some([2, 3]), _aud_some([3, 2])]),
  )
  @test.assert_eq(None, _aud_shape(Op::Div, [_aud_some([2]), _aud_some([3])]))
  // Compatible cases still work.
  @test.assert_eq(
    _aud_some([2, 3]),
    _aud_shape(Op::Add, [_aud_some([2, 1]), _aud_some([1, 3])]),
  )
  @test.assert_eq(
    _aud_some([2, 4]),
    _aud_shape(Op::Sub, [_aud_some([2, 4]), _aud_some([4])]),
  )
  let x = @ndarray.of_array([1.0, 2.0], [2, 1])
  let y = @ndarray.of_array([10.0, 20.0, 30.0], [1, 3])
  let z = eval_node(Op::Add, [x, y])
  @test.assert_eq([2, 3], @ndarray.shape(z))
  @test.assert_eq(11.0, z.data[0])
  @test.assert_eq(32.0, z.data[5])
  // Incompatible dims raise at eval time instead of producing garbage.
  let bad = _aud_mat([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], 2, 3)
  let bad2 = _aud_mat([1.0, 2.0, 3.0, 4.0], 2, 2)
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise { ignore(eval_node(Op::Add, [bad, bad2])) }),
  )
}

///|
test "audit FMA broadcasts all three operands" {
  @test.assert_eq(
    _aud_some([2, 3]),
    _aud_shape(Op::FMA, [
      _aud_some([2, 1]),
      _aud_some([1, 3]),
      _aud_some([2, 3]),
    ]),
  )
  @test.assert_eq(
    None,
    _aud_shape(Op::FMA, [
      _aud_some([2, 3]),
      _aud_some([4, 5]),
      _aud_some([2, 3]),
    ]),
  )
  @test.assert_eq(
    None,
    _aud_shape(Op::FMA, [
      _aud_some([2, 3]),
      _aud_some([2, 3]),
      _aud_some([4, 5]),
    ]),
  )
  // is_binary must not claim FMA: it has three inputs.
  @test.assert_eq(false, is_binary(Op::FMA))
  @test.assert_eq(true, is_binary(Op::Add))

  let a = @ndarray.of_array([1.0, 2.0], [2, 1])
  let b = @ndarray.of_array([10.0, 20.0], [1, 2])
  let c = @ndarray.zeros([2, 2])
  let r = eval_node(Op::FMA, [a, b, c])
  @test.assert_eq([2, 2], @ndarray.shape(r))
  @test.assert_eq(10.0, r.data[0])
  @test.assert_eq(40.0, r.data[3])
}

///|
test "audit rank-sensitive ops reject wrong ranks in shape and eval" {
  // Shape inference: None rather than a made-up shape.
  @test.assert_eq(None, _aud_shape(Op::RowNum, [_aud_some([3])]))
  @test.assert_eq(None, _aud_shape(Op::ColNum, [_aud_some([2, 3, 4])]))
  @test.assert_eq(_aud_some([1]), _aud_shape(Op::RowNum, [_aud_some([2, 3])]))
  @test.assert_eq(None, _aud_shape(Op::Trace, [_aud_some([2, 3, 4])]))
  @test.assert_eq(None, _aud_shape(Op::Inv, [_aud_some([2, 3])]))
  @test.assert_eq(None, _aud_shape(Op::Inv, [_aud_some([3])]))
  @test.assert_eq(_aud_some([3, 3]), _aud_shape(Op::Inv, [_aud_some([3, 3])]))

  let v = _arr([1.0, 2.0, 3.0])
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise { ignore(eval_node(Op::Trace, [v])) }),
  )
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise { ignore(eval_node(Op::Inv, [v])) }),
  )
  let rect = _aud_mat([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], 2, 3)
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise { ignore(eval_node(Op::Inv, [rect])) }),
  )
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise { ignore(eval_node(Op::RowNum, [v])) }),
  )
  // Pooling / convolution on a wrong rank: clean error, no panic.
  let cube = @ndarray.zeros([2, 3, 4])
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise {
      ignore(
        eval_node(Op::MaxPool2d(@core.Padding::Valid, [2, 2], [1, 1]), [cube]),
      )
    }),
  )
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise {
      ignore(eval_node(Op::Conv2d(@core.Padding::Valid, [1, 1]), [cube, cube]))
    }),
  )
}

///|
test "audit dot honours transa/transb and reports exact shapes" {
  // 1D x 1D -> [1] (matches @ndarray.dot), 1D x 2D -> [n], 2D x 1D -> [m].
  @test.assert_eq(
    _aud_some([1]),
    _aud_shape(Op::Dot(false, false), [_aud_some([3]), _aud_some([3])]),
  )
  @test.assert_eq(
    _aud_some([4]),
    _aud_shape(Op::Dot(false, false), [_aud_some([3]), _aud_some([3, 4])]),
  )
  @test.assert_eq(
    _aud_some([2]),
    _aud_shape(Op::Dot(false, false), [_aud_some([2, 3]), _aud_some([3])]),
  )
  @test.assert_eq(
    None,
    _aud_shape(Op::Dot(false, false), [_aud_some([2, 3]), _aud_some([4, 5])]),
  )
  // transa / transb transpose the corresponding operand first.
  @test.assert_eq(
    _aud_some([3, 4]),
    _aud_shape(Op::Dot(true, false), [_aud_some([2, 3]), _aud_some([2, 4])]),
  )
  @test.assert_eq(
    _aud_some([2, 4]),
    _aud_shape(Op::Dot(false, true), [_aud_some([2, 3]), _aud_some([4, 3])]),
  )
  @test.assert_eq(
    _aud_some([3, 3]),
    _aud_shape(Op::Dot(true, true), [_aud_some([2, 3]), _aud_some([3, 2])]),
  )
  // Both transposed but inner dims still mismatch: unknown, not a bogus shape.
  @test.assert_eq(
    None,
    _aud_shape(Op::Dot(true, true), [_aud_some([2, 3]), _aud_some([2, 3])]),
  )

  let a = _aud_mat([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], 2, 3)
  let b = _aud_mat([1.0, 0.0, 0.0, 1.0, 1.0, 1.0], 3, 2)
  let plain = eval_node(Op::Dot(false, false), [a, b])
  @test.assert_eq([2, 2], @ndarray.shape(plain))
  @test.assert_eq(4.0, plain.data[0])
  @test.assert_eq(5.0, plain.data[1])
  @test.assert_eq(10.0, plain.data[2])
  @test.assert_eq(11.0, plain.data[3])
  // transa: a^T [3,2] times a [2,3] -> [3,3]
  let ta = eval_node(Op::Dot(true, false), [a, a])
  @test.assert_eq([3, 3], @ndarray.shape(ta))
  // (a^T * a)_00 = 1*1 + 4*4 = 17
  @test.assert_eq(17.0, ta.data[0])
  // transb: a [2,3] times c^T where c is [4,3] -> [2,4]
  let c = _aud_mat(
    [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0],
    4,
    3,
  )
  let tb = eval_node(Op::Dot(false, true), [a, c])
  @test.assert_eq([2, 4], @ndarray.shape(tb))
  // row0 = [1, 2, 3, 6]; row1 = [4, 5, 6, 15]
  @test.assert_eq(1.0, tb.data[0])
  @test.assert_eq(6.0, tb.data[3])
  @test.assert_eq(15.0, tb.data[7])
  // A genuine inner-dimension mismatch raises at eval time.
  let mismatched = _aud_mat([1.0, 2.0, 3.0, 4.0], 2, 2)
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise {
      ignore(eval_node(Op::Dot(false, false), [a, mismatched]))
    }),
  )
}

///|
test "audit transpose of a rank-0 array" {
  let s = @ndarray.from_data([], [3.5])
  let t = eval_node(Op::Transpose([]), [s])
  @test.assert_eq(0, @ndarray.shape(t).length())
  @test.assert_eq(3.5, t.data[0])
  @test.assert_eq(_aud_some([]), _aud_shape(Op::Transpose([]), [_aud_some([])]))
  // Invalid permutations are reported as unknown, not as a bogus shape.
  @test.assert_eq(None, _aud_shape(Op::Transpose([1, 0]), [_aud_some([2])]))
  @test.assert_eq(None, _aud_shape(Op::Transpose([0, 0]), [_aud_some([2, 3])]))
  @test.assert_eq(None, _aud_shape(Op::Transpose([0, 2]), [_aud_some([2, 3])]))
}

///|
fn _aud_invalid_message(f : () -> Unit raise) -> String {
  try {
    f()
    ""
  } catch {
    @core.OwlError::InvalidArgument(m) => m
    _ => ""
  } noraise {
    _ => ""
  }
}

///|
test "audit graph detects dependency cycles" {
  let g = make_graph("cycle")
  let a = make_node(g, Op::Add, "a")
  let b = make_node(g, Op::Add, "b")
  connect(a, b)
  connect(b, a)
  set_outputs(g, [b])
  @test.assert_eq(true, has_cycle(g))
  // Assert the message, not merely "some InvalidArgument": a cycle would also
  // surface as a missing-input error, which would let the cycle guard rot.
  let msg = _aud_invalid_message(fn() raise { eval_graph(g) })
  @test.assert_eq(true, msg.contains("cycle"))

  let ok = make_graph("acyclic")
  let x = make_node(ok, Op::Var, "x")
  let y = make_node(ok, Op::Neg, "y")
  connect(x, y)
  set_outputs(ok, [y])
  @test.assert_eq(false, has_cycle(ok))
}

///|
test "audit graph evaluates multiple outputs" {
  let g = make_graph("multi_out")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Neg, "y")
  let z = make_node(g, Op::Sqr, "z")
  connect(x, y)
  connect(y, z)
  set_inputs(g, [x])
  set_outputs(g, [y, z])
  set_node_value(x, _arr([2.0, 3.0]))
  eval_graph(g)
  let outs = eval_outputs(g)
  @test.assert_eq(2, outs.length())
  @test.assert_eq(-2.0, outs[0].data[0])
  @test.assert_eq(9.0, outs[1].data[1])
}

///|
test "audit overriding an intermediate value invalidates downstream only" {
  let g = make_graph("override")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Neg, "y")
  let z = make_node(g, Op::Neg, "z")
  connect(x, y)
  connect(y, z)
  set_outputs(g, [z])
  set_node_value(x, _arr([1.0]))
  eval_graph(g)
  @test.assert_eq(-1.0, get_node_value(y).data[0])
  @test.assert_eq(1.0, get_node_value(z).data[0])
  // Override y: z must be recomputed, x must stay valid.
  set_node_value(y, _arr([10.0]))
  @test.assert_eq(true, is_valid(x))
  @test.assert_eq(true, is_valid(y))
  @test.assert_eq(false, is_valid(z))
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise { ignore(get_node_value(z)) }),
  )
  eval_graph(g)
  @test.assert_eq(-10.0, get_node_value(z).data[0])
  @test.assert_eq(1.0, get_node_value(x).data[0])
}

///|
test "audit manual invalidate only touches descendants" {
  let g = make_graph("manual_invalidate")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Neg, "y")
  let z = make_node(g, Op::Sqr, "z")
  connect(x, y)
  connect(y, z)
  set_outputs(g, [z])
  set_node_value(x, _arr([3.0]))
  eval_graph(g)
  @test.assert_eq(9.0, get_node_value(z).data[0])
  invalidate(y)
  @test.assert_eq(true, is_valid(x))
  // The node itself is not invalidated, only its descendants.
  @test.assert_eq(true, is_valid(y))
  @test.assert_eq(false, is_valid(z))
  eval_graph(g)
  @test.assert_eq(9.0, get_node_value(z).data[0])
}

///|
test "audit under-wired binary node raises instead of panicking" {
  let g = make_graph("under_wired")
  let x = make_node(g, Op::Var, "x")
  let y = make_node(g, Op::Add, "y")
  connect(x, y)
  set_outputs(g, [y])
  set_node_value(x, _arr([1.0]))
  @test.assert_eq(true, _aud_raises_invalid(fn() raise { eval_graph(g) }))
  // The same holds when calling eval_node directly.
  @test.assert_eq(
    true,
    _aud_raises_invalid(fn() raise { ignore(eval_node(Op::Add, [_arr([1.0])])) }),
  )
}

///|
test "audit constructors are usable and match their op" {
  @test.assert_eq("Zeros", op_to_str(op_zeros([2, 2])))
  @test.assert_eq("Ones", op_to_str(op_ones([3])))
  @test.assert_eq("Add", op_to_str(op_add()))
  @test.assert_eq("Mul", op_to_str(op_mul()))
  @test.assert_eq("Var", op_to_str(op_var()))
  @test.assert_eq("Const", op_to_str(op_const()))
  @test.assert_eq("Abs", op_to_str(op_abs()))
  @test.assert_eq("Neg", op_to_str(op_neg()))
  @test.assert_eq("Exp", op_to_str(op_exp()))
  @test.assert_eq("Log", op_to_str(op_log()))
  @test.assert_eq("Sqr", op_to_str(op_sqr()))
  @test.assert_eq("Reshape", op_to_str(op_reshape([4])))
  @test.assert_eq("Transpose", op_to_str(op_transpose()))
  @test.assert_eq("Transpose", op_to_str(op_transpose_axis([1, 0])))
  @test.assert_eq("Dot", op_to_str(op_dot()))
  @test.assert_eq("Sum", op_to_str(op_sum()))
  @test.assert_eq("Copy", op_to_str(op_copy()))

  @test.assert_eq(_aud_some([2, 2]), _aud_shape(op_zeros([2, 2]), []))
  // op_transpose is the default (reverse) permutation.
  @test.assert_eq(_aud_some([4]), _aud_shape(op_transpose(), [_aud_some([4])]))
  // op_dot is untransposed: 2x3 by 3x4 -> 2x4.
  @test.assert_eq(
    _aud_some([2, 4]),
    _aud_shape(op_dot(), [_aud_some([2, 3]), _aud_some([3, 4])]),
  )
  @test.assert_eq(true, is_unary(op_abs()))
  @test.assert_eq(false, is_unary(op_add()))
}
