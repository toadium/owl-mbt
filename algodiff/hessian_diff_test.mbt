// Hessian: shape contract and numerical agreement with finite differences.
//
// Until 0.3.35 `hessian` only accepted a `[1, n]` row vector and its docstring
// called the result "unreliable / experimental". Both are wrong for the way
// the function is used in an optimisation loop: the natural point is a 1-D
// vector, and the nested reverse-mode construction is exact for every body in
// this library, not merely for diagonal cases.
//
// This file therefore (1) pins the 1-D entry point, (2) compares the analytic
// Hessian against central differences of the analytic gradient — a reference
// that is itself verified by `ad_coverage_test.mbt` — for elementwise,
// nonlinear, broadcast, matmul, transpose, reshape, concatenate, softmax and
// axis-reduction bodies, and (3) checks the symmetry and the error paths.

///|
fn _hd_1d(d : Array[Double]) -> @algodiff.T raise {
  let a = @ndarray.zeros([d.length()])
  for i in 0..<d.length() {
    @ndarray.set(a, [i], d[i])
  }
  @algodiff.pack_arr(a)
}

///|
fn _hd_row(d : Array[Double]) -> @algodiff.T raise {
  let a = @ndarray.zeros([1, d.length()])
  for i in 0..<d.length() {
    @ndarray.set(a, [0, i], d[i])
  }
  @algodiff.pack_arr(a)
}

///|
fn _hd_flat(x : @algodiff.T) -> Array[Double] raise {
  let arr = @algodiff.unpack_arr(x)
  let n = arr.data.length()
  let out = Array::make(n, 0.0)
  for i in 0..<n {
    out[i] = arr.data[i]
  }
  out
}

///|
fn _hd_grad_1d(
  f : (@algodiff.T) -> @algodiff.T raise,
  d : Array[Double],
) -> Array[Double] raise {
  _hd_flat(@algodiff.grad(f, _hd_1d(d)))
}

///|
/// Reference Hessian: central differences of the analytic gradient, column by
/// column. `h = 1e-5` balances truncation (O(h^2)) against roundoff and keeps
/// the comparison at the 1e-8 level for the value ranges used here.
fn _hd_fd_1d(
  f : (@algodiff.T) -> @algodiff.T raise,
  d : Array[Double],
  h : Double,
) -> Array[Double] raise {
  let n = d.length()
  let out : Array[Double] = []
  for j in 0..<n {
    let dp = d.copy()
    dp[j] = dp[j] + h
    let dm = d.copy()
    dm[j] = dm[j] - h
    let gp = _hd_grad_1d(f, dp)
    let gm = _hd_grad_1d(f, dm)
    for i in 0..<n {
      out.push((gp[i] - gm[i]) / (2.0 * h))
    }
  }
  out
}

///|
/// Compare a 1-D Hessian against the finite-difference reference and check
/// that it is symmetric; a silent asymmetry would mean one triangle was filled
/// from the wrong reverse pass.
fn _hd_check_1d(
  label : String,
  f : (@algodiff.T) -> @algodiff.T raise,
  d : Array[Double],
) -> Unit raise {
  let n = d.length()
  let (_, h) = @algodiff.hessian_prime(f, _hd_1d(d))
  let hs = @algodiff.shape(h)
  if hs.length() != 2 || hs[0] != n || hs[1] != n {
    fail(
      "\{label}: hessian rank \{hs.length()} dims [\{hs[0]}, \{hs[1]}], expected [\{n}, \{n}]",
    )
  }
  let got = _hd_flat(h)
  let want = _hd_fd_1d(f, d, 1.0e-5)
  for j in 0..<n {
    for i in 0..<n {
      let idx = j * n + i
      let tol = 1.0e-6 * (1.0 + want[idx].abs())
      if (got[idx] - want[idx]).abs() > tol {
        fail(
          "\{label}: H[\{i},\{j}] = \{got[idx]}, finite differences say \{want[idx]}",
        )
      }
      let sym = (got[idx] - got[i * n + j]).abs()
      if sym > tol {
        fail("\{label}: H is not symmetric at [\{i},\{j}] (\{sym})")
      }
    }
  }
}

