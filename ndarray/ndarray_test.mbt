///|
/// Ndarray core tests.

///|
test "zeros and ones" {
  let z = @ndarray.zeros([2, 3])
  @test.assert_eq(6, @ndarray.numel(z))
  @test.assert_eq(true, @ndarray.is_zero(z))
  let o = @ndarray.ones([2, 3])
  @test.assert_eq(6.0, @ndarray.sum_(o))
}

///|
test "create and fill" {
  let c = @ndarray.create([2, 2], 3.5)
  @test.assert_eq(14.0, @ndarray.sum_(c))
  @test.assert_eq(true, @ndarray.equal_scalar(c, 3.5))
}

///|
test "sequential" {
  let s = @ndarray.sequential([5])
  @test.assert_eq(0.0, s.data[0])
  @test.assert_eq(4.0, s.data[4])
  let s2 = @ndarray.sequential([3], a=10.0, step=2.0)
  @test.assert_eq(10.0, s2.data[0])
  @test.assert_eq(14.0, s2.data[2])
}

///|
test "of_array and of_arrays" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  @test.assert_eq(2, @ndarray.row_num(a))
  @test.assert_eq(3, @ndarray.col_num(a))
  @test.assert_eq(21.0, @ndarray.sum_(a))
  let b = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  @test.assert_eq(10.0, @ndarray.sum_(b))
}

///|
test "get and set" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  @test.assert_eq(1.0, @ndarray.get(a, [0, 0]))
  @test.assert_eq(6.0, @ndarray.get(a, [1, 2]))
  @ndarray.set(a, [1, 2], 100.0)
  @test.assert_eq(100.0, @ndarray.get(a, [1, 2]))
}

///|
test "eye" {
  let e = @ndarray.eye(3)
  @test.assert_eq(3.0, @ndarray.sum_(e))
  @test.assert_eq(1.0, @ndarray.get(e, [0, 0]))
  @test.assert_eq(0.0, @ndarray.get(e, [0, 1]))
  @test.assert_eq(1.0, @ndarray.get(e, [2, 2]))
}

///|
test "add and sub" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let b = @ndarray.of_arrays([[5.0, 6.0], [7.0, 8.0]])
  let c = @ndarray.add(a, b)
  @test.assert_eq(6.0, @ndarray.get(c, [0, 0]))
  @test.assert_eq(8.0, @ndarray.get(c, [0, 1]))
  @test.assert_eq(10.0, @ndarray.get(c, [1, 0]))
  let d = @ndarray.sub(b, a)
  @test.assert_eq(4.0, @ndarray.get(d, [0, 0]))
  @test.assert_eq(4.0, @ndarray.get(d, [1, 1]))
}

///|
test "mul and div" {
  let a = @ndarray.of_arrays([[2.0, 4.0], [6.0, 8.0]])
  let b = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let c = @ndarray.mul(a, b)
  @test.assert_eq(2.0, @ndarray.get(c, [0, 0]))
  @test.assert_eq(8.0, @ndarray.get(c, [0, 1]))
  @test.assert_eq(18.0, @ndarray.get(c, [1, 0]))
  let d = @ndarray.div(a, b)
  @test.assert_eq(2.0, @ndarray.get(d, [0, 0]))
  @test.assert_eq(2.0, @ndarray.get(d, [0, 1]))
  @test.assert_eq(2.0, @ndarray.get(d, [1, 0]))
}

///|
test "scalar ops" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let b = @ndarray.add_scalar(a, 10.0)
  @test.assert_eq(11.0, @ndarray.get(b, [0, 0]))
  let c = @ndarray.mul_scalar(a, 2.0)
  @test.assert_eq(2.0, @ndarray.get(c, [0, 0]))
  @test.assert_eq(8.0, @ndarray.get(c, [1, 1]))
}

///|
test "broadcasting" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  let b = @ndarray.of_array([10.0, 20.0, 30.0], [3])
  let c = @ndarray.add(a, b)
  @test.assert_eq(11.0, @ndarray.get(c, [0, 0]))
  @test.assert_eq(22.0, @ndarray.get(c, [0, 1]))
  @test.assert_eq(33.0, @ndarray.get(c, [0, 2]))
  @test.assert_eq(14.0, @ndarray.get(c, [1, 0]))
  @test.assert_eq(25.0, @ndarray.get(c, [1, 1]))
  @test.assert_eq(36.0, @ndarray.get(c, [1, 2]))
}

///|
test "sum reduction" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  @test.assert_eq(21.0, @ndarray.sum_(a))
  let s0 = @ndarray.sum(a, axis=Some(0), keep_dims=false)
  @test.assert_eq(5.0, @ndarray.get(s0, [0]))
  @test.assert_eq(7.0, @ndarray.get(s0, [1]))
  @test.assert_eq(9.0, @ndarray.get(s0, [2]))
  let s1 = @ndarray.sum(a, axis=Some(1), keep_dims=false)
  @test.assert_eq(6.0, @ndarray.get(s1, [0]))
  @test.assert_eq(15.0, @ndarray.get(s1, [1]))
}

///|
test "min max reduction" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  @test.assert_eq(1.0, @ndarray.min_(a))
  @test.assert_eq(6.0, @ndarray.max_(a))
  let m0 = @ndarray.max(a, axis=Some(0), keep_dims=false)
  @test.assert_eq(4.0, @ndarray.get(m0, [0]))
  @test.assert_eq(5.0, @ndarray.get(m0, [1]))
  @test.assert_eq(6.0, @ndarray.get(m0, [2]))
}

///|
test "reshape and flatten" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let b = @ndarray.reshape(a, [3, 2])
  @test.assert_eq(3, @ndarray.row_num(b))
  @test.assert_eq(2, @ndarray.col_num(b))
  @test.assert_eq(1.0, @ndarray.get(b, [0, 0]))
  @test.assert_eq(3.0, @ndarray.get(b, [1, 0]))
  let f = @ndarray.flatten(a)
  @test.assert_eq(6, @ndarray.numel(f))
  @test.assert_eq(1.0, f.data[0])
  @test.assert_eq(6.0, f.data[5])
}

///|
test "transpose" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  let t = @ndarray.transpose(a)
  @test.assert_eq(3, @ndarray.row_num(t))
  @test.assert_eq(2, @ndarray.col_num(t))
  @test.assert_eq(1.0, @ndarray.get(t, [0, 0]))
  @test.assert_eq(4.0, @ndarray.get(t, [0, 1]))
  @test.assert_eq(2.0, @ndarray.get(t, [1, 0]))
  @test.assert_eq(6.0, @ndarray.get(t, [2, 1]))
}

///|
test "matrix dot" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let b = @ndarray.of_arrays([[5.0, 6.0], [7.0, 8.0]])
  let c = @ndarray.dot(a, b)
  @test.assert_eq(19.0, @ndarray.get(c, [0, 0]))
  @test.assert_eq(22.0, @ndarray.get(c, [0, 1]))
  @test.assert_eq(43.0, @ndarray.get(c, [1, 0]))
  @test.assert_eq(50.0, @ndarray.get(c, [1, 1]))
}

///|
test "trace and diag" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  @test.assert_eq(5.0, @ndarray.trace(a))
  let d = @ndarray.diag(a)
  @test.assert_eq(1.0, d.data[0])
  @test.assert_eq(4.0, d.data[1])
}

///|
test "element-wise math" {
  let a = @ndarray.of_array([1.0, 4.0, 9.0], [3])
  let s = @ndarray.sqrt(a)
  @test.assert_eq(1.0, s.data[0])
  @test.assert_eq(2.0, s.data[1])
  @test.assert_eq(3.0, s.data[2])
  let e = @ndarray.exp(@ndarray.of_array([0.0], [1]))
  @test.assert_eq(true, (e.data[0] - 1.0).abs() < 1.0e-10)
}

///|
test "map and iter" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [4])
  let b = @ndarray.map(fn(v) { v * v }, a)
  @test.assert_eq(1.0, b.data[0])
  @test.assert_eq(4.0, b.data[1])
  @test.assert_eq(9.0, b.data[2])
  @test.assert_eq(16.0, b.data[3])
  let mut s = 0.0
  @ndarray.iter(fn(v) { s += v }, a)
  @test.assert_eq(10.0, s)
}

///|
test "equal and approx_equal" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let b = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  @test.assert_eq(true, @ndarray.equal(a, b))
  let c = @ndarray.of_arrays([[1.0, 2.0], [3.0, 5.0]])
  @test.assert_eq(false, @ndarray.equal(a, c))
}

///|
test "concatenate" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let b = @ndarray.of_arrays([[5.0, 6.0], [7.0, 8.0]])
  let c = @ndarray.concatenate([a, b], axis=0)
  @test.assert_eq(4, @ndarray.row_num(c))
  @test.assert_eq(2, @ndarray.col_num(c))
  @test.assert_eq(5.0, @ndarray.get(c, [2, 0]))
  let d = @ndarray.concatenate([a, b], axis=1)
  @test.assert_eq(2, @ndarray.row_num(d))
  @test.assert_eq(4, @ndarray.col_num(d))
  @test.assert_eq(5.0, @ndarray.get(d, [0, 2]))
}

