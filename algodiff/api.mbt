///|
/// Derivative of f (scalar -> scalar) at x, forward AD.
/// Returns (primal, tangent).
pub fn diff_prime(f : (T) -> T raise, x : T) -> (T, T) raise {
  if !is_float(x) {
    raise @core.OwlError::InvalidArgument("diff: input must be a scalar")
  }
  let x_df = make_forward(x, pack_flt(1.0), tag())
  let y = f(x_df)
  (primal(y), tangent(y))
}

///|
/// Derivative of f (scalar -> scalar) at x, forward AD.
pub fn diff(f : (T) -> T raise, x : T) -> T raise {
  let (_, t) = diff_prime(f, x)
  t
}

///|
/// Gradient of f (vector -> scalar) at x, reverse AD.
/// Returns (primal, gradient).
pub fn grad_prime(f : (T) -> T raise, x : T) -> (T, T) raise {
  let x_dr = make_reverse(x, tag())
  let y = f(x_dr)
  if !is_float(y) {
    raise @core.OwlError::InvalidArgument("grad: output must be a scalar")
  }
  reverse_reset(y)
  reverse_push(pack_flt(1.0), y)
  (primal(y), adjval(x_dr))
}

///|
/// Gradient of f (vector -> scalar) at x, reverse AD.
pub fn grad(f : (T) -> T raise, x : T) -> T raise {
  let (_, g) = grad_prime(f, x)
  g
}

///|
/// Jacobian-vector product of f (vector -> vector) at x along v, forward AD.
/// Returns (primal, jvp).
pub fn jacobianv_prime(f : (T) -> T raise, x : T, v : T) -> (T, T) raise {
  if shape(x) != shape(v) {
    raise @core.OwlError::InvalidArgument(
      "jacobianv: vector dimension mismatch",
    )
  }
  let x_df = make_forward(x, v, tag())
  let y = f(x_df)
  (primal(y), tangent(y))
}

///|
/// Jacobian-vector product of f (vector -> vector) at x along v, forward AD.
pub fn jacobianv(f : (T) -> T raise, x : T, v : T) -> T raise {
  let (_, t) = jacobianv_prime(f, x, v)
  t
}

///|
/// Transposed Jacobian-vector product of f (vector -> vector) at x along v, backward AD.
/// Returns (primal, jtv).
pub fn jacobianTv_prime(f : (T) -> T raise, x : T, v : T) -> (T, T) raise {
  let x_dr = make_reverse(x, tag())
  let y = f(x_dr)
  if shape(y) != shape(v) {
    raise @core.OwlError::InvalidArgument(
      "jacobianTv: vector dimension mismatch",
    )
  }
  reverse_reset(y)
  reverse_push(v, y)
  (primal(y), adjval(x_dr))
}

///|
/// Transposed Jacobian-vector product of f (vector -> vector) at x along v, backward AD.
pub fn jacobianTv(f : (T) -> T raise, x : T, v : T) -> T raise {
  let (_, t) = jacobianTv_prime(f, x, v)
  t
}

///|
/// Jacobian of f (row vector -> row vector) at x.
/// Returns (primal, jacobian).
///
/// Requires input and output to be 2D row vectors of shape `[1, n]` and
/// `[1, m]`; for 3D+ inputs only the second dimension is used and higher
/// dimensions are ignored. The jacobian has shape `[m, n]` (outputs x inputs),
/// matching `Owl`.
///
/// 1-D inputs are rejected: the old fallback silently used `1` for `m`/`n`,
/// which then built a `[1, 1]` basis vector and failed inside `jacobianv` with
/// an unrelated dimension-mismatch error. Wrap a 1-D point with
/// `reshape([1, n])` instead.
pub fn jacobian_prime(f : (T) -> T raise, x : T) -> (T, T) raise {
  let y = f(x)
  let y_shape = shape(y)
  let x_shape = shape(x)
  if y_shape.length() < 2 || x_shape.length() < 2 {
    raise @core.OwlError::InvalidArgument(
      "jacobian_prime: expects [1, n] / [1, m] inputs; reshape 1-D points first",
    )
  }
  let m = y_shape[1]
  let n = x_shape[1]
  let jvps : Array[T] = []
  if m > n {
    // One JVP per input basis vector: the columns of J, stacked as J^T.
    for i in 0..<n {
      let v_arr = @ndarray.zeros([1, n])
      @ndarray.set(v_arr, [0, i], 1.0)
      let jvp = jacobianv(f, x, Arr(v_arr))
      jvps.push(jvp)
    }
  } else {
    // One JTV per output basis vector: the rows of J.
    for i in 0..<m {
      let v_arr = @ndarray.zeros([1, m])
      @ndarray.set(v_arr, [0, i], 1.0)
      let jtv = jacobianTv(f, x, Arr(v_arr))
      jvps.push(jtv)
    }
  }
  let z = if m > n {
    transpose(concatenate(jvps, axis=0))
  } else {
    concatenate(jvps, axis=0)
  }
  (primal(y), z)
}

