///|
/// 0.3.31 regression suite (AD part): axis propagation through the gradient.
///
/// - `algodiff.transpose` could not express an axis permutation, and its
///   adjoint has to apply the inverse permutation (not the same one).
/// - `algodiff.concatenate(axis=-1)` panicked natively in the adjoint because
///   the raw axis reached `shape[-1]`.
/// - `algodiff.concatenate` dispatched on the first element, so a constant
///   array in front of a variable returned a plain `Arr` and dropped the graph.
test "ad: transpose differentiates a non-self-inverse permutation" {
  // x: [2, 3, 4]; perm [1, 2, 0] -> y: [3, 4, 2]; gx[a, b, c] = gy[b, c, a].
  let x = @algodiff.make_reverse(
    @algodiff.pack_arr(@ndarray.zeros([2, 3, 4])),
    @algodiff.tag(),
  )
  let y = @algodiff.transpose(x, axis=[1, 2, 0])
  assert_eq(3, @algodiff.shape(y).length())
  assert_eq(3, @algodiff.shape(y)[0].to_int())
  assert_eq(4, @algodiff.shape(y)[1].to_int())
  assert_eq(2, @algodiff.shape(y)[2].to_int())
  let gy = @ndarray.zeros([3, 4, 2])
  for i in 0..<24 {
    gy.data[i] = (i + 1).to_double()
  }
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(@algodiff.pack_arr(gy), y)
  let gx = @algodiff.unpack_arr(@algodiff.adjval(x))
  assert_eq(2, gx.shape[0].to_int())
  assert_eq(3, gx.shape[1].to_int())
  assert_eq(4, gx.shape[2].to_int())
  // gy[2, 3, 1] has flat index ((2*4 + 3)*2 + 1) = 23 -> value 24.
  assert_eq(24.0, @ndarray.get(gx, [1, 2, 3]))
  assert_eq(1.0, @ndarray.get(gx, [0, 0, 0]))
  assert_eq(3.0, @ndarray.get(gx, [0, 0, 1]))
}

///|
test "ad: default transpose adjoint stays self-inverse" {
  let x = @algodiff.make_reverse(
    @algodiff.pack_arr(@ndarray.zeros([2, 3])),
    @algodiff.tag(),
  )
  let y = @algodiff.transpose(x)
  assert_eq(3, @algodiff.shape(y)[0].to_int())
  assert_eq(2, @algodiff.shape(y)[1].to_int())
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(
    @algodiff.pack_arr(
      @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [3, 2]),
    ),
    y,
  )
  let gx = @algodiff.unpack_arr(@algodiff.adjval(x))
  assert_eq(1.0, @ndarray.get(gx, [0, 0]))
  assert_eq(2.0, @ndarray.get(gx, [1, 0]))
}

///|
test "ad: concatenate with a negative axis splits the adjoint" {
  let a = @algodiff.make_reverse(
    @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])),
    @algodiff.tag(),
  )
  let b = @algodiff.make_reverse(
    @algodiff.pack_arr(@ndarray.of_array([5.0, 6.0], [2, 1])),
    @algodiff.tag(),
  )
  let y = @algodiff.concatenate([a, b], axis=-1)
  assert_eq(2, @algodiff.shape(y)[0].to_int())
  assert_eq(3, @algodiff.shape(y)[1].to_int())
  let py = @algodiff.unpack_arr(@algodiff.primal_(y))
  assert_eq(5.0, @ndarray.get(py, [0, 2]))
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(@algodiff.pack_arr(@ndarray.ones([2, 3])), y)
  let ga = @algodiff.unpack_arr(@algodiff.adjval(a))
  let gb = @algodiff.unpack_arr(@algodiff.adjval(b))
  assert_eq(2, ga.shape[1].to_int())
  assert_eq(1, gb.shape[1].to_int())
  assert_eq(1.0, @ndarray.get(ga, [0, 0]))
  assert_eq(1.0, @ndarray.get(ga, [1, 1]))
  assert_eq(1.0, @ndarray.get(gb, [0, 0]))
}

///|
test "ad: concatenate keeps the graph when a constant comes first" {
  let constant = @algodiff.pack_arr(@ndarray.zeros([1, 2]))
  let v = @algodiff.make_reverse(
    @algodiff.pack_arr(@ndarray.of_array([3.0, 4.0], [1, 2])),
    @algodiff.tag(),
  )
  let y = @algodiff.concatenate([constant, v], axis=0)
  assert_eq(2, @algodiff.shape(y)[0].to_int())
  assert_eq(2, @algodiff.shape(y)[1].to_int())
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(@algodiff.pack_arr(@ndarray.ones([2, 2])), y)
  let gv = @algodiff.unpack_arr(@algodiff.adjval(v))
  assert_eq(1.0, @ndarray.get(gv, [0, 0]))
  assert_eq(1.0, @ndarray.get(gv, [0, 1]))
}

///|
test "ad: concatenate of forward nodes keeps constant tangents at zero" {
  let x = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0], [1, 2]))
  let fwd = @algodiff.make_forward(
    x,
    @algodiff.pack_arr(@ndarray.ones([1, 2])),
    @algodiff.tag(),
  )
  let constant = @algodiff.pack_arr(@ndarray.zeros([1, 2]))
  let y = @algodiff.concatenate([constant, fwd], axis=1)
  assert_eq(4, @algodiff.shape(y)[1].to_int())
  let ty = @algodiff.unpack_arr(@algodiff.tangent(y))
  assert_eq(0.0, @ndarray.get(ty, [0, 0]))
  assert_eq(0.0, @ndarray.get(ty, [0, 1]))
  assert_eq(1.0, @ndarray.get(ty, [0, 2]))
  assert_eq(1.0, @ndarray.get(ty, [0, 3]))
}