///|
test "row and rows" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0], [7.0, 8.0, 9.0]])
  let r = @ndarray.row(a, 1)
  @test.assert_eq(4.0, r.data[0])
  @test.assert_eq(6.0, r.data[2])
  let rs = @ndarray.rows(a, [0, 2])
  @test.assert_eq(1.0, @ndarray.get(rs, [0, 0]))
  @test.assert_eq(7.0, @ndarray.get(rs, [1, 0]))
}

///|
test "to_rows and of_rows" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let rs = @ndarray.to_rows(a)
  @test.assert_eq(1.0, rs[0].data[0])
  @test.assert_eq(3.0, rs[1].data[0])
  let b = @ndarray.of_rows(rs)
  @test.assert_eq(true, @ndarray.equal(a, b))
}

///|
test "l2norm" {
  let a = @ndarray.of_array([3.0, 4.0], [2])
  @test.assert_eq(25.0, @ndarray.l2norm_sqr_(a))
  @test.assert_eq(5.0, @ndarray.l2norm_(a))
}

///|
test "copy and reset" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let b = @ndarray.copy(a)
  @test.assert_eq(true, @ndarray.equal(a, b))
  @ndarray.reset(b)
  @test.assert_eq(true, @ndarray.is_zero(b))
  @test.assert_eq(1.0, @ndarray.get(a, [0, 0]))
}

///|
test "get_slice and set_slice" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0], [7.0, 8.0, 9.0]])
  let s = @ndarray.get_slice([[0, 1]], a)
  @test.assert_eq(2, @ndarray.row_num(s))
  @test.assert_eq(3, @ndarray.col_num(s))
  @test.assert_eq(1.0, @ndarray.get(s, [0, 0]))
  @test.assert_eq(4.0, @ndarray.get(s, [1, 0]))
  let s2 = @ndarray.get_slice([[], [1, 2]], a)
  @test.assert_eq(3, @ndarray.row_num(s2))
  @test.assert_eq(2, @ndarray.col_num(s2))
  @test.assert_eq(2.0, @ndarray.get(s2, [0, 0]))
  @test.assert_eq(3.0, @ndarray.get(s2, [0, 1]))
}

///|
test "pad" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let p = @ndarray.pad(a, [[1, 1], [1, 1]], v=0.0)
  @test.assert_eq(4, @ndarray.row_num(p))
  @test.assert_eq(4, @ndarray.col_num(p))
  @test.assert_eq(0.0, @ndarray.get(p, [0, 0]))
  @test.assert_eq(1.0, @ndarray.get(p, [1, 1]))
  @test.assert_eq(4.0, @ndarray.get(p, [2, 2]))
  @test.assert_eq(0.0, @ndarray.get(p, [3, 3]))
}

///|
test "split" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0, 4.0], [5.0, 6.0, 7.0, 8.0]])
  let parts = @ndarray.split(a, [2, 2], axis=1)
  @test.assert_eq(2, parts.length())
  @test.assert_eq(1.0, @ndarray.get(parts[0], [0, 0]))
  @test.assert_eq(2.0, @ndarray.get(parts[0], [0, 1]))
  @test.assert_eq(3.0, @ndarray.get(parts[1], [0, 0]))
  @test.assert_eq(4.0, @ndarray.get(parts[1], [0, 1]))
}

///|
test "one_hot" {
  let a = @ndarray.of_array([0.0, 1.0, 2.0, 1.0], [4])
  let oh = @ndarray.one_hot(3, a)
  @test.assert_eq(4, @ndarray.row_num(oh))
  @test.assert_eq(3, @ndarray.col_num(oh))
  @test.assert_eq(1.0, @ndarray.get(oh, [0, 0]))
  @test.assert_eq(0.0, @ndarray.get(oh, [0, 1]))
  @test.assert_eq(1.0, @ndarray.get(oh, [1, 1]))
  @test.assert_eq(1.0, @ndarray.get(oh, [2, 2]))
  @test.assert_eq(1.0, @ndarray.get(oh, [3, 1]))
}

///|
test "copy_ and copy_row_to" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let b = @ndarray.zeros([2, 2])
  @ndarray.copy_(b, a)
  @test.assert_eq(1.0, @ndarray.get(b, [0, 0]))
  @test.assert_eq(4.0, @ndarray.get(b, [1, 1]))
  let v = @ndarray.of_array([10.0, 20.0], [2])
  @ndarray.copy_row_to(v, b, 0)
  @test.assert_eq(10.0, @ndarray.get(b, [0, 0]))
  @test.assert_eq(20.0, @ndarray.get(b, [0, 1]))
}

///|
test "clip_by_value" {
  let a = @ndarray.of_array([-5.0, -1.0, 0.0, 1.0, 5.0], [5])
  let c = @ndarray.clip_by_value(a, amin=-2.0, amax=2.0)
  @test.assert_eq(-2.0, c.data[0])
  @test.assert_eq(-1.0, c.data[1])
  @test.assert_eq(0.0, c.data[2])
  @test.assert_eq(1.0, c.data[3])
  @test.assert_eq(2.0, c.data[4])
}

///|
test "clip_by_l2norm" {
  let a = @ndarray.of_array([3.0, 4.0], [2])
  @test.assert_eq(5.0, @ndarray.l2norm_(a))
  let c = @ndarray.clip_by_l2norm(2.5, a)
  @test.assert_eq(true, (@ndarray.l2norm_(c) - 2.5).abs() < 1.0e-10)
}

///|
test "atan2" {
  let y = @ndarray.of_array([1.0, 0.0, -1.0], [3])
  let x = @ndarray.of_array([1.0, 1.0, 1.0], [3])
  let r = @ndarray.atan2(y, x)
  @test.assert_eq(true, (r.data[0] - @math.atan2(1.0, 1.0)).abs() < 1.0e-10)
  @test.assert_eq(true, r.data[1].abs() < 1.0e-10)
  @test.assert_eq(true, (r.data[2] + @math.atan2(1.0, 1.0)).abs() < 1.0e-10)
}

///|
test "sum_slices" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  let s = @ndarray.sum_slices(a, axis=0)
  @test.assert_eq(5.0, s.data[0])
  @test.assert_eq(7.0, s.data[1])
  @test.assert_eq(9.0, s.data[2])
}

///|
test "log_sum_exp" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let lse = @ndarray.log_sum_exp_(a)
  let expected = @math.ln(@math.exp(1.0) + @math.exp(2.0) + @math.exp(3.0))
  @test.assert_eq(true, (lse - expected).abs() < 1.0e-10)
}

///|
test "softmax" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let s = @ndarray.softmax(a)
  @test.assert_eq(true, (@ndarray.sum_(s) - 1.0).abs() < 1.0e-10)
  @test.assert_eq(true, s.data[0] < s.data[1])
  @test.assert_eq(true, s.data[1] < s.data[2])
}

///|
test "approx_equal_scalar and approx_elt_equal" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  @test.assert_eq(true, @ndarray.approx_equal_scalar(a, 2.0, eps=2.0))
  @test.assert_eq(false, @ndarray.approx_equal_scalar(a, 2.0, eps=0.5))
  let b = @ndarray.of_array([1.001, 2.001, 3.001], [3])
  let eq = @ndarray.approx_elt_equal(a, b, eps=0.01)
  @test.assert_eq(1.0, eq.data[0])
  @test.assert_eq(1.0, eq.data[1])
  @test.assert_eq(1.0, eq.data[2])
}

///|
test "init_flat" {
  let a = @ndarray.init_flat([2, 3], fn(i) { i.to_double() })
  @test.assert_eq(0.0, a.data[0])
  @test.assert_eq(5.0, a.data[5])
  @test.assert_eq(2, @ndarray.row_num(a))
  @test.assert_eq(3, @ndarray.col_num(a))
}

///|
test "to_string formatting" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let s = @ndarray.to_string(a)
  @test.assert_eq(true, s.contains("1"))
  @test.assert_eq(true, s.contains("2"))
  @test.assert_eq(true, s.contains("3"))
  let b = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let s2 = @ndarray.to_string(b)
  @test.assert_eq(true, s2.contains("4"))
}

///|
test "conv2d basic" {
  let input = @ndarray.of_array(
    [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0],
    [1, 3, 4, 1],
  )
  let kernel = @ndarray.of_array([1.0, 0.0, 0.0, 1.0], [2, 2, 1, 1])
  let output = @ndarray.conv2d(
    input,
    kernel,
    [1, 1],
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(1, output.shape[0])
  @test.assert_eq(2, output.shape[1])
  @test.assert_eq(3, output.shape[2])
  @test.assert_eq(1, output.shape[3])
  @test.assert_eq(7.0, @ndarray.get(output, [0, 0, 0, 0]))
  @test.assert_eq(9.0, @ndarray.get(output, [0, 0, 1, 0]))
}

///|
test "conv1d basic" {
  let input = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [1, 6, 1])
  let kernel = @ndarray.of_array([1.0, 0.0, 1.0], [3, 1, 1])
  let output = @ndarray.conv1d(input, kernel, [1], padding=@core.Padding::Valid)
  @test.assert_eq(1, output.shape[0])
  @test.assert_eq(4, output.shape[1])
  @test.assert_eq(1, output.shape[2])
  @test.assert_eq(4.0, @ndarray.get(output, [0, 0, 0]))
  @test.assert_eq(6.0, @ndarray.get(output, [0, 1, 0]))
}

