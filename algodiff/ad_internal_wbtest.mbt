///|
/// White-box algodiff internals (0.3.13): list helpers, slice-adjoint
/// fallbacks, nested forward/reverse mixing, and graph traversal with primal
/// leaves.

///|
test "_prepend2 keeps existing elements" {
  @test.assert_eq([1, 2, 3], _prepend2(1, 2, [3]))
  @test.assert_eq([1, 2], _prepend2(1, 2, []))
}

///|
test "set_slice returns scalar adjoints unchanged" {
  let v = pack_flt(3.0)
  let out = set_slice([], [], v, [2])
  @test.assert_eq(3.0, unpack_flt(out))
}

///|
test "relu_mask peels forward nodes" {
  let node = make_forward(pack_flt(2.0), pack_flt(1.0), tag())
  @test.assert_eq(1.0, unpack_flt(relu_mask(node)))
  let neg = make_forward(pack_flt(-2.0), pack_flt(1.0), tag())
  @test.assert_eq(0.0, unpack_flt(relu_mask(neg)))
}

///|
test "set_slice passes non-primal adjoints through" {
  let node = make_forward(pack_flt(4.0), pack_flt(1.0), tag())
  let out = set_slice([], [], node, [2])
  @test.assert_eq(4.0, unpack_flt(out))
}

///|
test "relu_mask peels reverse nodes too" {
  let g = grad(
    x => {
      // `mul` builds a reverse node, so the mask is taken over its primal.
      ignore(relu_mask(mul(x, pack_flt(2.0))))
      x
    },
    pack_flt(0.5),
  )
  @test.assert_eq(1.0, unpack_flt(g))
  let neg = grad(
    x => {
      ignore(relu_mask(mul(x, pack_flt(-2.0))))
      x
    },
    pack_flt(0.5),
  )
  @test.assert_eq(1.0, unpack_flt(neg))
}

///|
test "concatenate rejects mixed tails in the forward branch" {
  let a = pack_arr(@ndarray.of_array([1.0, 2.0], [2]))
  let fwd = make_forward(a, a, tag())
  let raised = try {
    ignore(concatenate([fwd, pack_flt(1.0)]))
    false
  } catch {
    _ => true
  }
  @test.assert_eq(true, raised)
}

///|
test "forward op with a newer tag than a reverse node keeps forward mode" {
  let seen = Ref(0.0)
  let g = grad(
    x => {
      // Created inside the reverse pass, so its tag is newer than `x`'s.
      let (p, _) = diff_prime(v => add(v, x), pack_flt(1.0))
      seen.val = unpack_flt(p)
      sqr(x)
    },
    pack_flt(3.0),
  )
  @test.assert_eq(6.0, unpack_flt(g))
  @test.assert_eq(4.0, seen.val)
}

///|
test "reverse traversal skips primal leaves" {
  let g = grad(x => add(x, pack_flt(2.0)), pack_flt(1.0))
  @test.assert_eq(1.0, unpack_flt(g))
  // Nested: the same graph is traversed again after a reset.
  let g2 = grad(x => mul(add(x, pack_flt(2.0)), pack_flt(3.0)), pack_flt(1.0))
  @test.assert_eq(3.0, unpack_flt(g2))
}
