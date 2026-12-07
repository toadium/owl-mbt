///|
/// Regression: `draw` used to hand its drawn index list to `get_slice`, whose
/// per-axis spec reads `[a; b]` as a *range* (and `[a; b; c]` as a strided
/// range). With `count > 1` the output therefore had an unrelated length and
/// the sampled rows were not the ones reported in `indices`. These tests pin
/// the contract: `shape[axis] == count`, sampling with replacement, and the
/// returned indices describing exactly which blocks were copied.
test "draw: axis 0 rows follow the returned indices" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0], [
    3, 3,
  ])
  let (drawn, indices) = @ndarray.draw(x, 6, axis=0)
  @test.assert_eq([6, 3], drawn.shape)
  @test.assert_eq(6, indices.length())
  for i in 0..<6 {
    let src = indices[i]
    @test.assert_eq(true, src >= 0 && src < 3)
    for c in 0..<3 {
      @test.assert_eq(x.data[src * 3 + c], drawn.data[i * 3 + c])
    }
  }
}

///|
/// Axis 1 samples columns (inner blocks of size 1), so every row keeps its own
/// values in the sampled order.
test "draw: axis 1 samples columns" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let (drawn, indices) = @ndarray.draw(x, 4, axis=1)
  @test.assert_eq([2, 4], drawn.shape)
  for r in 0..<2 {
    for i in 0..<4 {
      @test.assert_eq(x.data[r * 3 + indices[i]], drawn.data[r * 4 + i])
    }
  }
}

///|
/// A middle axis has several outer blocks and an inner block of length 2, which
/// is the layout that a flattened single-stride copy would get wrong.
test "draw: middle axis keeps outer and inner blocks" {
  let vals = Array::makei(12, fn(i) { (i + 1).to_double() })
  let x = @ndarray.of_array(vals, [2, 3, 2])
  let (drawn, indices) = @ndarray.draw(x, 5, axis=1)
  @test.assert_eq([2, 5, 2], drawn.shape)
  for o in 0..<2 {
    for i in 0..<5 {
      for k in 0..<2 {
        @test.assert_eq(
          x.data[(o * 3 + indices[i]) * 2 + k],
          drawn.data[(o * 5 + i) * 2 + k],
        )
      }
    }
  }
}

///|
/// `count == 0` yields an empty selection, and `count > dim` is legal
/// (sampling with replacement).
test "draw: empty and oversampled counts" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let (empty, idx0) = @ndarray.draw(x, 0, axis=0)
  @test.assert_eq([0, 2], empty.shape)
  @test.assert_eq(0, empty.data.length())
  @test.assert_eq(0, idx0.length())
  let (many, idx) = @ndarray.draw(x, 7, axis=0)
  @test.assert_eq([7, 2], many.shape)
  @test.assert_eq(7, idx.length())
  for i in 0..<7 {
    @test.assert_eq(true, idx[i] >= 0 && idx[i] < 2)
  }
  try @ndarray.draw(x, -1, axis=0) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "draw rejected negative count",
        content="draw rejected negative count",
      )
    _ => fail("expected InvalidArgument for negative count")
  } noraise {
    _ => fail("expected raise for negative count")
  }
}