///|
test "max_pool2d basic" {
  let input = @ndarray.of_array(
    [
      1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0,
      15.0, 16.0,
    ],
    [1, 4, 4, 1],
  )
  let output = @ndarray.max_pool2d(
    input,
    [2, 2],
    [2, 2],
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(1, output.shape[0])
  @test.assert_eq(2, output.shape[1])
  @test.assert_eq(2, output.shape[2])
  @test.assert_eq(1, output.shape[3])
  @test.assert_eq(6.0, @ndarray.get(output, [0, 0, 0, 0]))
  @test.assert_eq(8.0, @ndarray.get(output, [0, 0, 1, 0]))
  @test.assert_eq(14.0, @ndarray.get(output, [0, 1, 0, 0]))
  @test.assert_eq(16.0, @ndarray.get(output, [0, 1, 1, 0]))
}

///|
test "avg_pool2d basic" {
  let input = @ndarray.of_array(
    [
      1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0,
      15.0, 16.0,
    ],
    [1, 4, 4, 1],
  )
  let output = @ndarray.avg_pool2d(
    input,
    [2, 2],
    [2, 2],
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(3.5, @ndarray.get(output, [0, 0, 0, 0]))
  @test.assert_eq(5.5, @ndarray.get(output, [0, 0, 1, 0]))
  @test.assert_eq(11.5, @ndarray.get(output, [0, 1, 0, 0]))
  @test.assert_eq(13.5, @ndarray.get(output, [0, 1, 1, 0]))
}

///|
test "upsampling2d basic" {
  let input = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [1, 2, 2, 1])
  let output = @ndarray.upsampling2d(input, [2, 2])
  @test.assert_eq(1, output.shape[0])
  @test.assert_eq(4, output.shape[1])
  @test.assert_eq(4, output.shape[2])
  @test.assert_eq(1, output.shape[3])
  @test.assert_eq(1.0, @ndarray.get(output, [0, 0, 0, 0]))
  @test.assert_eq(1.0, @ndarray.get(output, [0, 0, 1, 0]))
  @test.assert_eq(1.0, @ndarray.get(output, [0, 1, 0, 0]))
  @test.assert_eq(2.0, @ndarray.get(output, [0, 0, 2, 0]))
  @test.assert_eq(4.0, @ndarray.get(output, [0, 2, 2, 0]))
}

///|
test "dilated_conv2d basic" {
  let input = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0], [
    1, 3, 3, 1,
  ])
  let kernel = @ndarray.of_array([1.0, 0.0, 0.0, 1.0], [2, 2, 1, 1])
  let output = @ndarray.dilated_conv2d(
    input,
    kernel,
    [1, 1],
    [2, 2],
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(1, output.shape[0])
  @test.assert_eq(1, output.shape[1])
  @test.assert_eq(1, output.shape[2])
  @test.assert_eq(1, output.shape[3])
  @test.assert_eq(10.0, @ndarray.get(output, [0, 0, 0, 0]))
}

///|
test "comparison: exists and not_exists" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  @test.assert_eq(true, @ndarray.exists(fn(v) { v == 2.0 }, a))
  @test.assert_eq(false, @ndarray.exists(fn(v) { v == 5.0 }, a))
  @test.assert_eq(false, @ndarray.not_exists(fn(v) { v == 2.0 }, a))
  @test.assert_eq(true, @ndarray.not_exists(fn(v) { v == 5.0 }, a))
}

///|
test "comparison: for_all and is_positive/negative" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  @test.assert_eq(true, @ndarray.for_all(fn(v) { v > 0.0 }, a))
  @test.assert_eq(true, @ndarray.is_positive(a))
  @test.assert_eq(false, @ndarray.is_negative(a))
  @test.assert_eq(false, @ndarray.is_nonpositive(a))
  @test.assert_eq(true, @ndarray.is_nonnegative(a))
  let b = @ndarray.of_array([-1.0, -2.0], [2])
  @test.assert_eq(true, @ndarray.is_negative(b))
  @test.assert_eq(true, @ndarray.is_nonpositive(b))
  @test.assert_eq(false, @ndarray.is_positive(b))
  let z = @ndarray.zeros([3])
  @test.assert_eq(true, @ndarray.is_zero(z))
  @test.assert_eq(true, @ndarray.is_nonnegative(z))
  @test.assert_eq(true, @ndarray.is_nonpositive(z))
}

///|
test "comparison: is_normal, not_nan, not_inf" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  @test.assert_eq(true, @ndarray.is_normal(a))
  @test.assert_eq(true, @ndarray.not_nan(a))
  @test.assert_eq(true, @ndarray.not_inf(a))
}

///|
test "comparison: not_equal, greater, less, greater_equal, less_equal" {
  let a = @ndarray.of_array([2.0, 3.0, 4.0], [3])
  let b = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  @test.assert_eq(true, @ndarray.not_equal(a, b))
  @test.assert_eq(true, @ndarray.greater(a, b))
  @test.assert_eq(true, @ndarray.less(b, a))
  @test.assert_eq(true, @ndarray.greater_equal(a, b))
  @test.assert_eq(true, @ndarray.less_equal(b, a))
  @test.assert_eq(false, @ndarray.greater(b, a))
  @test.assert_eq(false, @ndarray.less(a, b))
}

///|
test "comparison: elt_*" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let b = @ndarray.of_array([1.0, 3.0, 2.0], [3])
  let eq = @ndarray.elt_equal(a, b)
  @test.assert_eq(1.0, eq.data[0])
  @test.assert_eq(0.0, eq.data[1])
  let ne = @ndarray.elt_not_equal(a, b)
  @test.assert_eq(0.0, ne.data[0])
  @test.assert_eq(1.0, ne.data[1])
  let lt = @ndarray.elt_less(a, b)
  @test.assert_eq(0.0, lt.data[0])
  @test.assert_eq(1.0, lt.data[1])
  let gt = @ndarray.elt_greater(a, b)
  @test.assert_eq(0.0, gt.data[0])
  @test.assert_eq(0.0, gt.data[1])
  @test.assert_eq(1.0, gt.data[2])
  let le = @ndarray.elt_less_equal(a, b)
  @test.assert_eq(1.0, le.data[0])
  @test.assert_eq(1.0, le.data[1])
  let ge = @ndarray.elt_greater_equal(a, b)
  @test.assert_eq(1.0, ge.data[0])
  @test.assert_eq(0.0, ge.data[1])
  @test.assert_eq(1.0, ge.data[2])
}

///|
test "comparison: *_scalar" {
  let a = @ndarray.of_array([2.0, 2.0, 2.0], [3])
  @test.assert_eq(true, @ndarray.equal_scalar(a, 2.0))
  @test.assert_eq(false, @ndarray.not_equal_scalar(a, 2.0))
  @test.assert_eq(true, @ndarray.not_equal_scalar(a, 3.0))
  @test.assert_eq(true, @ndarray.less_scalar(a, 3.0))
  @test.assert_eq(true, @ndarray.greater_scalar(a, 1.0))
  @test.assert_eq(true, @ndarray.less_equal_scalar(a, 2.0))
  @test.assert_eq(true, @ndarray.greater_equal_scalar(a, 2.0))
  @test.assert_eq(false, @ndarray.less_scalar(a, 2.0))
  @test.assert_eq(false, @ndarray.greater_scalar(a, 2.0))
}

///|
test "comparison: elt_*_scalar" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let eq = @ndarray.elt_equal_scalar(a, 2.0)
  @test.assert_eq(0.0, eq.data[0])
  @test.assert_eq(1.0, eq.data[1])
  let ne = @ndarray.elt_not_equal_scalar(a, 2.0)
  @test.assert_eq(1.0, ne.data[0])
  @test.assert_eq(0.0, ne.data[1])
  let lt = @ndarray.elt_less_scalar(a, 2.0)
  @test.assert_eq(1.0, lt.data[0])
  @test.assert_eq(0.0, lt.data[1])
  let gt = @ndarray.elt_greater_scalar(a, 2.0)
  @test.assert_eq(0.0, gt.data[0])
  @test.assert_eq(1.0, gt.data[2])
  let le = @ndarray.elt_less_equal_scalar(a, 2.0)
  @test.assert_eq(1.0, le.data[0])
  @test.assert_eq(1.0, le.data[1])
  let ge = @ndarray.elt_greater_equal_scalar(a, 2.0)
  @test.assert_eq(0.0, ge.data[0])
  @test.assert_eq(1.0, ge.data[1])
}

///|
test "comparison: approx_equal" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let b = @ndarray.of_array([1.001, 2.001, 3.001], [3])
  @test.assert_eq(true, @ndarray.approx_equal(a, b, eps=0.01))
  @test.assert_eq(false, @ndarray.approx_equal(a, b, eps=0.0001))
  let c = @ndarray.of_array([1.0, 2.0], [2])
  @test.assert_eq(false, @ndarray.approx_equal(a, c))
}

///|
test "iteration: iteri and mapi" {
  let a = @ndarray.of_array([10.0, 20.0, 30.0], [3])
  let mut sum_idx = 0
  @ndarray.iteri(fn(i, _v) { sum_idx += i }, a)
  @test.assert_eq(3, sum_idx)
  let b = @ndarray.mapi(fn(i, v) { v + i.to_double() }, a)
  @test.assert_eq(10.0, b.data[0])
  @test.assert_eq(21.0, b.data[1])
  @test.assert_eq(32.0, b.data[2])
}