///|
/// Jacobian of f (row vector -> row vector) at x.
pub fn jacobian(f : (T) -> T raise, x : T) -> T raise {
  let (_, j) = jacobian_prime(f, x)
  j
}

///|
/// Hessian of f (vector -> scalar) at x.
///
/// Takes either a 1-D point of shape `[n]` or a `[1, n]` row vector and always
/// returns an `[n, n]` matrix with `H[i][j] = d^2 f / dx_i dx_j`. The 1-D form is
/// the natural one in an optimisation loop; the row form is accepted because
/// the rest of the package (`jacobian`, `softmax`) speaks in row vectors.
///
/// **Method.** Each column is a central difference of the analytic gradient:
/// `H[:, j] = (grad f(x + h_j e_j) - grad f(x - h_j e_j)) / (2 h_j)` with
/// `h_j = 1e-5 * (1 + |x_j|)`. The gradient itself comes from reverse-mode AD,
/// so the only error is the O(h^2) truncation of the difference (measured
/// ~1e-9 on the bodies in `hessian_diff_test.mbt`) plus roundoff; the cost is
/// `2n` gradient evaluations.
///
/// **Why not nested AD.** The earlier implementation was `jacobian(grad(f), x)`,
/// i.e. reverse over reverse, and its docstring warned that results "may be
/// unreliable". The 0.3.35 audit turned that warning into a measurement: any
/// body whose second derivative runs through an array-reducing or concatenating
/// op came back with the second-order term silently dropped — `sum((concat(x,
/// x))^2)` returned a zero Hessian instead of `4I`, and `(sum(x, axis=0))^2`
/// returned `0` instead of `2J`. Both are now pinned by tests, and this numeric
/// Hessian is the shipped answer: a small, documented O(h^2) error beats a
/// silent wrong value. Restoring exact second order needs adjoints whose
/// cotangents stay AD nodes, which is a larger refactor (tracked in the ledger).
pub fn hessian(f : (T) -> T raise, x : T) -> T raise {
  let xs = shape(x)
  let n = if xs.length() == 1 {
    xs[0]
  } else if xs.length() == 2 {
    xs[1]
  } else {
    raise @core.OwlError::InvalidArgument(
      "hessian: expects a 1-D point or a [1, n] row vector",
    )
  }
  if n == 0 {
    return pack_arr(@ndarray.zeros([0, 0]))
  }
  let base = unpack_arr(primal_(x)).data
  let flat : Array[Double] = []
  for i in 0..<n {
    flat.push(base[i])
  }
  let cols : Array[T] = []
  for j in 0..<n {
    let h = 1.0e-5 * (1.0 + flat[j].abs())
    let plus = flat.copy()
    plus[j] = plus[j] + h
    let minus = flat.copy()
    minus[j] = minus[j] - h
    let gp = grad(f, pack_arr(@ndarray.of_array(plus, xs)))
    let gm = grad(f, pack_arr(@ndarray.of_array(minus, xs)))
    cols.push(reshape(mul_scalar(sub(gp, gm), 1.0 / (2.0 * h)), [n, 1]))
  }
  concatenate(cols, axis=1)
}

///|
/// Hessian of f, returns (primal, hessian).
pub fn hessian_prime(f : (T) -> T raise, x : T) -> (T, T) raise {
  (f(x), hessian(f, x))
}
