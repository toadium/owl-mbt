///|
/// Primal/AD classification edge cases (0.3.12): `arr_shape` on a scalar, and
/// `is_float` / `is_arr` / `adjref` / `reset_zero` when handed a forward-mode
/// node (`DF`) instead of a plain primal.

///|
test "arr_shape of a scalar is empty" {
  @test.assert_eq([], @algodiff.arr_shape(@algodiff.pack_flt(1.0)))
  let v = @algodiff.pack_arr(@ndarray.zeros([2, 3]))
  @test.assert_eq([3], @algodiff.arr_shape(v))
}

///|
test "classifiers see through forward nodes" {
  let seen_float = Ref(false)
  let seen_arr = Ref(false)
  let _ = @algodiff.diff(
    fn(v) {
      seen_float.val = @algodiff.is_float(v)
      seen_arr.val = @algodiff.is_arr(v)
      v
    },
    @algodiff.pack_flt(2.0),
  )
  @test.assert_eq(true, seen_float.val)
  // is_arr is faithfully ported from Owl and is true for scalars too.
  @test.assert_eq(true, seen_arr.val)
}

///|
test "adjref and reset_zero reject forward nodes" {
  let flags = Ref([false, false])
  let _ = @algodiff.diff(
    fn(v) {
      try @algodiff.adjref(v) |> ignore catch {
        _ => flags.val[0] = true
      }
      try @algodiff.reset_zero(v) |> ignore catch {
        _ => flags.val[1] = true
      }
      v
    },
    @algodiff.pack_flt(1.0),
  )
  @test.assert_eq([true, true], flags.val)
}

///|
test "copy_primal_ peels a forward node and stays detached" {
  let out = Ref(0.0)
  let _ = @algodiff.diff(
    v => {
      out.val = @algodiff.unpack_flt(@algodiff.copy_primal_(v))
      v
    },
    @algodiff.pack_flt(2.5),
  )
  @test.assert_eq(2.5, out.val)
}

///|
test "reverse nodes expose adjref, shape and copy_primal_" {
  let flags = Ref([false, false, false])
  let g = @algodiff.grad(
    x => {
      // `adjref` is legal on DR nodes (no raise) and starts at zero.
      flags.val[0] = @algodiff.unpack_flt(@algodiff.adjref(x).val) == 0.0
      flags.val[1] = @algodiff.is_arr(x)
      flags.val[2] = @algodiff.shape(@algodiff.copy_primal_(x)).length() == 0
      @algodiff.mul(x, x)
    },
    @algodiff.pack_flt(3.0),
  )
  @test.assert_eq(6.0, @algodiff.unpack_flt(g))
  @test.assert_eq([true, true, true], flags.val)
}

///|
test "shape of a reverse node is empty" {
  let s = Ref([])
  let _ = @algodiff.grad(
    fn(x) {
      s.val = @algodiff.shape(x)
      x
    },
    @algodiff.pack_flt(1.0),
  )
  @test.assert_eq([], s.val)
}