///|
test "iteration: filteri and filter" {
  let a = @ndarray.of_array([1.0, -2.0, 3.0, -4.0], [4])
  let idxs = @ndarray.filteri(fn(_i, v) { v > 0.0 }, a)
  @test.assert_eq(2, idxs.length())
  @test.assert_eq(0, idxs[0])
  @test.assert_eq(2, idxs[1])
  let idxs2 = @ndarray.filter(fn(v) { v < 0.0 }, a)
  @test.assert_eq(2, idxs2.length())
  @test.assert_eq(1, idxs2[0])
  @test.assert_eq(3, idxs2[1])
}

///|
test "iteration: foldi and fold" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [4])
  let s = @ndarray.foldi(fn(_i, acc, v) { acc + v }, 0.0, a)
  @test.assert_eq(10.0, s.data[0])
  let s2 = @ndarray.fold(fn(acc, v) { acc + v }, 0.0, a)
  @test.assert_eq(10.0, s2.data[0])
  let p = @ndarray.fold(fn(acc, v) { acc * v }, 1.0, a)
  @test.assert_eq(24.0, p.data[0])
  let m = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  let col_sum = @ndarray.fold(fn(acc, v) { acc + v }, 0.0, m, axis=0)
  @test.assert_eq(5.0, col_sum.data[0])
  @test.assert_eq(7.0, col_sum.data[1])
  @test.assert_eq(9.0, col_sum.data[2])
}

///|
test "iteration: scani and scan" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [4])
  let cs = @ndarray.scan(fn(acc, v) { acc + v }, a)
  @test.assert_eq(4, cs.data.length())
  @test.assert_eq(1.0, cs.data[0])
  let csi = @ndarray.scani(fn(_i, acc, v) { acc + v }, a)
  @test.assert_eq(1.0, csi.data[0])
}

///|
test "shape_ops: reshape with -1" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [6])
  let b = @ndarray.reshape(a, [2, -1])
  @test.assert_eq(2, b.shape[0])
  @test.assert_eq(3, b.shape[1])
  let c = @ndarray.reshape(a, [-1, 2])
  @test.assert_eq(3, c.shape[0])
  @test.assert_eq(2, c.shape[1])
}

///|
test "shape_ops: reverse" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [4])
  let r = @ndarray.reverse(a)
  @test.assert_eq(4.0, r.data[0])
  @test.assert_eq(3.0, r.data[1])
  @test.assert_eq(2.0, r.data[2])
  @test.assert_eq(1.0, r.data[3])
}

///|
test "shape_ops: squeeze and expand" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [1, 4, 1])
  let s = @ndarray.squeeze(a)
  @test.assert_eq(1, s.shape.length())
  @test.assert_eq(4, s.shape[0])
  let s2 = @ndarray.squeeze(a, axis=[0])
  @test.assert_eq(2, s2.shape.length())
  @test.assert_eq(4, s2.shape[0])
  @test.assert_eq(1, s2.shape[1])
  let b = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let e = @ndarray.expand(b, 0)
  @test.assert_eq(2, e.shape.length())
  @test.assert_eq(1, e.shape[0])
  @test.assert_eq(3, e.shape[1])
  let e2 = @ndarray.expand(b, 0, hi=true)
  @test.assert_eq(2, e2.shape.length())
  @test.assert_eq(3, e2.shape[0])
  @test.assert_eq(1, e2.shape[1])
}

///|
test "shape_ops: transpose with axis" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let t = @ndarray.transpose(a, axis=[1, 0])
  @test.assert_eq(3, t.shape[0])
  @test.assert_eq(2, t.shape[1])
  @test.assert_eq(1.0, @ndarray.get(t, [0, 0]))
  @test.assert_eq(4.0, @ndarray.get(t, [0, 1]))
  @test.assert_eq(2.0, @ndarray.get(t, [1, 0]))
}

///|
test "shape_ops: stack" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let b = @ndarray.of_array([4.0, 5.0, 6.0], [3])
  let s = @ndarray.stack([a, b], axis=0)
  @test.assert_eq(2, s.shape[0])
  @test.assert_eq(3, s.shape[1])
  @test.assert_eq(1.0, @ndarray.get(s, [0, 0]))
  @test.assert_eq(4.0, @ndarray.get(s, [1, 0]))
  let s2 = @ndarray.stack([a, b], axis=1)
  @test.assert_eq(3, s2.shape[0])
  @test.assert_eq(2, s2.shape[1])
  @test.assert_eq(1.0, @ndarray.get(s2, [0, 0]))
  @test.assert_eq(4.0, @ndarray.get(s2, [0, 1]))
}

///|
test "shape_ops: tile and repeat" {
  let a = @ndarray.of_array([1.0, 2.0], [2])
  let t = @ndarray.tile(a, [3])
  @test.assert_eq(6, t.shape[0])
  @test.assert_eq(1.0, t.data[0])
  @test.assert_eq(2.0, t.data[1])
  @test.assert_eq(1.0, t.data[2])
  let r = @ndarray.repeat(a, [2])
  @test.assert_eq(4, r.shape[0])
  @test.assert_eq(1.0, r.data[0])
  @test.assert_eq(1.0, r.data[1])
  @test.assert_eq(2.0, r.data[2])
  @test.assert_eq(2.0, r.data[3])
}

///|
test "math_ops: abs and neg" {
  let a = @ndarray.of_array([-1.0, 2.0, -3.0], [3])
  let ab = @ndarray.abs(a)
  @test.assert_eq(1.0, ab.data[0])
  @test.assert_eq(2.0, ab.data[1])
  @test.assert_eq(3.0, ab.data[2])
  let n = @ndarray.neg(a)
  @test.assert_eq(1.0, n.data[0])
  @test.assert_eq(-2.0, n.data[1])
  @test.assert_eq(3.0, n.data[2])
}

///|
test "math_ops: floor ceil round sqr" {
  let a = @ndarray.of_array([1.5, 2.4, 3.6], [3])
  @test.assert_eq(1.0, @ndarray.floor(a).data[0])
  @test.assert_eq(4.0, @ndarray.ceil(a).data[2])
  @test.assert_eq(2.0, @ndarray.round(a).data[0])
  @test.assert_eq(2.0, @ndarray.round(a).data[1])
  @test.assert_eq(true, (@ndarray.sqr(a).data[1] - 5.76).abs() < 1.0e-10)
}

///|
test "math_ops: log2 log10" {
  let a = @ndarray.of_array([2.0, 10.0, 100.0], [3])
  @test.assert_eq(true, (@ndarray.log2(a).data[0] - 1.0).abs() < 1.0e-10)
  @test.assert_eq(true, (@ndarray.log10(a).data[1] - 1.0).abs() < 1.0e-10)
  @test.assert_eq(true, (@ndarray.log10(a).data[2] - 2.0).abs() < 1.0e-10)
}

///|
test "math_ops: trig" {
  let a = @ndarray.of_array([0.0, 1.0], [2])
  @test.assert_eq(true, @ndarray.sin(a).data[0].abs() < 1.0e-10)
  @test.assert_eq(true, (@ndarray.cos(a).data[0] - 1.0).abs() < 1.0e-10)
  @test.assert_eq(true, @ndarray.tan(a).data[0].abs() < 1.0e-10)
  @test.assert_eq(true, @ndarray.sinh(a).data[0].abs() < 1.0e-10)
  @test.assert_eq(true, (@ndarray.cosh(a).data[0] - 1.0).abs() < 1.0e-10)
  @test.assert_eq(true, @ndarray.tanh(a).data[0].abs() < 1.0e-10)
}

///|
test "math_ops: inverse trig" {
  let a = @ndarray.of_array([0.0, 0.5], [2])
  @test.assert_eq(true, @ndarray.asin(a).data[0].abs() < 1.0e-10)
  @test.assert_eq(
    true,
    (@ndarray.acos(a).data[0] - @math.PI / 2.0).abs() < 1.0e-10,
  )
  @test.assert_eq(true, @ndarray.atan(a).data[0].abs() < 1.0e-10)
  @test.assert_eq(true, @ndarray.asinh(a).data[0].abs() < 1.0e-10)
  @test.assert_eq(
    true,
    @ndarray.acosh(@ndarray.of_array([1.0], [1])).data[0].abs() < 1.0e-10,
  )
  @test.assert_eq(true, @ndarray.atanh(a).data[0].abs() < 1.0e-10)
}

///|
test "math_ops: signum sigmoid relu" {
  let a = @ndarray.of_array([-2.0, 0.0, 3.0], [3])
  let s = @ndarray.signum(a)
  @test.assert_eq(-1.0, s.data[0])
  @test.assert_eq(0.0, s.data[1])
  @test.assert_eq(1.0, s.data[2])
  let sg = @ndarray.sigmoid(@ndarray.of_array([-1.0], [1]))
  @test.assert_eq(
    true,
    (sg.data[0] - 1.0 / (1.0 + @math.exp(1.0))).abs() < 1.0e-10,
  )
  let r = @ndarray.relu(a)
  @test.assert_eq(0.0, r.data[0])
  @test.assert_eq(0.0, r.data[1])
  @test.assert_eq(3.0, r.data[2])
}

