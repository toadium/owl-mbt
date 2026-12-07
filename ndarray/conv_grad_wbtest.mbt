// Numerical gradient checks for the convolution / dilation / pooling backward
// passes. These complement transpose_conv_wbtest.mbt: together every public
// backward function in the nn_* files is either finite-difference verified or,
// for the non-smooth max-pool routing, verified structurally.

///|
fn _cg_fill(n : Int32, seed : Double) -> Array[Double] {
  let data = Array::make(n, 0.0)
  for i in 0..<n {
    data[i] = @math.sin(i.to_double() * 0.61 + seed)
  }
  data
}

///|
fn _cg_grad(n : Int32, seed : Double) -> Array[Double] {
  let data = Array::make(n, 0.0)
  for i in 0..<n {
    data[i] = @math.cos(i.to_double() * 0.29 + seed) * 0.8
  }
  data
}

///|
fn _cg_with(x : Ndarray, idx : Int32, v : Double) -> Ndarray {
  let data = x.data.copy()
  data[idx] = v
  { shape: x.shape.copy(), data, }
}

///|
fn _cg_dot(a : Ndarray, b : Ndarray) -> Double {
  let mut sum = 0.0
  for i in 0..<a.data.length() {
    sum = sum + a.data[i] * b.data[i]
  }
  sum
}

///|
fn _cg_fd(f : (Double) -> Double raise) -> Double raise {
  let eps = 1.0e-6
  (f(eps) - f(-eps)) / (2.0 * eps)
}

///|
fn _cg_assert_close(
  label : String,
  expected : Double,
  got : Double,
) -> Unit raise {
  let tol = 1.0e-4
  if (expected - got).abs() > tol * (1.0 + expected.abs()) {
    fail("\{label}: expected \{expected}, got \{got}")
  }
}

///|
test "conv2d backward matches finite differences (valid)" {
  let a = of_array(_cg_fill(32, 1.0), [1, 4, 4, 2])
  let k = of_array(_cg_fill(24, 2.0), [2, 2, 2, 3])
  let y = conv2d(a, k, [1, 1], padding=@core.Padding::Valid)
  let g = of_array(_cg_grad(y.data.length(), 3.0), y.shape)
  let da = conv2d_backward_input(a, k, [1, 1], g)
  let dk = conv2d_backward_kernel(a, k, [1, 1], g)
  for i in 0..<a.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        conv2d(
          _cg_with(a, i, a.data[i] + d),
          k,
          [1, 1],
          padding=@core.Padding::Valid,
        ),
        g,
      )
    })
    _cg_assert_close("da[\{i}]", fd, da.data[i])
  }
  for i in 0..<k.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        conv2d(
          a,
          _cg_with(k, i, k.data[i] + d),
          [1, 1],
          padding=@core.Padding::Valid,
        ),
        g,
      )
    })
    _cg_assert_close("dk[\{i}]", fd, dk.data[i])
  }
}

///|
test "conv2d backward matches finite differences (same, stride 2)" {
  let a = of_array(_cg_fill(32, 4.0), [1, 4, 4, 2])
  let k = of_array(_cg_fill(54, 5.0), [3, 3, 2, 3])
  let y = conv2d(a, k, [2, 2], padding=@core.Padding::Same)
  let g = of_array(_cg_grad(y.data.length(), 6.0), y.shape)
  let da = conv2d_backward_input(a, k, [2, 2], g)
  let dk = conv2d_backward_kernel(a, k, [2, 2], g)
  for i in 0..<a.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        conv2d(
          _cg_with(a, i, a.data[i] + d),
          k,
          [2, 2],
          padding=@core.Padding::Same,
        ),
        g,
      )
    })
    _cg_assert_close("da[\{i}]", fd, da.data[i])
  }
  for i in 0..<k.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        conv2d(
          a,
          _cg_with(k, i, k.data[i] + d),
          [2, 2],
          padding=@core.Padding::Same,
        ),
        g,
      )
    })
    _cg_assert_close("dk[\{i}]", fd, dk.data[i])
  }
}

///|
test "conv1d backward matches finite differences" {
  let a = of_array(_cg_fill(20, 7.0), [1, 5, 4])
  let k = of_array(_cg_fill(36, 8.0), [3, 4, 3])
  let y = conv1d(a, k, [1], padding=@core.Padding::Valid)
  let g = of_array(_cg_grad(y.data.length(), 9.0), y.shape)
  let da = conv1d_backward_input(a, k, [1], g)
  let dk = conv1d_backward_kernel(a, k, [1], g)
  for i in 0..<a.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        conv1d(
          _cg_with(a, i, a.data[i] + d),
          k,
          [1],
          padding=@core.Padding::Valid,
        ),
        g,
      )
    })
    _cg_assert_close("1d da[\{i}]", fd, da.data[i])
  }
  for i in 0..<k.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        conv1d(
          a,
          _cg_with(k, i, k.data[i] + d),
          [1],
          padding=@core.Padding::Valid,
        ),
        g,
      )
    })
    _cg_assert_close("1d dk[\{i}]", fd, dk.data[i])
  }
}