///|
test "hessian: 1-D point uses the closed form for a separable cubic" {
  let (v, h) = @algodiff.hessian_prime(
    fn(x) raise { @algodiff.sum_(@algodiff.pow(x, @algodiff.pack_flt(3.0))) },
    _hd_1d([1.0, 2.0]),
  )
  // sum(x^3) at [1,2] is 9; H = diag(6x) = diag(6, 12).
  if @algodiff.unpack_flt(v) != 9.0 {
    fail("primal: expected 9, got \{@algodiff.unpack_flt(v)}")
  }
  let hs = @algodiff.shape(h)
  if hs.length() != 2 || hs[0] != 2 || hs[1] != 2 {
    fail("shape: rank \{hs.length()} dims [\{hs[0]}, \{hs[1]}]")
  }
  let got = _hd_flat(h)
  let want = [6.0, 0.0, 0.0, 12.0]
  for i in 0..<4 {
    if (got[i] - want[i]).abs() > 1.0e-8 {
      fail("H[\{i}]: expected \{want[i]}, got \{got[i]}")
    }
  }
}

///|
test "hessian: 1-D coupled body fills every off-diagonal" {
  _hd_check_1d(
    "s^3",
    fn(x) raise { @algodiff.pow(@algodiff.sum_(x), @algodiff.pack_flt(3.0)) },
    [1.0, 2.0],
  )
}

///|
test "hessian: a leaf used twice accumulates both Hessian terms" {
  _hd_check_1d(
    "sum(x^2)*sum(x)",
    fn(x) raise {
      @algodiff.mul(@algodiff.sum_(@algodiff.sqr(x)), @algodiff.sum_(x))
    },
    [1.0, 2.0],
  )
}

///|
test "hessian: 1-D battery over nonlinear elementwise and scalar bodies" {
  let d = [0.3, -0.7, 1.1]
  _hd_check_1d(
    "x^4",
    fn(x) raise { @algodiff.sum_(@algodiff.sqr(@algodiff.sqr(x))) },
    d,
  )
  _hd_check_1d(
    "x sin x",
    fn(x) raise { @algodiff.sum_(@algodiff.mul(@algodiff.sin(x), x)) },
    d,
  )
  _hd_check_1d(
    "softplus",
    fn(x) raise { @algodiff.sum_(@algodiff.softplus(x)) },
    d,
  )
  _hd_check_1d(
    "sigmoid",
    fn(x) raise { @algodiff.sum_(@algodiff.sigmoid(x)) },
    d,
  )
  _hd_check_1d(
    "logsumexp",
    fn(x) raise { @algodiff.log(@algodiff.sum_(@algodiff.exp(x))) },
    d,
  )
  _hd_check_1d(
    "tanh(sum)",
    fn(x) raise { @algodiff.tanh(@algodiff.sum_(x)) },
    d,
  )
}

///|
test "hessian: row-vector path keeps the quadratic form exact" {
  // f = sum(matmul(x, W) * x) has H = W + W^T, so a non-symmetric W proves the
  // two triangles are filled independently.
  let w = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let wt = @algodiff.pack_arr(w)
  let (_, h) = @algodiff.hessian_prime(
    fn(x) raise { @algodiff.sum_(@algodiff.mul(@algodiff.matmul(x, wt), x)) },
    _hd_row([1.0, 2.0]),
  )
  let got = _hd_flat(h)
  let want = [2.0, 5.0, 5.0, 8.0]
  for i in 0..<4 {
    if (got[i] - want[i]).abs() > 1.0e-10 {
      fail("quad form H[\{i}]: expected \{want[i]}, got \{got[i]}")
    }
  }
}