///|
test "conv2d_backward basic" {
  let input = @ndarray.of_array(
    [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0],
    [1, 3, 4, 1],
  )
  let kernel = @ndarray.of_array([1.0, 0.0, 0.0, 1.0], [2, 2, 1, 1])
  let output = @ndarray.conv2d(
    input,
    kernel,
    [1, 1],
    padding=@core.Padding::Valid,
  )
  let grad_out = @ndarray.ones(output.shape)
  let grad_in = @ndarray.conv2d_backward_input(input, kernel, [1, 1], grad_out)
  @test.assert_eq(input.data.length(), grad_in.data.length())
  @test.assert_eq(1.0, grad_in.data[0])
  let grad_k = @ndarray.conv2d_backward_kernel(input, kernel, [1, 1], grad_out)
  @test.assert_eq(kernel.data.length(), grad_k.data.length())
}

///|
test "conv1d_backward basic" {
  let input = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [1, 6, 1])
  let kernel = @ndarray.of_array([1.0, 0.0, 1.0], [3, 1, 1])
  let output = @ndarray.conv1d(input, kernel, [1], padding=@core.Padding::Valid)
  let grad_out = @ndarray.ones(output.shape)
  let grad_in = @ndarray.conv1d_backward_input(input, kernel, [1], grad_out)
  @test.assert_eq(input.data.length(), grad_in.data.length())
  let grad_k = @ndarray.conv1d_backward_kernel(input, kernel, [1], grad_out)
  @test.assert_eq(kernel.data.length(), grad_k.data.length())
}

///|
test "conv3d_backward basic" {
  let input = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], [
    1, 2, 2, 2, 1,
  ])
  let kernel = @ndarray.of_array([1.0, 0.0, 0.0, 1.0, 0.0, 1.0, 1.0, 0.0], [
    2, 2, 2, 1, 1,
  ])
  let output = @ndarray.conv3d(
    input,
    kernel,
    [1, 1, 1],
    padding=@core.Padding::Valid,
  )
  let grad_out = @ndarray.ones(output.shape)
  let grad_in = @ndarray.conv3d_backward_input(
    input,
    kernel,
    [1, 1, 1],
    grad_out,
  )
  @test.assert_eq(input.data.length(), grad_in.data.length())
  let grad_k = @ndarray.conv3d_backward_kernel(
    input,
    kernel,
    [1, 1, 1],
    grad_out,
  )
  @test.assert_eq(kernel.data.length(), grad_k.data.length())
}

///|
test "transpose_conv basic" {
  let input2d = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [1, 2, 2, 1])
  let kernel2d = @ndarray.of_array([1.0, 0.0, 0.0, 1.0], [2, 2, 1, 1])
  let out2d = @ndarray.transpose_conv2d(
    input2d,
    kernel2d,
    [1, 1],
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(1, out2d.shape[0])
  @test.assert_eq(1, out2d.shape[3])
  let input1d = @ndarray.of_array([1.0, 2.0, 3.0], [1, 3, 1])
  let kernel1d = @ndarray.of_array([1.0, 0.0, 1.0], [3, 1, 1])
  let out1d = @ndarray.transpose_conv1d(
    input1d,
    kernel1d,
    [1],
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(1, out1d.shape[0])
  let input3d = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], [
    1, 2, 2, 2, 1,
  ])
  let kernel3d = @ndarray.of_array([1.0, 0.0, 0.0, 1.0, 0.0, 1.0, 1.0, 0.0], [
    2, 2, 2, 1, 1,
  ])
  let out3d = @ndarray.transpose_conv3d(
    input3d,
    kernel3d,
    [1, 1, 1],
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(1, out3d.shape[0])
}

///|
test "transpose_conv_backward basic" {
  let input2d = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [1, 2, 2, 1])
  let kernel2d = @ndarray.of_array([1.0, 0.0, 0.0, 1.0], [2, 2, 1, 1])
  let out2d = @ndarray.transpose_conv2d(
    input2d,
    kernel2d,
    [1, 1],
    padding=@core.Padding::Valid,
  )
  let grad_out = @ndarray.ones(out2d.shape)
  let gi2 = @ndarray.transpose_conv2d_backward_input(
    input2d,
    kernel2d,
    [1, 1],
    grad_out,
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(input2d.shape, gi2.shape)
  let gk2 = @ndarray.transpose_conv2d_backward_kernel(
    input2d,
    kernel2d,
    [1, 1],
    grad_out,
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(kernel2d.shape, gk2.shape)
  let input1d = @ndarray.of_array([1.0, 2.0, 3.0], [1, 3, 1])
  let kernel1d = @ndarray.of_array([1.0, 0.0, 1.0], [3, 1, 1])
  let out1d = @ndarray.transpose_conv1d(
    input1d,
    kernel1d,
    [1],
    padding=@core.Padding::Valid,
  )
  let grad_out1 = @ndarray.ones(out1d.shape)
  let gi1 = @ndarray.transpose_conv1d_backward_input(
    input1d,
    kernel1d,
    [1],
    grad_out1,
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(input1d.shape, gi1.shape)
  let gk1 = @ndarray.transpose_conv1d_backward_kernel(
    input1d,
    kernel1d,
    [1],
    grad_out1,
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(kernel1d.shape, gk1.shape)
  let input3d = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], [
    1, 2, 2, 2, 1,
  ])
  let kernel3d = @ndarray.of_array([1.0, 0.0, 0.0, 1.0, 0.0, 1.0, 1.0, 0.0], [
    2, 2, 2, 1, 1,
  ])
  let out3d = @ndarray.transpose_conv3d(
    input3d,
    kernel3d,
    [1, 1, 1],
    padding=@core.Padding::Valid,
  )
  let grad_out3 = @ndarray.ones(out3d.shape)
  let gi3 = @ndarray.transpose_conv3d_backward_input(
    input3d,
    kernel3d,
    [1, 1, 1],
    grad_out3,
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(input3d.shape, gi3.shape)
  let gk3 = @ndarray.transpose_conv3d_backward_kernel(
    input3d,
    kernel3d,
    [1, 1, 1],
    grad_out3,
    padding=@core.Padding::Valid,
  )
  @test.assert_eq(kernel3d.shape, gk3.shape)
}

///|
test "pool_backward basic" {
  let input2d = @ndarray.of_array(
    [
      1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0,
      15.0, 16.0,
    ],
    [1, 4, 4, 1],
  )
  let out2d = @ndarray.max_pool2d(
    input2d,
    [2, 2],
    [2, 2],
    padding=@core.Padding::Valid,
  )
  let grad_out = @ndarray.ones(out2d.shape)
  let mgi = @ndarray.max_pool2d_backward(
    @core.Padding::Valid,
    input2d,
    [2, 2],
    [2, 2],
    grad_out,
  )
  @test.assert_eq(input2d.data.length(), mgi.data.length())
  let ogi = @ndarray.avg_pool2d_backward(
    @core.Padding::Valid,
    input2d,
    [2, 2],
    [2, 2],
    grad_out,
  )
  @test.assert_eq(input2d.data.length(), ogi.data.length())
  let input1d = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [1, 6, 1])
  let out1d = @ndarray.max_pool1d(
    input1d,
    [2],
    [2],
    padding=@core.Padding::Valid,
  )
  let grad_out1 = @ndarray.ones(out1d.shape)
  let mgi1 = @ndarray.max_pool1d_backward(
    @core.Padding::Valid,
    input1d,
    [2],
    [2],
    grad_out1,
  )
  @test.assert_eq(input1d.data.length(), mgi1.data.length())
  let ogi1 = @ndarray.avg_pool1d_backward(
    @core.Padding::Valid,
    input1d,
    [2],
    [2],
    grad_out1,
  )
  @test.assert_eq(input1d.data.length(), ogi1.data.length())
  let input3d = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], [
    1, 2, 2, 2, 1,
  ])
  let out3d = @ndarray.max_pool3d(
    input3d,
    [2, 2, 2],
    [2, 2, 2],
    padding=@core.Padding::Valid,
  )
  let grad_out3 = @ndarray.ones(out3d.shape)
  let mgi3 = @ndarray.max_pool3d_backward(
    @core.Padding::Valid,
    input3d,
    [2, 2, 2],
    [2, 2, 2],
    grad_out3,
  )
  @test.assert_eq(input3d.data.length(), mgi3.data.length())
  let ogi3 = @ndarray.avg_pool3d_backward(
    @core.Padding::Valid,
    input3d,
    [2, 2, 2],
    [2, 2, 2],
    grad_out3,
  )
  @test.assert_eq(input3d.data.length(), ogi3.data.length())
}

///|
test "upsampling2d_backward basic" {
  let input = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [1, 2, 2, 1])
  let output = @ndarray.upsampling2d(input, [2, 2])
  let grad_out = @ndarray.ones(output.shape)
  let grad_in = @ndarray.upsampling2d_backward(input, [2, 2], grad_out)
  @test.assert_eq(input.data.length(), grad_in.data.length())
  @test.assert_eq(4.0, grad_in.data[0])
}

