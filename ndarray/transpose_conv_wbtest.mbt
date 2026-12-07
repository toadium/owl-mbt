// Tests for transpose convolution: analytic values, static shapes, the
// conv/transpose-conv adjoint identity, argument validation, and central
// finite-difference gradient checks for every backward pass.
//
// The finite-difference checks are the important ones: they pin the backward
// passes to the forward pass instead of to hand-written constants, so a future
// edit to either side that breaks the pair cannot pass unnoticed.

///|
fn _tc_arr(data : Array[Double], shape : Array[Int32]) -> Ndarray raise {
  of_array(data, shape)
}

///|
fn _tc_fill(n : Int32, seed : Double) -> Array[Double] {
  let data = Array::make(n, 0.0)
  for i in 0..<n {
    data[i] = @math.sin(i.to_double() * 0.7 + seed)
  }
  data
}

///|
fn _tc_with(x : Ndarray, idx : Int32, v : Double) -> Ndarray {
  let data = x.data.copy()
  data[idx] = v
  { shape: x.shape.copy(), data, }
}

///|
fn _tc_dot(a : Ndarray, b : Ndarray) -> Double {
  let mut sum = 0.0
  for i in 0..<a.data.length() {
    sum = sum + a.data[i] * b.data[i]
  }
  sum
}

///|
fn _tc_assert_data(
  label : String,
  expected : Array[Double],
  got : Ndarray,
) -> Unit raise {
  if expected.length() != got.data.length() {
    fail("\{label}: length \{expected.length()} != \{got.data.length()}")
  }
  for i in 0..<expected.length() {
    if (expected[i] - got.data[i]).abs() > 1.0e-12 {
      fail("\{label}: at \{i} expected \{expected[i]}, got \{got.data[i]}")
    }
  }
}

///|
fn _tc_assert_shape(
  label : String,
  expected : Array[Int32],
  got : Ndarray,
) -> Unit raise {
  for i in 0..<expected.length() {
    if got.shape[i] != expected[i] {
      fail("\{label}: shape[\{i}] expected \{expected[i]}, got \{got.shape[i]}")
    }
  }
}

///|
fn _tc_assert_close(
  label : String,
  expected : Double,
  got : Double,
  tol : Double,
) -> Unit raise {
  if (expected - got).abs() > tol * (1.0 + expected.abs()) {
    fail("\{label}: expected \{expected}, got \{got}")
  }
}

///|
fn _tc_raises_invalid(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    @core.OwlError::InvalidArgument(_) => true
    _ => false
  } noraise {
    _ => false
  }
}

///|
test "transpose_conv1d analytic values" {
  let x = _tc_arr([1.0, 2.0, 3.0], [1, 3, 1])
  let k = _tc_arr([1.0, 0.0, 1.0], [3, 1, 1])
  let out = transpose_conv1d(x, k, [1], padding=@core.Padding::Valid)
  _tc_assert_shape("out", [1, 5, 1], out)
  _tc_assert_data("out", [1.0, 2.0, 4.0, 2.0, 3.0], out)
  let g = ones(out.shape)
  let gi = transpose_conv1d_backward_input(
    x,
    k,
    [1],
    g,
    padding=@core.Padding::Valid,
  )
  _tc_assert_shape("dx", [1, 3, 1], gi)
  _tc_assert_data("dx", [2.0, 2.0, 2.0], gi)
  let gk = transpose_conv1d_backward_kernel(
    x,
    k,
    [1],
    g,
    padding=@core.Padding::Valid,
  )
  _tc_assert_shape("dk", [3, 1, 1], gk)
  _tc_assert_data("dk", [6.0, 6.0, 6.0], gk)
}

///|
test "transpose_conv1d same padding is centred" {
  // With kernel 3 and stride 1 the left pad is 1, so the window is centred and
  // the two border outputs drop one term each.
  let x = _tc_arr([1.0, 2.0, 3.0], [1, 3, 1])
  let k = _tc_arr([1.0, 1.0, 1.0], [3, 1, 1])
  let out = transpose_conv1d(x, k, [1], padding=@core.Padding::Same)
  _tc_assert_shape("same out", [1, 3, 1], out)
  _tc_assert_data("same out", [3.0, 6.0, 5.0], out)
}