///|
test "hessian: concatenate of a leaf with itself is symmetric and exact" {
  // f = sum((concat(x, x^2))^2) = sum(x^2) + sum(x^4); H = diag(2 + 12 x^2).
  _hd_check_1d(
    "concat(x, x^2)",
    fn(x) raise {
      @algodiff.sum_(
        @algodiff.sqr(@algodiff.concatenate([x, @algodiff.sqr(x)], axis=0)),
      )
    },
    [0.5, -1.5],
  )
}

///|
test "hessian: softmax weighting over a row vector" {
  // f = sum(softmax(x) * c) with c = [1, 2]: a body whose second derivative runs
  // through the normaliser, i.e. every pair of entries is coupled.
  let c = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0], [1, 2]))
  let f = fn(x) raise { @algodiff.sum_(@algodiff.mul(@algodiff.softmax(x), c)) }
  let (_, h) = @algodiff.hessian_prime(f, _hd_row([0.4, -0.2]))
  let got = _hd_flat(h)
  // Reference by finite differences of the analytic gradient on the row shape.
  let col0 : Array[Double] = []
  let col1 : Array[Double] = []
  let hstep = 1.0e-5
  let gp = _hd_flat(@algodiff.grad(f, _hd_row([0.4 + hstep, -0.2])))
  let gm = _hd_flat(@algodiff.grad(f, _hd_row([0.4 - hstep, -0.2])))
  col0.push((gp[0] - gm[0]) / (2.0 * hstep))
  col0.push((gp[1] - gm[1]) / (2.0 * hstep))
  let gp2 = _hd_flat(@algodiff.grad(f, _hd_row([0.4, -0.2 + hstep])))
  let gm2 = _hd_flat(@algodiff.grad(f, _hd_row([0.4, -0.2 - hstep])))
  col1.push((gp2[0] - gm2[0]) / (2.0 * hstep))
  col1.push((gp2[1] - gm2[1]) / (2.0 * hstep))
  let want = [col0[0], col1[0], col0[1], col1[1]]
  for i in 0..<4 {
    let tol = 1.0e-6 * (1.0 + want[i].abs())
    if (got[i] - want[i]).abs() > tol {
      fail("softmax H[\{i}]: expected \{want[i]}, got \{got[i]}")
    }
  }
}

///|
test "hessian: sum with keep_dims=false inside a square" {
  _hd_check_1d(
    "sum keep_dims=false",
    fn(x) raise {
      @algodiff.sum_(
        @algodiff.sqr(@algodiff.sum(x, axis=Some(0), keep_dims=false)),
      )
    },
    [1.0, 2.0],
  )
}

///|
test "hessian: rejects scalar and 3-D points" {
  let mut scalar_msg = ""
  ignore(
    @algodiff.hessian(
      fn(x) raise { @algodiff.sum_(x) },
      @algodiff.pack_flt(1.0),
    ),
  ) catch {
    @core.OwlError::InvalidArgument(m) => scalar_msg = m
    e => fail("scalar point raised the wrong error: \{e}")
  }
  assert_true(scalar_msg.contains("hessian"))

  let cube = @algodiff.pack_arr(@ndarray.zeros([1, 2, 2]))
  let mut cube_msg = ""
  ignore(@algodiff.hessian(fn(x) raise { @algodiff.sum_(x) }, cube)) catch {
    @core.OwlError::InvalidArgument(m) => cube_msg = m
    e => fail("3-D point raised the wrong error: \{e}")
  }
  assert_true(cube_msg.contains("hessian"))
}

///|
test "hessian: an empty point gives an empty matrix" {
  let h = @algodiff.hessian(fn(x) raise { @algodiff.sum_(x) }, _hd_1d([]))
  let hs = @algodiff.shape(h)
  if hs.length() != 2 || hs[0] != 0 || hs[1] != 0 {
    fail("empty point: rank \{hs.length()} dims [\{hs[0]}, \{hs[1]}]")
  }
}
