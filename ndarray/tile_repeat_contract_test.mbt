///|
/// 0.3.32 regression suite: `tile` / `repeat` 的零与负 reps 契约。
///
/// 两个函数的拷贝循环都无条件先执行一次。`repeat(x, [0])` 因此在
/// `out_idx[i] / reps[i]` 上整数除零（native 直接 STATUS_INTEGER_DIVIDE_BY_ZERO，
/// try/catch 接不住），`tile(zeros([0,3]), [2,1])` 则在 `% x.shape[i]` 与
/// `data[0]` 上越界。负 reps 会让 `_numel_shape` 返回负数并传给
/// `FixedArray::make`。
test "repeat and tile accept zero reps and empty sources" {
  let base = @ndarray.of_array([1.0, 2.0], [2])
  let r = @ndarray.repeat(base, [0])
  @test.assert_eq(1, r.shape.length())
  @test.assert_eq(0, r.shape[0])
  @test.assert_eq(0, r.data.length())
  let t = @ndarray.tile(base, [0])
  @test.assert_eq(0, t.shape[0])
  @test.assert_eq(0, t.data.length())
  // An empty source dimension is the same zero-length situation.
  let empty = @ndarray.zeros([0, 3])
  let te = @ndarray.tile(empty, [2, 1])
  @test.assert_eq(2, te.shape.length())
  @test.assert_eq(0, te.shape[0])
  @test.assert_eq(3, te.shape[1])
  @test.assert_eq(0, te.data.length())
  let re = @ndarray.repeat(@ndarray.zeros([0]), [3])
  @test.assert_eq(0, re.shape[0])
  // A zero rep on a single axis of a 2-D array.
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let t2 = @ndarray.tile(x, [0, 2])
  @test.assert_eq(0, t2.shape[0])
  @test.assert_eq(4, t2.shape[1])
  let r2 = @ndarray.repeat(x, [0, 2])
  @test.assert_eq(0, r2.shape[0])
  @test.assert_eq(4, r2.shape[1])
}

///|
test "repeat and tile reject negative reps" {
  let x = @ndarray.of_array([1.0, 2.0], [2])
  try ignore(@ndarray.tile(x, [-1])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("tile rejected -1", content="tile rejected -1")
    _ => fail("expected InvalidArgument for tile reps -1")
  } noraise {
    _ => fail("expected raise for tile reps -1")
  }
  try ignore(@ndarray.repeat(x, [-2])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("repeat rejected -2", content="repeat rejected -2")
    _ => fail("expected InvalidArgument for repeat reps -2")
  } noraise {
    _ => fail("expected raise for repeat reps -2")
  }
  // Rank mismatch still rejected.
  try ignore(@ndarray.tile(x, [1, 1])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "tile rejected rank mismatch",
        content="tile rejected rank mismatch",
      )
    _ => fail("expected InvalidArgument for tile rank mismatch")
  } noraise {
    _ => fail("expected raise for tile rank mismatch")
  }
}

///|
test "tile blocks and repeat duplicates keep their semantics" {
  let x = @ndarray.of_array([1.0, 2.0], [2])
  let t = @ndarray.tile(x, [2])
  @test.assert_eq(1.0, t.data[0])
  @test.assert_eq(2.0, t.data[1])
  @test.assert_eq(1.0, t.data[2])
  @test.assert_eq(2.0, t.data[3])
  let r = @ndarray.repeat(x, [2])
  @test.assert_eq(1.0, r.data[0])
  @test.assert_eq(1.0, r.data[1])
  @test.assert_eq(2.0, r.data[2])
  @test.assert_eq(2.0, r.data[3])
  // 2-D: tile repeats the whole block, repeat duplicates each element.
  let m = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let tm = @ndarray.tile(m, [2, 2])
  @test.assert_eq(4, tm.shape[0])
  @test.assert_eq(4, tm.shape[1])
  @test.assert_eq(1.0, @ndarray.get(tm, [0, 2]))
  @test.assert_eq(1.0, @ndarray.get(tm, [2, 0]))
  @test.assert_eq(4.0, @ndarray.get(tm, [3, 3]))
  let rm = @ndarray.repeat(m, [2, 2])
  @test.assert_eq(1.0, @ndarray.get(rm, [1, 1]))
  @test.assert_eq(2.0, @ndarray.get(rm, [0, 3]))
  @test.assert_eq(3.0, @ndarray.get(rm, [2, 0]))
  @test.assert_eq(4.0, @ndarray.get(rm, [3, 3]))
}

///|
test "tile and repeat of a rank-0 array" {
  let s = @ndarray.create([], 2.0)
  let t = @ndarray.tile(s, [])
  @test.assert_eq(0, t.shape.length())
  @test.assert_eq(1, t.data.length())
  @test.assert_eq(2.0, t.data[0])
  let r = @ndarray.repeat(s, [])
  @test.assert_eq(0, r.shape.length())
  @test.assert_eq(1, r.data.length())
  @test.assert_eq(2.0, r.data[0])
}