///|
test "transpose_conv2d analytic values" {
  let x = _tc_arr([1.0, 2.0, 3.0, 4.0], [1, 2, 2, 1])
  let k = _tc_arr([1.0, 0.0, 0.0, 1.0], [2, 2, 1, 1])
  let out = transpose_conv2d(x, k, [1, 1], padding=@core.Padding::Valid)
  _tc_assert_shape("out", [1, 3, 3, 1], out)
  _tc_assert_data("out", [1.0, 2.0, 0.0, 3.0, 5.0, 2.0, 0.0, 3.0, 4.0], out)
  let g = ones(out.shape)
  let gi = transpose_conv2d_backward_input(
    x,
    k,
    [1, 1],
    g,
    padding=@core.Padding::Valid,
  )
  _tc_assert_data("dx", [2.0, 2.0, 2.0, 2.0], gi)
  let gk = transpose_conv2d_backward_kernel(
    x,
    k,
    [1, 1],
    g,
    padding=@core.Padding::Valid,
  )
  _tc_assert_data("dk", [10.0, 10.0, 10.0, 10.0], gk)
}

///|
test "transpose_conv output shape follows padding rule" {
  let x = _tc_arr([1.0, 2.0], [1, 2, 1])
  let k = _tc_arr([1.0, 1.0, 1.0], [3, 1, 1])
  // Same: out = in * stride
  _tc_assert_shape(
    "1d same",
    [1, 4, 1],
    transpose_conv1d(x, k, [2], padding=@core.Padding::Same),
  )
  // Valid: out = (in - 1) * stride + k
  _tc_assert_shape(
    "1d valid",
    [1, 5, 1],
    transpose_conv1d(x, k, [2], padding=@core.Padding::Valid),
  )
  // kernel smaller than stride is legal: out = (in - 1) * stride + k
  let k2 = _tc_arr([1.0], [1, 1, 1])
  _tc_assert_shape(
    "1d valid k<s",
    [1, 3, 1],
    transpose_conv1d(x, k2, [2], padding=@core.Padding::Valid),
  )
  // 3D must use the transpose rule, not the conv rule (regression for 0.3.4)
  let x3 = _tc_arr([1.0, 2.0, 3.0, 4.0], [1, 2, 1, 2, 1])
  let k3 = _tc_arr([1.0, 1.0], [2, 1, 1, 1, 1])
  _tc_assert_shape(
    "3d valid",
    [1, 4, 1, 2, 1],
    transpose_conv3d(x3, k3, [2, 1, 1], padding=@core.Padding::Valid),
  )
  _tc_assert_shape(
    "3d same",
    [1, 4, 1, 2, 1],
    transpose_conv3d(x3, k3, [2, 1, 1], padding=@core.Padding::Same),
  )
}

///|
test "transpose_conv1d gradient matches finite differences" {
  let x = _tc_arr([0.5, -1.0, 2.0, 0.25, 1.5, -0.75], [1, 3, 2])
  let k = _tc_arr(_tc_fill(12, 1.0), [2, 2, 3])
  let out = transpose_conv1d(x, k, [2], padding=@core.Padding::Same)
  let gdata = Array::make(out.data.length(), 0.0)
  for i in 0..<gdata.length() {
    gdata[i] = @math.sin(i.to_double() * 0.41) * 0.75 + 0.15
  }
  let g = _tc_arr(gdata, out.shape)
  let eps = 1.0e-6
  let dx = transpose_conv1d_backward_input(
    x,
    k,
    [2],
    g,
    padding=@core.Padding::Same,
  )
  for i in 0..<x.data.length() {
    let lp = _tc_dot(
      transpose_conv1d(
        _tc_with(x, i, x.data[i] + eps),
        k,
        [2],
        padding=@core.Padding::Same,
      ),
      g,
    )
    let lm = _tc_dot(
      transpose_conv1d(
        _tc_with(x, i, x.data[i] - eps),
        k,
        [2],
        padding=@core.Padding::Same,
      ),
      g,
    )
    _tc_assert_close("dx[\{i}]", (lp - lm) / (2.0 * eps), dx.data[i], 1.0e-4)
  }
  let dk = transpose_conv1d_backward_kernel(
    x,
    k,
    [2],
    g,
    padding=@core.Padding::Same,
  )
  for i in 0..<k.data.length() {
    let lp = _tc_dot(
      transpose_conv1d(
        x,
        _tc_with(k, i, k.data[i] + eps),
        [2],
        padding=@core.Padding::Same,
      ),
      g,
    )
    let lm = _tc_dot(
      transpose_conv1d(
        x,
        _tc_with(k, i, k.data[i] - eps),
        [2],
        padding=@core.Padding::Same,
      ),
      g,
    )
    _tc_assert_close("dk[\{i}]", (lp - lm) / (2.0 * eps), dk.data[i], 1.0e-4)
  }
}

