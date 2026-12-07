///|
/// White-box neuron pieces (0.3.13): type wrappers, `mkpri` / `mkadj` for
/// bias-free linear layers, dropout inference with a scalar input, and the
/// `_min_scalar` fallback used when the value is still an AD node.

///|
test "neuron type wrappers expose the underlying state" {
  let inp = input_create([3])
  @test.assert_eq([3], inp.in_shape.val)
  let n = neuron_input(inp)
  @test.assert_eq([3], get_in_shape(n))
  @test.assert_eq([3], get_out_shape(n))
  let lin = neuron_linear(linear_create(4, InitTyp::Standard))
  @test.assert_eq([4], get_out_shape(lin))
}

///|
test "mkpri and mkadj handle bias-free layers" {
  let n = LinearNoBias(linear_nobias_create(2, InitTyp::Standard))
  let pri = mkpri(n)
  @test.assert_eq(1, pri.length())
  let adj = mkadj(n)
  @test.assert_eq(1, adj.length())
  // A bias-free layer exposes exactly one parameter block.
  @test.assert_eq(1, mkpar(n).length())
}

///|
test "dropout passes a scalar through in training mode" {
  let s = @algodiff.pack_flt(2.5)
  let out = run_neuron([s], Dropout(dropout_create(0.5)), train=true)
  @test.assert_eq(2.5, @algodiff.unpack_flt(out))
  let arr = @algodiff.pack_arr(@ndarray.ones([2]))
  let out2 = run_neuron([arr], Dropout(dropout_create(0.5)), train=false)
  @test.assert_eq([2], @algodiff.unpack_arr(out2).shape)
  // Scalar input in inference mode takes the `else` arm directly.
  let out3 = run_neuron([s], Dropout(dropout_create(0.5)), train=false)
  @test.assert_eq(2.5, @algodiff.unpack_flt(out3))
}

///|
test "_min_scalar keeps AD nodes differentiable" {
  let x = @algodiff.pack_flt(3.0)
  let (p, t) = @algodiff.diff_prime(v => _min_scalar(v, 6.0), x)
  @test.assert_eq(3.0, @algodiff.unpack_flt(p))
  @test.assert_eq(1.0, @algodiff.unpack_flt(t))
  let (p2, t2) = @algodiff.diff_prime(
    v => _min_scalar(v, 6.0),
    @algodiff.pack_flt(9.0),
  )
  @test.assert_eq(6.0, @algodiff.unpack_flt(p2))
  @test.assert_eq(0.0, @algodiff.unpack_flt(t2))
}

///|
test "_min_scalar truncates arrays elementwise" {
  let a = @algodiff.pack_arr(@ndarray.of_array([1.0, 9.0], [2]))
  let r = _min_scalar(a, 6.0)
  let d = @algodiff.unpack_arr(r).data
  @test.assert_eq(1.0, d[0])
  @test.assert_eq(6.0, d[1])
}
