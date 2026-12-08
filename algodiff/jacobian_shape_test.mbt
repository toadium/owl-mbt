///|
/// Non-square jacobians (0.3.14): `jacobian` must return `[m, n]`
/// (outputs x inputs) like Owl, not the transposed shape. The old code
/// stacked JVPs/JTVPs without fixing the orientation, so every non-square
/// jacobian came back as `[n, m]` (data happened to be `J^T`).

///|
fn _js_close(label : String, expected : Double, got : Double) -> Unit raise {
  // hessian is a central difference of the gradient (0.3.35), so its entries
  // carry an O(h^2) truncation error of about 1e-10 rather than exact zeros.
  let tol = 1.0e-9 * (1.0 + expected.abs())
  if (expected - got).abs() > tol {
    fail("\{label}: expected \{expected}, got \{got}")
  }
}

///|
test "jacobian of a tall map has shape [m, n]" {
  // f: [1, 2] -> [1, 3], J = w^T with w = [[1, 2, 3], [4, 5, 6]].
  let w = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let f = x => @algodiff.matmul(x, @algodiff.pack_arr(w))
  let j = @algodiff.jacobian(
    f,
    @algodiff.pack_arr(@ndarray.of_array([1.0, 0.0], [1, 2])),
  )
  let ja = @algodiff.unpack_arr(j)
  @test.assert_eq([3, 2], ja.shape)
  // Row-major J = [[1, 4], [2, 5], [3, 6]].
  _js_close("J[0,0]", 1.0, ja.data[0])
  _js_close("J[0,1]", 4.0, ja.data[1])
  _js_close("J[1,0]", 2.0, ja.data[2])
  _js_close("J[2,1]", 6.0, ja.data[5])
}

///|
test "jacobian of a wide map has shape [m, n]" {
  // f: [1, 2] -> [1, 1], J = [[w00, w10]].
  let w = @ndarray.of_array([1.0, 2.0], [2, 1])
  let f = x => @algodiff.matmul(x, @algodiff.pack_arr(w))
  let j = @algodiff.jacobian(
    f,
    @algodiff.pack_arr(@ndarray.of_array([1.0, 0.0], [1, 2])),
  )
  let ja = @algodiff.unpack_arr(j)
  @test.assert_eq([1, 2], ja.shape)
  _js_close("J[0,0]", 1.0, ja.data[0])
  _js_close("J[0,1]", 2.0, ja.data[1])
}

///|
test "square jacobian and hessian keep their orientation" {
  // f: [1, 2] -> [1, 2] with a non-symmetric J = [[1, 2], [3, 4]].
  let w = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let f = x => @algodiff.matmul(x, @algodiff.pack_arr(w))
  let j = @algodiff.jacobian(
    f,
    @algodiff.pack_arr(@ndarray.of_array([1.0, 0.0], [1, 2])),
  )
  let ja = @algodiff.unpack_arr(j)
  @test.assert_eq([2, 2], ja.shape)
  _js_close("J[0,0]", 1.0, ja.data[0])
  _js_close("J[0,1]", 3.0, ja.data[1])
  _js_close("J[1,0]", 2.0, ja.data[2])
  _js_close("J[1,1]", 4.0, ja.data[3])
  // hessian of sum(x*x) is 2I.
  let h = @algodiff.hessian(
    x => @algodiff.sum_(@algodiff.sqr(x)),
    @algodiff.pack_arr(@ndarray.of_array([3.0, 4.0], [1, 2])),
  )
  let ha = @algodiff.unpack_arr(h)
  @test.assert_eq([2, 2], ha.shape)
  _js_close("H[0,0]", 2.0, ha.data[0])
  _js_close("H[1,1]", 2.0, ha.data[3])
}