///|
test "transpose_conv2d gradient matches finite differences" {
  let x = _tc_arr(
    [
      0.5, -0.2, 1.0, 0.3, -0.7, 0.9, 0.4, 0.1, -1.0, 0.6, 0.2, -0.3, 0.8, -0.5,
      0.7, 0.15, -0.9, 0.35,
    ],
    [1, 3, 3, 2],
  )
  let k = _tc_arr(_tc_fill(24, 2.0), [2, 2, 2, 3])
  let out = transpose_conv2d(x, k, [2, 2], padding=@core.Padding::Valid)
  // deterministic, non-uniform upstream gradient
  let gdata = Array::make(out.data.length(), 0.0)
  for i in 0..<gdata.length() {
    gdata[i] = @math.sin(i.to_double() * 0.37) + 0.25
  }
  let g = _tc_arr(gdata, out.shape)
  let eps = 1.0e-6
  let dx = transpose_conv2d_backward_input(
    x,
    k,
    [2, 2],
    g,
    padding=@core.Padding::Valid,
  )
  for i in 0..<x.data.length() {
    let lp = _tc_dot(
      transpose_conv2d(
        _tc_with(x, i, x.data[i] + eps),
        k,
        [2, 2],
        padding=@core.Padding::Valid,
      ),
      g,
    )
    let lm = _tc_dot(
      transpose_conv2d(
        _tc_with(x, i, x.data[i] - eps),
        k,
        [2, 2],
        padding=@core.Padding::Valid,
      ),
      g,
    )
    _tc_assert_close("dx[\{i}]", (lp - lm) / (2.0 * eps), dx.data[i], 1.0e-4)
  }
  let dk = transpose_conv2d_backward_kernel(
    x,
    k,
    [2, 2],
    g,
    padding=@core.Padding::Valid,
  )
  for i in 0..<k.data.length() {
    let lp = _tc_dot(
      transpose_conv2d(
        x,
        _tc_with(k, i, k.data[i] + eps),
        [2, 2],
        padding=@core.Padding::Valid,
      ),
      g,
    )
    let lm = _tc_dot(
      transpose_conv2d(
        x,
        _tc_with(k, i, k.data[i] - eps),
        [2, 2],
        padding=@core.Padding::Valid,
      ),
      g,
    )
    _tc_assert_close("dk[\{i}]", (lp - lm) / (2.0 * eps), dk.data[i], 1.0e-4)
  }
}

///|
test "transpose_conv3d gradient matches finite differences" {
  let x = _tc_arr(
    [
      0.5, -0.3, 1.0, 0.2, -0.6, 0.8, 0.4, 0.1, 0.9, -0.2, 0.3, -0.7, 0.6, 0.25,
      -0.4, 0.55,
    ],
    [1, 2, 2, 2, 2],
  )
  let k = _tc_arr(_tc_fill(32, 3.0), [2, 2, 2, 2, 2])
  let out = transpose_conv3d(x, k, [2, 2, 2], padding=@core.Padding::Same)
  let gdata = Array::make(out.data.length(), 0.0)
  for i in 0..<gdata.length() {
    gdata[i] = @math.cos(i.to_double() * 0.21) * 0.5 + 0.1
  }
  let g = _tc_arr(gdata, out.shape)
  let eps = 1.0e-6
  let dx = transpose_conv3d_backward_input(
    x,
    k,
    [2, 2, 2],
    g,
    padding=@core.Padding::Same,
  )
  for i in 0..<x.data.length() {
    let lp = _tc_dot(
      transpose_conv3d(
        _tc_with(x, i, x.data[i] + eps),
        k,
        [2, 2, 2],
        padding=@core.Padding::Same,
      ),
      g,
    )
    let lm = _tc_dot(
      transpose_conv3d(
        _tc_with(x, i, x.data[i] - eps),
        k,
        [2, 2, 2],
        padding=@core.Padding::Same,
      ),
      g,
    )
    _tc_assert_close("dx[\{i}]", (lp - lm) / (2.0 * eps), dx.data[i], 1.0e-4)
  }
  let dk = transpose_conv3d_backward_kernel(
    x,
    k,
    [2, 2, 2],
    g,
    padding=@core.Padding::Same,
  )
  for i in 0..<k.data.length() {
    let lp = _tc_dot(
      transpose_conv3d(
        x,
        _tc_with(k, i, k.data[i] + eps),
        [2, 2, 2],
        padding=@core.Padding::Same,
      ),
      g,
    )
    let lm = _tc_dot(
      transpose_conv3d(
        x,
        _tc_with(k, i, k.data[i] - eps),
        [2, 2, 2],
        padding=@core.Padding::Same,
      ),
      g,
    )
    _tc_assert_close("dk[\{i}]", (lp - lm) / (2.0 * eps), dk.data[i], 1.0e-4)
  }
}

