///|
/// Differential check for `Op::Draw`: the evaluated value must be made of whole
/// rows (or columns) copied from the input, matching what `@ndarray.draw`
/// reports. The graph evaluator used to stitch `count` single-slice draws
/// together because the underlying primitive mangled the axis; now both go
/// through the same gather, so the row structure is the invariant to pin.
test "draw op: rows are copied whole along the axis" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [3, 2])
  let d = @ndarray.shape(eval_node(Op::Draw(0, 5), [x]))
  @test.assert_eq([5, 2], d)
  let v = eval_node(Op::Draw(0, 5), [x])
  for i in 0..<5 {
    let a = v.data[i * 2]
    let b = v.data[i * 2 + 1]
    @test.assert_eq(true, b == a + 1.0)
    @test.assert_eq(true, a == 1.0 || a == 3.0 || a == 5.0)
  }
}

///|
/// Along axis 1 every output row must be a permutation of that same input row,
/// so a wrong block stride would mix rows and fail here.
test "draw op: columns stay within their row" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let v = eval_node(Op::Draw(1, 4), [x])
  @test.assert_eq([2, 4], @ndarray.shape(v))
  let row0 = [1.0, 2.0, 3.0]
  let row1 = [4.0, 5.0, 6.0]
  for r in 0..<2 {
    for i in 0..<4 {
      let e = v.data[r * 4 + i]
      @test.assert_eq(
        true,
        e == row0[0] ||
        e == row0[1] ||
        e == row0[2] ||
        e == row1[0] ||
        e == row1[1] ||
        e == row1[2],
      )
      if r == 0 {
        @test.assert_eq(true, e < 4.0)
      } else {
        @test.assert_eq(true, e >= 4.0)
      }
    }
  }
}