///|
test "dilated_conv2d_backward basic" {
  let input2d = @ndarray.of_array(
    [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0],
    [1, 3, 3, 1],
  )
  let kernel2d = @ndarray.of_array([1.0, 0.0, 0.0, 1.0], [2, 2, 1, 1])
  let out2d = @ndarray.dilated_conv2d(
    input2d,
    kernel2d,
    [1, 1],
    [2, 2],
    padding=@core.Padding::Valid,
  )
  let grad_out = @ndarray.ones(out2d.shape)
  let gi2 = @ndarray.dilated_conv2d_backward_input(
    input2d,
    kernel2d,
    [1, 1],
    [2, 2],
    grad_out,
  )
  @test.assert_eq(input2d.data.length(), gi2.data.length())
  let gk2 = @ndarray.dilated_conv2d_backward_kernel(
    input2d,
    kernel2d,
    [1, 1],
    [2, 2],
    grad_out,
  )
  @test.assert_eq(true, gk2.data.length() > 0)
}

///|
test "dilated_conv1d_backward basic" {
  let input1d = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [1, 6, 1])
  let kernel1d = @ndarray.of_array([1.0, 0.0, 1.0], [3, 1, 1])
  let out1d = @ndarray.dilated_conv1d(
    input1d,
    kernel1d,
    [1],
    [1, 1],
    padding=@core.Padding::Valid,
  )
  let grad_out1 = @ndarray.ones(out1d.shape)
  let gi1 = @ndarray.dilated_conv1d_backward_input(
    input1d,
    kernel1d,
    [1],
    [1, 1],
    grad_out1,
  )
  @test.assert_eq(input1d.data.length(), gi1.data.length())
  let gk1 = @ndarray.dilated_conv1d_backward_kernel(
    input1d,
    kernel1d,
    [1],
    [1, 1],
    grad_out1,
  )
  @test.assert_eq(true, gk1.data.length() > 0)
}

///|
test "dilated_conv3d_backward basic" {
  let input3d = @ndarray.of_array(
    [
      1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0,
      15.0, 16.0, 17.0, 18.0, 19.0, 20.0, 21.0, 22.0, 23.0, 24.0, 25.0, 26.0, 27.0,
    ],
    [1, 3, 3, 3, 1],
  )
  let kernel3d = @ndarray.of_array([1.0, 0.0, 0.0, 1.0, 0.0, 1.0, 1.0, 0.0], [
    2, 2, 2, 1, 1,
  ])
  let out3d = @ndarray.dilated_conv3d(
    input3d,
    kernel3d,
    [1, 1, 1],
    [2, 2, 2],
    padding=@core.Padding::Valid,
  )
  let grad_out3 = @ndarray.ones(out3d.shape)
  let gi3 = @ndarray.dilated_conv3d_backward_input(
    input3d,
    kernel3d,
    [1, 1, 1],
    [2, 2, 2],
    grad_out3,
  )
  @test.assert_eq(input3d.data.length(), gi3.data.length())
  let gk3 = @ndarray.dilated_conv3d_backward_kernel(
    input3d,
    kernel3d,
    [1, 1, 1],
    [2, 2, 2],
    grad_out3,
  )
  @test.assert_eq(true, gk3.data.length() > 0)
}

///|
test "arithmetic: fma scalar_sub scalar_div scalar_pow pow_scalar" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let y = @ndarray.of_array([4.0, 5.0, 6.0], [3])
  let z = @ndarray.of_array([0.1, 0.1, 0.1], [3])
  let r = @ndarray.fma(x, y, z)
  @test.assert_eq(r.data[0], 4.1)
  @test.assert_eq(r.data[1], 10.1)
  @test.assert_eq(r.data[2], 18.1)
  let sr = @ndarray.scalar_sub(10.0, x)
  @test.assert_eq(sr.data[0], 9.0)
  @test.assert_eq(sr.data[2], 7.0)
  let dr = @ndarray.scalar_div(12.0, x)
  @test.assert_eq(dr.data[0], 12.0)
  @test.assert_eq(dr.data[1], 6.0)
  let pr = @ndarray.scalar_pow(2.0, x)
  @test.assert_eq(pr.data[0], 2.0)
  @test.assert_eq(pr.data[1], 4.0)
  @test.assert_eq(pr.data[2], 8.0)
  let ps = @ndarray.pow_scalar(x, 2.0)
  @test.assert_eq(ps.data[0], 1.0)
  @test.assert_eq(ps.data[1], 4.0)
  @test.assert_eq(ps.data[2], 9.0)
}

///|
test "reduction: min_ max_ mean_ l1norm_ l2norm_" {
  let x = @ndarray.of_array([3.0, 1.0, 4.0, 1.0, 5.0, 9.0], [6])
  @test.assert_eq(@ndarray.min_(x), 1.0)
  @test.assert_eq(@ndarray.max_(x), 9.0)
  @test.assert_eq(@ndarray.mean_(x), 23.0 / 6.0)
  @test.assert_eq(@ndarray.l1norm_(x), 23.0)
  @test.assert_eq(
    @ndarray.l2norm_sqr_(x),
    3.0 * 3.0 + 1.0 + 16.0 + 1.0 + 25.0 + 81.0,
  )
  @test.assert_eq(@ndarray.l2norm_(@ndarray.of_array([3.0, 4.0], [2])), 5.0)
}

///|
test "reduction: min max along axis" {
  let x = @ndarray.of_array([3.0, 1.0, 4.0, 1.0, 5.0, 9.0], [2, 3])
  let mn = @ndarray.min(x, axis=Some(0), keep_dims=false)
  @test.assert_eq(mn.data[0], 1.0)
  @test.assert_eq(mn.data[1], 1.0)
  @test.assert_eq(mn.data[2], 4.0)
  let mx = @ndarray.max(x, axis=Some(1), keep_dims=false)
  @test.assert_eq(mx.data[0], 4.0)
  @test.assert_eq(mx.data[1], 9.0)
  let mn_all = @ndarray.min(x)
  @test.assert_eq(mn_all.data[0], 1.0)
  let mx_all = @ndarray.max(x)
  @test.assert_eq(mx_all.data[0], 9.0)
}

///|
test "real_ops: atan2 scalar_atan2 atan2_scalar" {
  let y = @ndarray.of_array([0.0, 1.0, 0.0], [3])
  let x = @ndarray.of_array([1.0, 1.0, -1.0], [3])
  let r = @ndarray.atan2(y, x)
  @test.assert_eq(r.data[0], 0.0)
  @test.assert_eq(r.data[1], 0.7853981633974483)
  let sa = @ndarray.scalar_atan2(1.0, x)
  @test.assert_eq(sa.data[0], 0.7853981633974483)
  let as_ = @ndarray.atan2_scalar(y, 1.0)
  @test.assert_eq(as_.data[0], 0.0)
  @test.assert_eq(as_.data[1], 0.7853981633974483)
}

///|
test "real_ops: clip_by_value clip_by_l2norm" {
  let x = @ndarray.of_array([-5.0, 0.0, 5.0], [3])
  let clipped = @ndarray.clip_by_value(x, amin=-1.0, amax=1.0)
  @test.assert_eq(clipped.data[0], -1.0)
  @test.assert_eq(clipped.data[1], 0.0)
  @test.assert_eq(clipped.data[2], 1.0)
  let v = @ndarray.of_array([3.0, 4.0], [2])
  let cl2 = @ndarray.clip_by_l2norm(3.0, v)
  @test.assert_eq(@ndarray.l2norm_(cl2), 3.0)
  let small = @ndarray.of_array([0.3, 0.4], [2])
  let cl2s = @ndarray.clip_by_l2norm(10.0, small)
  @test.assert_eq(cl2s.data[0], 0.3)
}

///|
test "real_ops: sum_slices log_sum_exp_ log_sum_exp" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let ss = @ndarray.sum_slices(x, axis=0)
  @test.assert_eq(ss.data[0], 5.0)
  @test.assert_eq(ss.data[1], 7.0)
  @test.assert_eq(ss.data[2], 9.0)
  let lse_ = @ndarray.log_sum_exp_(@ndarray.of_array([0.0, 0.0], [2]))
  @test.assert_eq(lse_, 0.6931471805599453)
  let lse = @ndarray.log_sum_exp(x, axis=Some(0), keep_dims=false)
  @test.assert_eq(lse.data.length(), 3)
  let lse_all = @ndarray.log_sum_exp(x)
  @test.assert_eq(lse_all.data.length(), 1)
}

///|
test "real_ops: softmax approx_equal" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let sm = @ndarray.softmax(x)
  let s = sm.data[0] + sm.data[1] + sm.data[2]
  @test.assert_eq((s - 1.0).abs() < 1.0e-10, true)
  let sm2 = @ndarray.softmax(x, axis=0)
  let s2 = sm2.data[0] + sm2.data[1] + sm2.data[2]
  @test.assert_eq((s2 - 1.0).abs() < 1.0e-10, true)
  let eq = @ndarray.approx_equal_scalar(
    @ndarray.of_array([1.0, 1.0, 1.0], [3]),
    1.0,
  )
  @test.assert_eq(eq, true)
  let neq = @ndarray.approx_equal_scalar(
    @ndarray.of_array([1.0, 2.0, 1.0], [3]),
    1.0,
  )
  @test.assert_eq(neq, false)
  let aee = @ndarray.approx_elt_equal(
    @ndarray.of_array([1.0, 2.0], [2]),
    @ndarray.of_array([1.0, 3.0], [2]),
  )
  @test.assert_eq(aee.data[0], 1.0)
  @test.assert_eq(aee.data[1], 0.0)
  let aees = @ndarray.approx_elt_equal_scalar(
    @ndarray.of_array([1.0, 1.001, 5.0], [3]),
    1.0,
    eps=0.01,
  )
  @test.assert_eq(aees.data[0], 1.0)
  @test.assert_eq(aees.data[1], 1.0)
  @test.assert_eq(aees.data[2], 0.0)
}