///|
test "transpose_conv2d is the adjoint of conv2d" {
  // <conv2d(a, K), g> == <a, transpose_conv2d(g, K^T)> with stride 1 / Valid.
  let a = _tc_arr(
    [0.5, -1.0, 2.0, 0.25, 1.5, -0.75, 0.3, 0.6, -0.2, 0.9, -0.4, 0.1],
    [1, 3, 2, 2],
  )
  let k = _tc_arr(_tc_fill(24, 4.0), [2, 2, 2, 3])
  let y = conv2d(a, k, [1, 1], padding=@core.Padding::Valid)
  let gdata = Array::make(y.data.length(), 0.0)
  for i in 0..<gdata.length() {
    gdata[i] = @math.sin(i.to_double() * 0.53) + 0.2
  }
  let g = _tc_arr(gdata, y.shape)
  let lhs = _tc_dot(y, g)
  let k_swapped = transpose(k, axis=[0, 1, 3, 2])
  let t = transpose_conv2d(g, k_swapped, [1, 1], padding=@core.Padding::Valid)
  _tc_assert_shape("adjoint input shape", a.shape, t)
  _tc_assert_close("adjoint identity", lhs, _tc_dot(a, t), 1.0e-12)
}

///|
test "transpose_conv rejects malformed arguments" {
  let x = _tc_arr([1.0, 2.0, 3.0], [1, 3, 1])
  let k = _tc_arr([1.0, 0.0, 1.0], [3, 1, 1])
  let out = transpose_conv1d(x, k, [1], padding=@core.Padding::Valid)
  // wrong input rank
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = transpose_conv1d(_tc_arr([1.0, 2.0], [2, 1]), k, [1])
    }),
  )
  // wrong stride length
  assert_true(
    _tc_raises_invalid(fn() raise { let _ = transpose_conv1d(x, k, [1, 1]) }),
  )
  // non-positive stride
  assert_true(
    _tc_raises_invalid(fn() raise { let _ = transpose_conv1d(x, k, [0]) }),
  )
  // channel mismatch
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = transpose_conv1d(
        x,
        _tc_arr([1.0, 1.0, 1.0, 1.0, 1.0, 1.0], [3, 2, 1]),
        [1],
      )
    }),
  )
  // output_grad shape mismatch
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = transpose_conv1d_backward_input(
        x,
        k,
        [1],
        _tc_arr([1.0, 1.0], [1, 2, 1]),
        padding=@core.Padding::Valid,
      )
    }),
  )
  // kernel with the wrong rank
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = transpose_conv1d(x, _tc_arr([1.0, 0.0, 1.0], [1, 3, 1, 1]), [1])
    }),
  )
  // output_grad with the wrong rank
  assert_true(
    _tc_raises_invalid(fn() raise {
      let _ = transpose_conv1d_backward_input(
        x,
        k,
        [1],
        _tc_arr([1.0, 1.0, 1.0], [1, 3, 1, 1]),
      )
    }),
  )
  // reshape now rejects an explicit shape with a different element count
  assert_true(_tc_raises_invalid(fn() raise { let _ = reshape(out, [2, 2]) }))
  assert_true(
    _tc_raises_invalid(fn() raise { let _ = reshape(x, [2, -1, -1]) }),
  )
}