///|
test "conv3d backward matches finite differences" {
  let a = of_array(_cg_fill(32, 10.0), [1, 2, 2, 2, 4])
  let k = of_array(_cg_fill(64, 11.0), [2, 2, 2, 4, 2])
  let y = conv3d(a, k, [1, 1, 1], padding=@core.Padding::Valid)
  let g = of_array(_cg_grad(y.data.length(), 12.0), y.shape)
  let da = conv3d_backward_input(a, k, [1, 1, 1], g)
  let dk = conv3d_backward_kernel(a, k, [1, 1, 1], g)
  for i in 0..<a.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        conv3d(
          _cg_with(a, i, a.data[i] + d),
          k,
          [1, 1, 1],
          padding=@core.Padding::Valid,
        ),
        g,
      )
    })
    _cg_assert_close("3d da[\{i}]", fd, da.data[i])
  }
  for i in 0..<k.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        conv3d(
          a,
          _cg_with(k, i, k.data[i] + d),
          [1, 1, 1],
          padding=@core.Padding::Valid,
        ),
        g,
      )
    })
    _cg_assert_close("3d dk[\{i}]", fd, dk.data[i])
  }
}

///|
test "dilated_conv2d backward matches finite differences" {
  let a = of_array(_cg_fill(50, 13.0), [1, 5, 5, 2])
  let k = of_array(_cg_fill(24, 14.0), [2, 2, 2, 3])
  let rate = [2, 2]
  let y = dilated_conv2d(a, k, [1, 1], rate, padding=@core.Padding::Valid)
  let g = of_array(_cg_grad(y.data.length(), 15.0), y.shape)
  let da = dilated_conv2d_backward_input(a, k, [1, 1], rate, g)
  let dk = dilated_conv2d_backward_kernel(a, k, [1, 1], rate, g)
  for i in 0..<a.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        dilated_conv2d(
          _cg_with(a, i, a.data[i] + d),
          k,
          [1, 1],
          rate,
          padding=@core.Padding::Valid,
        ),
        g,
      )
    })
    _cg_assert_close("dil da[\{i}]", fd, da.data[i])
  }
  for i in 0..<k.data.length() {
    let fd = _cg_fd(fn(d) raise {
      _cg_dot(
        dilated_conv2d(
          a,
          _cg_with(k, i, k.data[i] + d),
          [1, 1],
          rate,
          padding=@core.Padding::Valid,
        ),
        g,
      )
    })
    _cg_assert_close("dil dk[\{i}]", fd, dk.data[i])
  }
}

///|
test "dilated_conv3d with rate 1 equals conv3d" {
  // rate 1 must be a pure pass-through on both the forward and backward side;
  // this also pins the early return in `_downsample_kernel3d`.
  let a = of_array(_cg_fill(24, 21.0), [1, 3, 2, 2, 2])
  let k = of_array(_cg_fill(48, 22.0), [2, 2, 2, 2, 3])
  let rate = [1, 1, 1]
  let y = dilated_conv3d(a, k, [1, 1, 1], rate, padding=@core.Padding::Valid)
  let y_ref = conv3d(a, k, [1, 1, 1], padding=@core.Padding::Valid)
  assert_eq(y_ref.shape.length(), y.shape.length())
  for i in 0..<y.shape.length() {
    assert_eq(y_ref.shape[i], y.shape[i])
  }
  for i in 0..<y.data.length() {
    _cg_assert_close("dil3d y[\{i}]", y_ref.data[i], y.data[i])
  }
  let g = of_array(_cg_grad(y.data.length(), 23.0), y.shape)
  let da = dilated_conv3d_backward_input(a, k, [1, 1, 1], rate, g)
  let da_ref = conv3d_backward_input(a, k, [1, 1, 1], g)
  for i in 0..<da.data.length() {
    _cg_assert_close("dil3d da[\{i}]", da_ref.data[i], da.data[i])
  }
  let dk = dilated_conv3d_backward_kernel(a, k, [1, 1, 1], rate, g)
  let dk_ref = conv3d_backward_kernel(a, k, [1, 1, 1], g)
  for i in 0..<dk.data.length() {
    _cg_assert_close("dil3d dk[\{i}]", dk_ref.data[i], dk.data[i])
  }
}

///|
test "avg_pool2d backward matches finite differences" {
  let a = of_array(_cg_fill(32, 16.0), [1, 4, 4, 2])
  let y = avg_pool2d(a, [2, 2], [2, 2], padding=@core.Padding::Same)
  let g = of_array(_cg_grad(y.data.length(), 17.0), y.shape)
  let da = avg_pool2d_backward(@core.Padding::Same, a, [2, 2], [2, 2], g)
  for i in 0..<a.data.length() {
    let fd = _cg_fd(fn(_d) {
      _cg_dot(
        avg_pool2d(
          _cg_with(a, i, a.data[i] + _d),
          [2, 2],
          [2, 2],
          padding=@core.Padding::Same,
        ),
        g,
      )
    })
    _cg_assert_close("pool da[\{i}]", fd, da.data[i])
  }
}

///|
test "max_pool2d backward routes gradient to the argmax" {
  let a = of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], [1, 2, 2, 2])
  let y = max_pool2d(a, [2, 2], [2, 2], padding=@core.Padding::Valid)
  assert_eq(2, y.data.length())
  let g = of_array([1.0, 2.0], y.shape)
  let da = max_pool2d_backward(@core.Padding::Valid, a, [2, 2], [2, 2], g)
  // channel 0 max is 4 at (col=1, row=1); channel 1 max is 8 at the same place.
  let expected = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
  expected[6] = 1.0
  expected[7] = 2.0
  for i in 0..<expected.length() {
    _cg_assert_close("pool route[\{i}]", expected[i], da.data[i])
  }
  _cg_assert_close("pool mass preserved", 3.0, _cg_dot(da, ones(da.shape)))
}
