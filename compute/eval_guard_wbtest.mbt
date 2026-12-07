///|
/// White-box eval guards (0.3.13): `eval_node` must reject malformed
/// Draw/ColNum/Row/Rows/Reshape inputs instead of computing a wrong result,
/// and `get_node_value` must reject an unassigned node.

///|
fn _eg_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
fn _eg_arr(d : Array[Double], s : Array[Int32]) -> @ndarray.Ndarray raise {
  @ndarray.of_array(d, s)
}

///|
test "eval Draw requires a positive count" {
  let x = _eg_arr([1.0, 2.0], [2])
  @test.assert_eq(
    true,
    _eg_raises(fn() raise { eval_node(Op::Draw(0, 0), [x]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _eg_raises(fn() raise { eval_node(Op::Draw(0, -1), [x]) |> ignore }),
  )
}

///|
test "eval ColNum requires 2D input" {
  let v = _eg_arr([1.0, 2.0], [2])
  @test.assert_eq(
    true,
    _eg_raises(fn() raise { eval_node(Op::ColNum, [v]) |> ignore }),
  )
  let m = _eg_arr([1.0, 2.0, 3.0, 4.0], [2, 2])
  @test.assert_eq(2.0, eval_node(Op::ColNum, [m]).data[0])
}

///|
test "eval Row rejects rank > 2" {
  let cube = @ndarray.zeros([2, 2, 2])
  @test.assert_eq(
    true,
    _eg_raises(fn() raise { eval_node(Op::Row, [cube]) |> ignore }),
  )
  // 1D is treated as a single row.
  let v = _eg_arr([1.0, 2.0], [2])
  let r = eval_node(Op::Row, [v])
  @test.assert_eq([1, 2], r.shape)
}

///|
test "eval Row rejects a 2-D input with zero rows" {
  let empty = @ndarray.zeros([0, 2])
  // Row used to read row 0 of an empty buffer (panic); it must raise instead.
  @test.assert_eq(
    true,
    _eg_raises(fn() raise { eval_node(Op::Row, [empty]) |> ignore }),
  )
  // Shape inference must not claim the impossible `[1, 2]` either.
  @test.assert_eq([None], infer_shape(Op::Row, [[Some([0, 2])]]))
  @test.assert_eq([Some([1, 2])], infer_shape(Op::Row, [[Some([3, 2])]]))
}

///|
test "eval Rows requires 2D input" {
  let v = _eg_arr([1.0, 2.0], [2])
  @test.assert_eq(
    true,
    _eg_raises(fn() raise { eval_node(Op::Rows([0]), [v]) |> ignore }),
  )
  let m = _eg_arr([1.0, 2.0, 3.0, 4.0], [2, 2])
  @test.assert_eq([1, 2], eval_node(Op::Rows([1]), [m]).shape)
}

///|
test "eval Reshape rejects negative dimensions" {
  let v = _eg_arr([1.0, 2.0, 3.0], [3])
  @test.assert_eq(
    true,
    _eg_raises(fn() raise { eval_node(Op::Reshape([-2]), [v]) |> ignore }),
  )
  // A single -1 is still resolved from the element count.
  @test.assert_eq([3, 1], eval_node(Op::Reshape([-1, 1]), [v]).shape)
}

///|
test "get_node_value rejects an unassigned node" {
  let g = make_graph("guard")
  let n = make_node(g, Op::Var, "v")
  @test.assert_eq(false, is_assigned(n))
  @test.assert_eq(true, _eg_raises(fn() raise { get_node_value(n) |> ignore }))
}