///|
test "perf: map_elem_inplace" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let y = @ndarray.map_elem_inplace(x, fn(v) { v * v })
  @test.assert_eq(y.data[0], 1.0)
  @test.assert_eq(y.data[1], 4.0)
  @test.assert_eq(y.data[2], 9.0)
  @test.assert_eq(y.data[3], 16.0)
  // Verify it's the same array (in-place)
  @test.assert_eq(x.data[0], 1.0)
  @test.assert_eq(x.data[3], 16.0)
}

///|
test "perf: add_scalar_inplace" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let y = @ndarray.add_scalar_inplace(x, 10.0)
  @test.assert_eq(y.data[0], 11.0)
  @test.assert_eq(y.data[1], 12.0)
  @test.assert_eq(y.data[2], 13.0)
  // Verify in-place
  @test.assert_eq(x.data[0], 11.0)
}

///|
test "perf: mul_scalar_inplace" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let y = @ndarray.mul_scalar_inplace(x, 2.0)
  @test.assert_eq(y.data[0], 2.0)
  @test.assert_eq(y.data[1], 4.0)
  @test.assert_eq(y.data[2], 6.0)
  // Verify in-place
  @test.assert_eq(x.data[1], 4.0)
}

///|
test "perf: add_inplace" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let y = @ndarray.of_array([10.0, 20.0, 30.0], [3])
  let z = @ndarray.add_inplace(x, y)
  @test.assert_eq(z.data[0], 11.0)
  @test.assert_eq(z.data[1], 22.0)
  @test.assert_eq(z.data[2], 33.0)
  // Verify in-place
  @test.assert_eq(x.data[0], 11.0)
}

///|
test "perf: fma single-pass" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let y = @ndarray.of_array([4.0, 5.0, 6.0], [3])
  let z = @ndarray.of_array([0.1, 0.2, 0.3], [3])
  let r = @ndarray.fma(x, y, z)
  @test.assert_eq(r.data[0], 4.1)
  @test.assert_eq(r.data[1], 10.2)
  @test.assert_eq(r.data[2], 18.3)
}

///|
test "perf: same-shape add fast path" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let y = @ndarray.of_array([5.0, 6.0, 7.0, 8.0], [2, 2])
  let r = @ndarray.add(x, y)
  @test.assert_eq(r.data[0], 6.0)
  @test.assert_eq(r.data[1], 8.0)
  @test.assert_eq(r.data[2], 10.0)
  @test.assert_eq(r.data[3], 12.0)
}

///|
test "perf: same-shape mul fast path" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let y = @ndarray.of_array([2.0, 3.0, 4.0, 5.0], [2, 2])
  let r = @ndarray.mul(x, y)
  @test.assert_eq(r.data[0], 2.0)
  @test.assert_eq(r.data[1], 6.0)
  @test.assert_eq(r.data[2], 12.0)
  @test.assert_eq(r.data[3], 20.0)
}

///|
test "perf: matmul i-p-j order" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let b = @ndarray.of_array([5.0, 6.0, 7.0, 8.0], [2, 2])
  let c = @ndarray.dot(a, b)
  // [1*5+2*7, 1*6+2*8] = [19, 22]
  // [3*5+4*7, 3*6+4*8] = [43, 50]
  @test.assert_eq(c.data[0], 19.0)
  @test.assert_eq(c.data[1], 22.0)
  @test.assert_eq(c.data[2], 43.0)
  @test.assert_eq(c.data[3], 50.0)
}

///|
test "perf: get 1D fast path" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0], [5])
  @test.assert_eq(@ndarray.get(x, [0]), 1.0)
  @test.assert_eq(@ndarray.get(x, [4]), 5.0)
  @test.assert_eq(@ndarray.get(x, [2]), 3.0)
}

///|
test "perf: get 2D fast path" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  @test.assert_eq(@ndarray.get(x, [0, 0]), 1.0)
  @test.assert_eq(@ndarray.get(x, [0, 2]), 3.0)
  @test.assert_eq(@ndarray.get(x, [1, 0]), 4.0)
  @test.assert_eq(@ndarray.get(x, [1, 2]), 6.0)
}

///|
/// T111: transpose twice returns original (transpose²=I)
test "invariance: transpose twice is identity" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let tt = @ndarray.transpose(@ndarray.transpose(x))
  @test.assert_eq(tt.shape[0], 2)
  @test.assert_eq(tt.shape[1], 3)
  for i in 0..<6 {
    @test.assert_eq(tt.data[i], x.data[i])
  }
}

///|
/// T111: reshape preserves data
test "invariance: reshape preserves total" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let y = @ndarray.reshape(x, [3, 2])
  @test.assert_eq(@ndarray.numel(y), @ndarray.numel(x))
  for i in 0..<6 {
    @test.assert_eq(y.data[i], x.data[i])
  }
}

///|
/// T111: flatten then reshape restores data
test "invariance: flatten then reshape" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let f = @ndarray.flatten(x)
  @test.assert_eq(f.shape.length(), 1)
  @test.assert_eq(f.shape[0], 6)
  let r = @ndarray.reshape(f, [2, 3])
  for i in 0..<6 {
    @test.assert_eq(r.data[i], x.data[i])
  }
}

///|
/// Coverage: copy_col_to
test "extra: copy_col_to" {
  let mat = @ndarray.of_array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0], [2, 3])
  let vec = @ndarray.of_array([1.0, 2.0], [2])
  @ndarray.copy_col_to(vec, mat, 1)
  @test.assert_eq(mat.data[1], 1.0)
  @test.assert_eq(mat.data[4], 2.0)
  @test.assert_eq(mat.data[0], 0.0)
  @test.assert_eq(mat.data[2], 0.0)
}

///|
/// Coverage: pad with single-element padding (symmetric)
test "extra: pad single-element padding" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let p = @ndarray.pad(x, [[1]], v=0.0)
  @test.assert_eq(5, p.shape[0])
  @test.assert_eq(0.0, p.data[0])
  @test.assert_eq(1.0, p.data[1])
  @test.assert_eq(3.0, p.data[3])
  @test.assert_eq(0.0, p.data[4])
}

///|
/// Coverage: pad with empty padding (no padding on that dim)
test "extra: pad empty padding" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let p = @ndarray.pad(x, [[], [1, 1]], v=9.0)
  @test.assert_eq(2, p.shape[0])
  @test.assert_eq(4, p.shape[1])
  @test.assert_eq(9.0, p.data[0])
  @test.assert_eq(1.0, p.data[1])
  @test.assert_eq(2.0, p.data[2])
  @test.assert_eq(9.0, p.data[3])
}

///|
/// Coverage: draw
test "extra: draw" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let (drawn, indices) = @ndarray.draw(x, 2, axis=0)
  @test.assert_eq(2, indices.length())
  @test.assert_eq(3, drawn.shape[1])
}

///|
/// Coverage: sum_reduce
test "extra: sum_reduce" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let r_all = @ndarray.sum_reduce(x)
  @test.assert_eq(1, r_all.shape[0])
  @test.assert_eq(1, r_all.shape[1])
  @test.assert_eq(21.0, r_all.data[0])
  let r0 = @ndarray.sum_reduce(x, axis=[0])
  @test.assert_eq(1, r0.shape[0])
  @test.assert_eq(3, r0.shape[1])
  @test.assert_eq(5.0, r0.data[0])
  @test.assert_eq(7.0, r0.data[1])
  @test.assert_eq(9.0, r0.data[2])
}

///|
/// Coverage: to_string 1D
test "extra: to_string 1D" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let s = @ndarray.to_string(x)
  @test.assert_eq("[1.; 2.; 3.]", s)
}

///|
/// Coverage: to_string 2D
test "extra: to_string 2D" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let s = @ndarray.to_string(x)
  @test.assert_eq("[[1.; 2.]; [3.; 4.]]", s)
}

///|
/// Coverage: to_string with max_row/max_col truncation
test "extra: to_string truncation" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let s = @ndarray.to_string(x, max_row=1, max_col=1)
  @test.assert_eq("[[1.; ... ]; ... ]", s)
}

///|
/// Coverage: to_string with special values
test "extra: to_string special values" {
  let x = @ndarray.of_array(
    [0.0, @double.not_a_number, @double.infinity, @double.not_a_number],
    [4],
  )
  let s = @ndarray.to_string(x)
  @test.assert_eq(true, s.contains("nan"))
  @test.assert_eq(true, s.contains("inf"))
}

///|
/// Coverage: split along axis 0
test "extra: split axis 0" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let parts = @ndarray.split(x, [1, 1], axis=0)
  @test.assert_eq(2, parts.length())
  @test.assert_eq(1, parts[0].shape[0])
  @test.assert_eq(3, parts[0].shape[1])
  @test.assert_eq(1.0, parts[0].data[0])
  @test.assert_eq(4.0, parts[1].data[0])
}

///|
/// Negative tests: concatenate/stack shape consistency validation.
test "boundary: concatenate/stack reject inconsistent shapes" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let v = @ndarray.of_array([5.0, 6.0, 7.0], [3])
  try @ndarray.concatenate([a, v]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "concat rejected rank mismatch",
        content="concat rejected rank mismatch",
      )
    _ => fail("expected InvalidArgument for rank mismatch")
  } noraise {
    _ => fail("expected raise for rank mismatch")
  }
  let c = @ndarray.of_array([1.0, 2.0, 3.0], [1, 3])
  try @ndarray.concatenate([a, c], axis=0) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "concat rejected shape mismatch",
        content="concat rejected shape mismatch",
      )
    _ => fail("expected InvalidArgument for shape mismatch")
  } noraise {
    _ => fail("expected raise for shape mismatch")
  }
  try @ndarray.concatenate([a, a], axis=5) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "concat rejected axis bounds",
        content="concat rejected axis bounds",
      )
    _ => fail("expected InvalidArgument for axis out of bounds")
  } noraise {
    _ => fail("expected raise for axis out of bounds")
  }
  try @ndarray.stack([a, v]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "stack rejected shape mismatch",
        content="stack rejected shape mismatch",
      )
    _ => fail("expected InvalidArgument for stack shape mismatch")
  } noraise {
    _ => fail("expected raise for stack shape mismatch")
  }
  try @ndarray.stack([a, a], axis=3) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "stack rejected axis bounds",
        content="stack rejected axis bounds",
      )
    _ => fail("expected InvalidArgument for stack axis out of bounds")
  } noraise {
    _ => fail("expected raise for stack axis out of bounds")
  }
}

///|
/// Negative tests: tile/repeat reps length validation.
test "boundary: tile/repeat reject reps length mismatch" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  try @ndarray.tile(a, [3]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("tile rejected reps length", content="tile rejected reps length")
    _ => fail("expected InvalidArgument for tile reps length")
  } noraise {
    _ => fail("expected raise for tile reps length")
  }
  try @ndarray.repeat(a, [1]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "repeat rejected reps length",
        content="repeat rejected reps length",
      )
    _ => fail("expected InvalidArgument for repeat reps length")
  } noraise {
    _ => fail("expected raise for repeat reps length")
  }
}

///|
/// Negative tests: reduce axis bounds validation.
test "boundary: sum/min/max/fold reject axis out of bounds" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  try @ndarray.sum(a, axis=Some(2)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("sum rejected axis", content="sum rejected axis")
    _ => fail("expected InvalidArgument for sum axis")
  } noraise {
    _ => fail("expected raise for sum axis")
  }
  try @ndarray.min(a, axis=Some(2)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("min rejected axis", content="min rejected axis")
    _ => fail("expected InvalidArgument for min axis")
  } noraise {
    _ => fail("expected raise for min axis")
  }
  try @ndarray.max(a, axis=Some(2)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("max rejected axis", content="max rejected axis")
    _ => fail("expected InvalidArgument for max axis")
  } noraise {
    _ => fail("expected raise for max axis")
  }
  try @ndarray.fold(fn(p, v) { p + v }, 0.0, a, axis=5) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("fold rejected axis", content="fold rejected axis")
    _ => fail("expected InvalidArgument for fold axis")
  } noraise {
    _ => fail("expected raise for fold axis")
  }
}

///|
/// Negative tests: transpose permutation validation.
test "boundary: transpose rejects invalid permutation" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  try @ndarray.transpose(a, axis=[0, 1, 2]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "transpose rejected perm length",
        content="transpose rejected perm length",
      )
    _ => fail("expected InvalidArgument for perm length")
  } noraise {
    _ => fail("expected raise for perm length")
  }
  try @ndarray.transpose(a, axis=[0, 5]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "transpose rejected perm bounds",
        content="transpose rejected perm bounds",
      )
    _ => fail("expected InvalidArgument for perm bounds")
  } noraise {
    _ => fail("expected raise for perm bounds")
  }
  try @ndarray.transpose(a, axis=[1, 1]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "transpose rejected duplicate perm",
        content="transpose rejected duplicate perm",
      )
    _ => fail("expected InvalidArgument for duplicate perm")
  } noraise {
    _ => fail("expected raise for duplicate perm")
  }
}

///|
/// Negative tests: draw axis bounds and split parts validation.
test "boundary: draw/split reject invalid axis and parts" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  try @ndarray.draw(a, 2, axis=2) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("draw rejected axis", content="draw rejected axis")
    _ => fail("expected InvalidArgument for draw axis")
  } noraise {
    _ => fail("expected raise for draw axis")
  }
  try @ndarray.draw(a, 2, axis=-1) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "draw rejected negative axis",
        content="draw rejected negative axis",
      )
    _ => fail("expected InvalidArgument for draw negative axis")
  } noraise {
    _ => fail("expected raise for draw negative axis")
  }
  try @ndarray.split(a, [], axis=0) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "split rejected empty parts",
        content="split rejected empty parts",
      )
    _ => fail("expected InvalidArgument for empty parts")
  } noraise {
    _ => fail("expected raise for empty parts")
  }
  try @ndarray.split(a, [2, 1], axis=0) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("split rejected parts sum", content="split rejected parts sum")
    _ => fail("expected InvalidArgument for parts sum mismatch")
  } noraise {
    _ => fail("expected raise for parts sum mismatch")
  }
  try @ndarray.split(a, [1, 1], axis=3) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("split rejected axis", content="split rejected axis")
    _ => fail("expected InvalidArgument for split axis")
  } noraise {
    _ => fail("expected raise for split axis")
  }
}

///|
/// Negative tests: slicing zero step validation.
test "boundary: get_slice rejects zero step" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0], [5])
  try @ndarray.get_slice([[0, 4, 0]], a) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("slice rejected zero step", content="slice rejected zero step")
    _ => fail("expected InvalidArgument for zero step")
  } noraise {
    _ => fail("expected raise for zero step")
  }
}

///|
/// Negative tests: conv2d/conv3d rank, channel and stride validation.
test "boundary: conv2d/conv3d reject invalid ranks and channels" {
  let input4d = @ndarray.of_array(
    [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0],
    [1, 3, 3, 1],
  )
  let kernel4d = @ndarray.of_array([1.0, 0.0, 0.0, 1.0], [2, 2, 1, 1])
  let input2d = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  try @ndarray.conv2d(input2d, kernel4d, [1, 1]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "conv2d rejected input rank",
        content="conv2d rejected input rank",
      )
    _ => fail("expected InvalidArgument for conv2d input rank")
  } noraise {
    _ => fail("expected raise for conv2d input rank")
  }
  let kernel3d = @ndarray.of_array([1.0, 0.0, 0.0, 1.0], [2, 2, 1])
  try @ndarray.conv2d(input4d, kernel3d, [1, 1]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "conv2d rejected kernel rank",
        content="conv2d rejected kernel rank",
      )
    _ => fail("expected InvalidArgument for conv2d kernel rank")
  } noraise {
    _ => fail("expected raise for conv2d kernel rank")
  }
  let kernel_bad_ch = @ndarray.of_array(
    [1.0, 0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 1.0],
    [2, 2, 2, 1],
  )
  try @ndarray.conv2d(input4d, kernel_bad_ch, [1, 1]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "conv2d rejected channel mismatch",
        content="conv2d rejected channel mismatch",
      )
    _ => fail("expected InvalidArgument for conv2d channel mismatch")
  } noraise {
    _ => fail("expected raise for conv2d channel mismatch")
  }
  try @ndarray.conv2d(input4d, kernel4d, [1]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "conv2d rejected stride length",
        content="conv2d rejected stride length",
      )
    _ => fail("expected InvalidArgument for conv2d stride length")
  } noraise {
    _ => fail("expected raise for conv2d stride length")
  }
  let input5d = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], [
    1, 2, 2, 2, 1,
  ])
  let kernel5d = @ndarray.of_array([2.0], [1, 1, 1, 1, 1])
  try @ndarray.conv3d(input4d, kernel5d, [1, 1, 1]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "conv3d rejected input rank",
        content="conv3d rejected input rank",
      )
    _ => fail("expected InvalidArgument for conv3d input rank")
  } noraise {
    _ => fail("expected raise for conv3d input rank")
  }
  let kernel5d_bad_ch = @ndarray.of_array([1.0, 1.0], [1, 1, 1, 2, 1])
  try @ndarray.conv3d(input5d, kernel5d_bad_ch, [1, 1, 1]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "conv3d rejected channel mismatch",
        content="conv3d rejected channel mismatch",
      )
    _ => fail("expected InvalidArgument for conv3d channel mismatch")
  } noraise {
    _ => fail("expected raise for conv3d channel mismatch")
  }
  try @ndarray.conv3d(input5d, kernel5d, [1, 1]) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "conv3d rejected stride length",
        content="conv3d rejected stride length",
      )
    _ => fail("expected InvalidArgument for conv3d stride length")
  } noraise {
    _ => fail("expected raise for conv3d stride length")
  }
}
