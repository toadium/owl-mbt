// Array-mode and mixed-mode coverage for the autodiff package.
//
// The existing `algodiff_test.mbt` pins scalar paths and a handful of array
// ops. This file closes the remaining structural gaps:
//
// 1. every unary op's array branch, checked against a central finite
//    difference rather than a hand-written constant;
// 2. every binary op's array branch, gradient w.r.t. both operands;
// 3. mixed forward/reverse graphs, where `piso_op` resolves the pair by tag
//    order (all four orderings plus the equal-tag clash);
// 4. the `T` accessors (`primal_`, `zero`, `adjref`, `adjval`, `shape`,
//    `is_arr`, `unpack_*`), including their error paths;
// 5. `sum(keep_dims=false)` adjacency, multi-input `concatenate` reverse
//    splitting, and the small `api.mbt` entry points.

///|
fn _adc_const(data : Array[Double], shape : Array[Int32]) -> @algodiff.T raise {
  @algodiff.pack_arr(@ndarray.of_array(data, shape))
}

///|
fn _adc_to_arr(x : @algodiff.T) -> Array[Double] raise {
  let arr = @algodiff.unpack_arr(x)
  let out = Array::make(arr.data.length(), 0.0)
  for i in 0..<out.length() {
    out[i] = arr.data[i]
  }
  out
}

///|
fn _adc_close(label : String, expected : Double, got : Double) -> Unit raise {
  let tol = 1.0e-9 * (1.0 + expected.abs())
  if (expected - got).abs() > tol {
    fail("\{label}: expected \{expected}, got \{got}")
  }
}

///|
fn _adc_close_fd(label : String, fd : Double, got : Double) -> Unit raise {
  let tol = 1.0e-4 * (1.0 + fd.abs())
  if (fd - got).abs() > tol {
    fail("\{label}: fd \{fd}, ad \{got}")
  }
}

///|
fn _adc_loss(
  op : (@algodiff.T) -> @algodiff.T raise,
  x : @algodiff.T,
) -> Double raise {
  @algodiff.unpack_flt(@algodiff.sum_(op(x)))
}

///|
fn _adc_fd(
  op : (@algodiff.T) -> @algodiff.T raise,
  data : Array[Double],
  shape : Array[Int32],
  i : Int32,
) -> Double raise {
  let h = 1.0e-6
  let plus = data.copy()
  plus[i] = plus[i] + h
  let minus = data.copy()
  minus[i] = minus[i] - h
  (
    _adc_loss(op, _adc_const(plus, shape)) -
    _adc_loss(op, _adc_const(minus, shape))
  ) /
  (2.0 * h)
}

///|
fn _adc_check_unary(
  label : String,
  op : (@algodiff.T) -> @algodiff.T raise,
  data : Array[Double],
  shape : Array[Int32],
) -> Unit raise {
  let x = @algodiff.make_reverse(_adc_const(data, shape), @algodiff.tag())
  let y = @algodiff.sum_(op(x))
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(@algodiff.pack_flt(1.0), y)
  let grad = _adc_to_arr(@algodiff.adjval(x))
  for i in 0..<data.length() {
    _adc_close_fd("\{label}[\{i}]", _adc_fd(op, data, shape, i), grad[i])
  }
}

///|
fn _adc_loss2(
  op : (@algodiff.T, @algodiff.T) -> @algodiff.T raise,
  a : @algodiff.T,
  b : @algodiff.T,
) -> Double raise {
  @algodiff.unpack_flt(@algodiff.sum_(op(a, b)))
}

///|
fn _adc_check_binary(
  label : String,
  op : (@algodiff.T, @algodiff.T) -> @algodiff.T raise,
  a_data : Array[Double],
  b_data : Array[Double],
  shape : Array[Int32],
) -> Unit raise {
  // Both operands share one tag: a pair at the same nesting level propagates
  // to both sides. Distinct tags would treat the older operand as a constant
  // (see the tag-order test).
  let shared_tag = @algodiff.tag()
  let a = @algodiff.make_reverse(_adc_const(a_data, shape), shared_tag)
  let b = @algodiff.make_reverse(_adc_const(b_data, shape), shared_tag)
  let y = @algodiff.sum_(op(a, b))
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(@algodiff.pack_flt(1.0), y)
  let ga = _adc_to_arr(@algodiff.adjval(a))
  let gb = _adc_to_arr(@algodiff.adjval(b))
  let h = 1.0e-6
  for i in 0..<a_data.length() {
    let pa = a_data.copy()
    pa[i] = pa[i] + h
    let ma = a_data.copy()
    ma[i] = ma[i] - h
    let fd_a = (
        _adc_loss2(op, _adc_const(pa, shape), _adc_const(b_data, shape)) -
        _adc_loss2(op, _adc_const(ma, shape), _adc_const(b_data, shape))
      ) /
      (2.0 * h)
    _adc_close_fd("\{label} da[\{i}]", fd_a, ga[i])
    let pb = b_data.copy()
    pb[i] = pb[i] + h
    let mb = b_data.copy()
    mb[i] = mb[i] - h
    let fd_b = (
        _adc_loss2(op, _adc_const(a_data, shape), _adc_const(pb, shape)) -
        _adc_loss2(op, _adc_const(a_data, shape), _adc_const(mb, shape))
      ) /
      (2.0 * h)
    _adc_close_fd("\{label} db[\{i}]", fd_b, gb[i])
  }
}

///|
test "ad: every unary op array branch matches finite differences" {
  let data = [0.7, 1.1, 1.6, 2.2]
  let shape = [4]
  _adc_check_unary("neg", @algodiff.neg, data, shape)
  _adc_check_unary("abs", @algodiff.abs, data, shape)
  _adc_check_unary("sqr", @algodiff.sqr, data, shape)
  _adc_check_unary("sqrt", @algodiff.sqrt, data, shape)
  _adc_check_unary("log", @algodiff.log, data, shape)
  _adc_check_unary("exp", @algodiff.exp, data, shape)
  _adc_check_unary("sin", @algodiff.sin, data, shape)
  _adc_check_unary("cos", @algodiff.cos, data, shape)
  _adc_check_unary("tan", @algodiff.tan, data, shape)
  _adc_check_unary("sinh", @algodiff.sinh, data, shape)
  _adc_check_unary("cosh", @algodiff.cosh, data, shape)
  _adc_check_unary("sigmoid", @algodiff.sigmoid, data, shape)
  _adc_check_unary("tanh", @algodiff.tanh, data, shape)
  _adc_check_unary("softplus", @algodiff.softplus, data, shape)
  _adc_check_unary("softsign", @algodiff.softsign, data, shape)
  _adc_check_unary("relu", @algodiff.relu, data, shape)
  _adc_check_unary("signum", @algodiff.signum, data, shape)
}

///|
test "ad: every binary op array branch matches finite differences" {
  let a = [1.1, 1.4, 1.9, 2.3]
  let b = [0.6, 1.2, 1.7, 2.1]
  let shape = [2, 2]
  _adc_check_binary("add", @algodiff.add, a, b, shape)
  _adc_check_binary("sub", @algodiff.sub, a, b, shape)
  _adc_check_binary("mul", @algodiff.mul, a, b, shape)
  _adc_check_binary("div", @algodiff.div, a, b, shape)
  _adc_check_binary("pow", @algodiff.pow, a, b, shape)
  _adc_check_binary("elmul", @algodiff.elmul, a, b, shape)
  _adc_check_binary("eldiv", @algodiff.eldiv, a, b, shape)
}

///|
test "ad: mixed forward/reverse pair resolves by tag order" {
  // Tag order means nesting depth. When the reverse node is deeper (higher
  // tag) the forward node is treated as a constant and the result stays
  // reverse-mode.
  let df = @algodiff.make_forward(
    @algodiff.pack_flt(2.0),
    @algodiff.pack_flt(1.0),
    @algodiff.tag(),
  )
  let dr = @algodiff.make_reverse(@algodiff.pack_flt(3.0), @algodiff.tag())
  let r = @algodiff.add(df, dr)
  _adc_close("primal", 5.0, @algodiff.unpack_flt(@algodiff.primal(r)))
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), r)
  _adc_close("dr grad", 1.0, @algodiff.unpack_flt(@algodiff.adjval(dr)))
  // The mirror case: the forward node is deeper, so the result is a DF node
  // and the reverse operand does not receive a gradient.
  let dr2 = @algodiff.make_reverse(@algodiff.pack_flt(3.0), @algodiff.tag())
  let df2 = @algodiff.make_forward(
    @algodiff.pack_flt(2.0),
    @algodiff.pack_flt(1.0),
    @algodiff.tag(),
  )
  let r2 = @algodiff.add(dr2, df2)
  _adc_close("primal2", 5.0, @algodiff.unpack_flt(@algodiff.primal(r2)))
  _adc_close("tangent2", 1.0, @algodiff.unpack_flt(@algodiff.tangent(r2)))
  // Equal tags cannot be ordered: the pair must be rejected.
  let same = @algodiff.tag()
  let df3 = @algodiff.make_forward(
    @algodiff.pack_flt(1.0),
    @algodiff.pack_flt(1.0),
    same,
  )
  let dr3 = @algodiff.make_reverse(@algodiff.pack_flt(1.0), same)
  assert_true(_adc_raises(fn() raise { let _ = @algodiff.add(df3, dr3) }))
  assert_true(_adc_raises(fn() raise { let _ = @algodiff.add(dr3, df3) }))
}

///|
test "ad: nested forward mode uses the tag order both ways" {
  // Inner node has the larger tag: a + b keeps the inner tangent.
  let outer = @algodiff.make_forward(
    @algodiff.pack_flt(1.0),
    @algodiff.pack_flt(10.0),
    @algodiff.tag(),
  )
  let inner = @algodiff.make_forward(
    @algodiff.pack_flt(2.0),
    @algodiff.pack_flt(20.0),
    @algodiff.tag(),
  )
  let r = @algodiff.add(outer, inner)
  _adc_close("nested primal", 3.0, @algodiff.unpack_flt(@algodiff.primal(r)))
  _adc_close("nested tangent", 20.0, @algodiff.unpack_flt(@algodiff.tangent(r)))
  // Inner node created first: the outer tag wins instead.
  let inner2 = @algodiff.make_forward(
    @algodiff.pack_flt(2.0),
    @algodiff.pack_flt(20.0),
    @algodiff.tag(),
  )
  let outer2 = @algodiff.make_forward(
    @algodiff.pack_flt(1.0),
    @algodiff.pack_flt(10.0),
    @algodiff.tag(),
  )
  let r2 = @algodiff.add(outer2, inner2)
  _adc_close("nested2 primal", 3.0, @algodiff.unpack_flt(@algodiff.primal(r2)))
  _adc_close(
    "nested2 tangent",
    10.0,
    @algodiff.unpack_flt(@algodiff.tangent(r2)),
  )
}

///|
test "ad: reverse pair with different and equal tags" {
  // Different tags: the older operand is at an outer level and is treated as
  // a constant, so only the newer one receives the gradient.
  let a = @algodiff.make_reverse(@algodiff.pack_flt(2.0), @algodiff.tag())
  let b = @algodiff.make_reverse(@algodiff.pack_flt(5.0), @algodiff.tag())
  let r = @algodiff.mul(a, b)
  _adc_close("primal", 10.0, @algodiff.unpack_flt(@algodiff.primal(r)))
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), r)
  _adc_close("older grad", 0.0, @algodiff.unpack_flt(@algodiff.adjval(a)))
  _adc_close("newer grad", 2.0, @algodiff.unpack_flt(@algodiff.adjval(b)))
  // Same tag: both operands are at the same level, gradients reach both.
  let shared = @algodiff.tag()
  let c = @algodiff.make_reverse(@algodiff.pack_flt(5.0), shared)
  let d = @algodiff.make_reverse(@algodiff.pack_flt(2.0), shared)
  let r2 = @algodiff.mul(c, d)
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), r2)
  _adc_close("c grad", 2.0, @algodiff.unpack_flt(@algodiff.adjval(c)))
  _adc_close("d grad", 5.0, @algodiff.unpack_flt(@algodiff.adjval(d)))
  // Same node on both sides: gradients must accumulate, not overwrite.
  let e = @algodiff.make_reverse(@algodiff.pack_flt(3.0), @algodiff.tag())
  let r3 = @algodiff.mul(e, e)
  _adc_close("same primal", 9.0, @algodiff.unpack_flt(@algodiff.primal(r3)))
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), r3)
  _adc_close("same grad", 6.0, @algodiff.unpack_flt(@algodiff.adjval(e)))
}

///|
test "ad: T accessors and their error paths" {
  // tag/reset_tag round trip.
  @algodiff.reset_tag()
  assert_eq(1, @algodiff.tag())
  assert_eq(2, @algodiff.tag())
  // primal_ peels nested forward nodes down to the primal.
  let inner = @algodiff.make_forward(
    @algodiff.pack_flt(1.5),
    @algodiff.pack_flt(2.5),
    @algodiff.tag(),
  )
  let outer = @algodiff.make_forward(
    inner,
    @algodiff.pack_flt(3.5),
    @algodiff.tag(),
  )
  _adc_close(
    "primal_ scalar",
    1.5,
    @algodiff.unpack_flt(@algodiff.primal_(outer)),
  )
  let arr = @ndarray.of_array([1.0, 2.0], [2])
  let ad_arr = @algodiff.pack_arr(arr)
  _adc_close(
    "primal_ array",
    1.0,
    @algodiff.unpack_arr(@algodiff.primal_(ad_arr)).data[0],
  )
  // zero() maps every node kind to a zero of its primal.
  _adc_close(
    "zero F",
    0.0,
    @algodiff.unpack_flt(@algodiff.zero(@algodiff.pack_flt(4.0))),
  )
  _adc_close(
    "zero DF",
    0.0,
    @algodiff.unpack_flt(
      @algodiff.zero(
        @algodiff.make_forward(
          @algodiff.pack_flt(1.0),
          @algodiff.pack_flt(1.0),
          @algodiff.tag(),
        ),
      ),
    ),
  )
  _adc_close(
    "zero DR",
    0.0,
    @algodiff.unpack_flt(
      @algodiff.zero(
        @algodiff.make_reverse(@algodiff.pack_flt(1.0), @algodiff.tag()),
      ),
    ),
  )
  _adc_close(
    "zero Arr",
    0.0,
    @algodiff.unpack_arr(@algodiff.zero(ad_arr)).data[1],
  )
  // reset_zero works on primals only.
  let dirty = @ndarray.of_array([1.0, 2.0], [2])
  let reset = @algodiff.reset_zero(@algodiff.pack_arr(dirty))
  _adc_close("reset_zero", 0.0, @algodiff.unpack_arr(reset).data[0])
  // tangent / adjref / adjval: right answer on the right kind, error elsewhere.
  _adc_close(
    "tangent DF",
    7.0,
    @algodiff.unpack_flt(
      @algodiff.tangent(
        @algodiff.make_forward(
          @algodiff.pack_flt(1.0),
          @algodiff.pack_flt(7.0),
          @algodiff.tag(),
        ),
      ),
    ),
  )
  _adc_close(
    "tangent F",
    0.0,
    @algodiff.unpack_flt(@algodiff.tangent(@algodiff.pack_flt(3.0))),
  )
  assert_true(
    _adc_raises(fn() raise {
      let _ = @algodiff.tangent(
        @algodiff.make_reverse(@algodiff.pack_flt(1.0), @algodiff.tag()),
      )
    }),
  )
  assert_true(
    _adc_raises(fn() raise {
      let _ = @algodiff.adjref(
        @algodiff.make_forward(
          @algodiff.pack_flt(1.0),
          @algodiff.pack_flt(1.0),
          @algodiff.tag(),
        ),
      )
    }),
  )
  let plain_ref = @algodiff.adjref(@algodiff.pack_flt(2.0))
  _adc_close("adjref F", 0.0, @algodiff.unpack_flt(plain_ref.val))
  assert_true(
    _adc_raises(fn() raise {
      let _ = @algodiff.adjval(
        @algodiff.make_forward(
          @algodiff.pack_flt(1.0),
          @algodiff.pack_flt(1.0),
          @algodiff.tag(),
        ),
      )
    }),
  )
  _adc_close(
    "adjval F",
    0.0,
    @algodiff.unpack_flt(@algodiff.adjval(@algodiff.pack_flt(2.0))),
  )
  // shape works through nested nodes: a rank-1 array has a one-entry shape.
  assert_eq(0, @algodiff.shape(@algodiff.pack_flt(1.0)).length())
  let arr_df = @algodiff.make_forward(ad_arr, ad_arr, @algodiff.tag())
  assert_eq(1, @algodiff.shape(arr_df).length())
  assert_eq(2, @algodiff.shape(arr_df)[0].to_int())
  // is_arr is the OCaml quirk: true for scalars, false for arrays.
  assert_true(@algodiff.is_arr(@algodiff.pack_flt(1.0)))
  assert_false(@algodiff.is_arr(ad_arr))
  assert_true(
    @algodiff.is_arr(
      @algodiff.make_forward(
        @algodiff.pack_flt(1.0),
        @algodiff.pack_flt(1.0),
        @algodiff.tag(),
      ),
    ),
  )
  // unpack_* reject the wrong kind.
  assert_true(_adc_raises(fn() raise { let _ = @algodiff.unpack_flt(ad_arr) }))
  assert_true(
    _adc_raises(fn() raise {
      let _ = @algodiff.unpack_arr(@algodiff.pack_flt(1.0))
    }),
  )
}

///|
fn _adc_raises(f : () -> Unit raise) -> Bool {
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
test "ad: sum without keep_dims broadcasts the adjoint back" {
  let data = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]
  let shape = [3, 2]
  let x = @algodiff.make_reverse(_adc_const(data, shape), @algodiff.tag())
  let y = @algodiff.sum(x, axis=Some(1), keep_dims=false)
  // Rank drops from 2 to 1: shape is [3].
  assert_eq(1, @algodiff.shape(y).length())
  assert_eq(3, @algodiff.shape(y)[0].to_int())
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(
    @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0, 3.0], [3])),
    y,
  )
  let g = _adc_to_arr(@algodiff.adjval(x))
  assert_eq(6, g.length())
  // Row i receives the incoming adjoint for that row.
  _adc_close("sum keep_dims=false row0", 1.0, g[0])
  _adc_close("sum keep_dims=false row1", 2.0, g[2])
  _adc_close("sum keep_dims=false row2", 3.0, g[4])
  // keep_dims=true keeps the reduced axis.
  let x2 = @algodiff.make_reverse(_adc_const(data, shape), @algodiff.tag())
  let y2 = @algodiff.sum(x2, axis=Some(1), keep_dims=true)
  assert_eq(2, @algodiff.shape(y2).length())
  @algodiff.reverse_prop(
    @algodiff.pack_arr(@ndarray.of_array([1.0, 1.0, 1.0], [3, 1])),
    y2,
  )
  let g2 = _adc_to_arr(@algodiff.adjval(x2))
  _adc_close("sum keep_dims=true", 1.0, g2[5])
}

///|
test "ad: concatenate of three nodes splits the adjoint" {
  let a = @algodiff.make_reverse(
    _adc_const([1.0, 2.0], [1, 2]),
    @algodiff.tag(),
  )
  let b = @algodiff.make_reverse(
    _adc_const([3.0, 4.0], [1, 2]),
    @algodiff.tag(),
  )
  let c = @algodiff.make_reverse(
    _adc_const([5.0, 6.0], [1, 2]),
    @algodiff.tag(),
  )
  let y = @algodiff.concatenate([a, b, c], axis=1)
  assert_eq(2, @algodiff.shape(y).length())
  assert_eq(6, @algodiff.shape(y)[1].to_int())
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(
    @algodiff.pack_arr(
      @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [1, 6]),
    ),
    y,
  )
  let ga = _adc_to_arr(@algodiff.adjval(a))
  let gb = _adc_to_arr(@algodiff.adjval(b))
  let gc = _adc_to_arr(@algodiff.adjval(c))
  _adc_close("concat ga0", 1.0, ga[0])
  _adc_close("concat ga1", 2.0, ga[1])
  _adc_close("concat gb0", 3.0, gb[0])
  _adc_close("concat gb1", 4.0, gb[1])
  _adc_close("concat gc0", 5.0, gc[0])
  _adc_close("concat gc1", 6.0, gc[1])
  // A single-element concatenate is an identity, empty input is rejected.
  let single = @algodiff.concatenate([a])
  _adc_close(
    "concat single",
    1.0,
    @algodiff.unpack_arr(@algodiff.primal_(single)).data[0],
  )
  assert_true(_adc_raises(fn() raise { let _ = @algodiff.concatenate([]) }))
}

///|
test "ad: api entry points return consistent pairs" {
  // grad_prime returns (primal, gradient).
  let x = _adc_const([3.0, 4.0], [2])
  let (pv, gv) = @algodiff.grad_prime(
    fn(x) raise { @algodiff.sum_(@algodiff.sqr(x)) },
    x,
  )
  _adc_close("grad_prime primal", 25.0, @algodiff.unpack_flt(pv))
  let grad = _adc_to_arr(gv)
  _adc_close("grad_prime g0", 6.0, grad[0])
  _adc_close("grad_prime g1", 8.0, grad[1])
  // jacobianv_prime on a linear map returns (y, J v).
  let lin = fn(x : @algodiff.T) raise { @algodiff.mul_scalar(x, 2.0) }
  let (jy, jvp) = @algodiff.jacobianv_prime(lin, x, _adc_const([1.0, 1.0], [2]))
  // lin([3, 4]) = [6, 8]; the directional derivative is 2 * v = [2, 2].
  _adc_close("jvp primal", 6.0, @algodiff.unpack_arr(jy).data[0])
  _adc_close("jvp value", 2.0, @algodiff.unpack_arr(jvp).data[0])
  // jacobianTv_prime returns (y, J^T v).
  let (ty, jtv) = @algodiff.jacobianTv_prime(
    lin,
    x,
    _adc_const([1.0, 1.0], [2]),
  )
  _adc_close("jtv primal", 6.0, @algodiff.unpack_arr(ty).data[0])
  _adc_close("jtv value", 2.0, @algodiff.unpack_arr(jtv).data[0])
  // Wide output (m > n) takes the forward-mode branch of jacobian.
  let w = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let f = fn(x : @algodiff.T) raise {
    @algodiff.matmul(x, @algodiff.pack_arr(w))
  }
  let j = @algodiff.jacobian(f, _adc_const([1.0, 0.0], [1, 2]))
  let ja = @algodiff.unpack_arr(j)
  // J = d y / d x has shape [m, n] = [3, 2] and row-major data w^T.
  @test.assert_eq([3, 2], ja.shape)
  let jd = _adc_to_arr(j)
  assert_eq(6, jd.length())
  _adc_close("jacobian wide[0,0]", 1.0, jd[0])
  _adc_close("jacobian wide[0,1]", 4.0, jd[1])
  _adc_close("jacobian wide[1,0]", 2.0, jd[2])
  _adc_close("jacobian wide[2,1]", 6.0, jd[5])
  // hessian_prime on sum(x*x) returns (primal, 2I). The implementation nests
  // reverse mode inside jacobian, so the input must be a 2D row vector.
  let (hv, hess) = @algodiff.hessian_prime(
    fn(x) raise { @algodiff.sum_(@algodiff.sqr(x)) },
    _adc_const([3.0, 4.0], [1, 2]),
  )
  _adc_close("hessian_prime primal", 25.0, @algodiff.unpack_flt(hv))
  let hd = _adc_to_arr(hess)
  assert_eq(4, hd.length())
  _adc_close("hessian[0,0]", 2.0, hd[0])
  _adc_close("hessian[0,1]", 0.0, hd[1])
  _adc_close("hessian[1,0]", 0.0, hd[2])
  _adc_close("hessian[1,1]", 2.0, hd[3])
}

///|
test "ad: forward-mode binary ops use every partial" {
  let ln2 = 0.6931471805599453
  // sub: df_da when only the left side is a DF node.
  let r1 = @algodiff.sub(
    @algodiff.make_forward(
      @algodiff.pack_flt(6.0),
      @algodiff.pack_flt(1.0),
      @algodiff.tag(),
    ),
    @algodiff.pack_flt(2.0),
  )
  _adc_close("sub df_da", 1.0, @algodiff.unpack_flt(@algodiff.tangent(r1)))
  // sub: df_db negates the incoming tangent.
  let r2 = @algodiff.sub(
    @algodiff.pack_flt(6.0),
    @algodiff.make_forward(
      @algodiff.pack_flt(2.0),
      @algodiff.pack_flt(1.0),
      @algodiff.tag(),
    ),
  )
  _adc_close("sub df_db", -1.0, @algodiff.unpack_flt(@algodiff.tangent(r2)))
  // mul: df_db with a scalar on the left.
  let r3 = @algodiff.mul(
    @algodiff.pack_flt(3.0),
    @algodiff.make_forward(
      @algodiff.pack_flt(4.0),
      @algodiff.pack_flt(1.0),
      @algodiff.tag(),
    ),
  )
  _adc_close("mul df_db", 3.0, @algodiff.unpack_flt(@algodiff.tangent(r3)))
  // div: DF x DF at one tag uses df_dab (quotient rule).
  let shared = @algodiff.tag()
  let r4 = @algodiff.div(
    @algodiff.make_forward(
      @algodiff.pack_flt(6.0),
      @algodiff.pack_flt(1.0),
      shared,
    ),
    @algodiff.make_forward(
      @algodiff.pack_flt(2.0),
      @algodiff.pack_flt(1.0),
      shared,
    ),
  )
  _adc_close("div df_dab", -1.0, @algodiff.unpack_flt(@algodiff.tangent(r4)))
  // pow: df_db differentiates w.r.t. the exponent.
  let r5 = @algodiff.pow(
    @algodiff.pack_flt(2.0),
    @algodiff.make_forward(
      @algodiff.pack_flt(3.0),
      @algodiff.pack_flt(1.0),
      @algodiff.tag(),
    ),
  )
  _adc_close(
    "pow df_db",
    8.0 * ln2,
    @algodiff.unpack_flt(@algodiff.tangent(r5)),
  )
  // pow: DF x DF at one tag uses both partials.
  let shared2 = @algodiff.tag()
  let r6 = @algodiff.pow(
    @algodiff.make_forward(
      @algodiff.pack_flt(2.0),
      @algodiff.pack_flt(1.0),
      shared2,
    ),
    @algodiff.make_forward(
      @algodiff.pack_flt(3.0),
      @algodiff.pack_flt(1.0),
      shared2,
    ),
  )
  _adc_close(
    "pow df_dab",
    12.0 + 8.0 * ln2,
    @algodiff.unpack_flt(@algodiff.tangent(r6)),
  )
  // pow with a scalar base and an array exponent is elementwise.
  let p = @algodiff.pow(@algodiff.pack_flt(2.0), _adc_const([3.0, 3.0], [2]))
  let pd = _adc_to_arr(p)
  assert_eq(2, pd.length())
  _adc_close("pow scalar^array[0]", 8.0, pd[0])
  _adc_close("pow scalar^array[1]", 8.0, pd[1])
}

///|
test "ad: reverse-mode single-sided binary adjoints" {
  let ln2 = 0.6931471805599453
  let ones2 = @algodiff.pack_arr(@ndarray.of_array([1.0, 1.0], [2]))
  // sub(F, DR): only dr_b runs, and it negates the adjoint.
  let b1 = @algodiff.make_reverse(_adc_const([3.0, 3.0], [2]), @algodiff.tag())
  let y1 = @algodiff.sub(@algodiff.pack_flt(1.0), b1)
  @algodiff.reverse_prop(ones2, y1)
  let g1 = _adc_to_arr(@algodiff.adjval(b1))
  _adc_close("sub dr_b[0]", -1.0, g1[0])
  _adc_close("sub dr_b[1]", -1.0, g1[1])
  // div(F, DR): -a / b^2.
  let b2 = @algodiff.make_reverse(_adc_const([3.0, 3.0], [2]), @algodiff.tag())
  let y2 = @algodiff.div(@algodiff.pack_flt(1.0), b2)
  @algodiff.reverse_prop(ones2, y2)
  let g2 = _adc_to_arr(@algodiff.adjval(b2))
  _adc_close("div dr_b[0]", -1.0 / 9.0, g2[0])
  // pow(DR, F): b * a^(b-1).
  let b3 = @algodiff.make_reverse(_adc_const([2.0, 2.0], [2]), @algodiff.tag())
  let y3 = @algodiff.pow(b3, @algodiff.pack_flt(3.0))
  @algodiff.reverse_prop(ones2, y3)
  let g3 = _adc_to_arr(@algodiff.adjval(b3))
  _adc_close("pow dr_a[0]", 12.0, g3[0])
  // pow(F, DR): a^b * ln a.
  let b4 = @algodiff.make_reverse(_adc_const([3.0, 3.0], [2]), @algodiff.tag())
  let y4 = @algodiff.pow(@algodiff.pack_flt(2.0), b4)
  @algodiff.reverse_prop(ones2, y4)
  let g4 = _adc_to_arr(@algodiff.adjval(b4))
  _adc_close("pow dr_b[0]", 8.0 * ln2, g4[0])
}

///|
test "ad: broadcast adjoints match the operand shapes" {
  let shared = @algodiff.tag()
  let a = @algodiff.make_reverse(_adc_const([1.0, 2.0], [2, 1]), shared)
  let b = @algodiff.make_reverse(
    _adc_const([1.0, 2.0, 3.0, 4.0], [2, 2]),
    shared,
  )
  let y = @algodiff.sum_(@algodiff.mul(a, b))
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), y)
  // dL/da sums over the broadcast axis: [1+2, 3+4].
  let ga = _adc_to_arr(@algodiff.adjval(a))
  assert_eq(2, ga.length())
  _adc_close("broadcast ga[0]", 3.0, ga[0])
  _adc_close("broadcast ga[1]", 7.0, ga[1])
  // dL/db is re-broadcast to the operand shape, not left as [2, 1].
  let gb_node = @algodiff.adjval(b)
  assert_eq(2, @algodiff.shape(gb_node).length())
  assert_eq(2, @algodiff.shape(gb_node)[0].to_int())
  assert_eq(2, @algodiff.shape(gb_node)[1].to_int())
  let gb = _adc_to_arr(gb_node)
  _adc_close("broadcast gb[0]", 1.0, gb[0])
  _adc_close("broadcast gb[3]", 2.0, gb[3])
  // Adding a scalar broadcasts the adjoint back to the full array shape.
  let c = @algodiff.make_reverse(
    _adc_const([1.0, 2.0, 3.0, 4.0], [2, 2]),
    @algodiff.tag(),
  )
  let y2 = @algodiff.add(c, @algodiff.pack_flt(1.0))
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), y2)
  let gc = _adc_to_arr(@algodiff.adjval(c))
  assert_eq(4, gc.length())
  _adc_close("scalar broadcast gc[0]", 1.0, gc[0])
  _adc_close("scalar broadcast gc[3]", 1.0, gc[3])
}

///|
test "ad: softplus stability, default sum axis, tag-ordered mixed pairs" {
  // softplus saturates for large |x| instead of overflowing exp.
  _adc_close(
    "softplus(+25)",
    25.0,
    @algodiff.unpack_flt(@algodiff.softplus(@algodiff.pack_flt(25.0))),
  )
  let sp = _adc_to_arr(@algodiff.softplus(_adc_const([25.0, -25.0], [2])))
  _adc_close("softplus array[0]", 25.0, sp[0])
  _adc_close("softplus array[1]", 1.3887943864964021e-11, sp[1])
  // sum without an explicit axis performs a full reduction (and still reports
  // a rank-1 shape because of the trailing keep_dims).
  let x = @algodiff.make_reverse(
    _adc_const([1.0, 2.0, 3.0, 4.0], [2, 2]),
    @algodiff.tag(),
  )
  let s = @algodiff.sum(x)
  assert_eq(1, @algodiff.shape(s).length())
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), s)
  let gs = _adc_to_arr(@algodiff.adjval(x))
  _adc_close("default sum grad[0]", 1.0, gs[0])
  _adc_close("default sum grad[3]", 1.0, gs[3])
  // A scalar input passes straight through.
  _adc_close(
    "sum scalar",
    3.0,
    @algodiff.unpack_flt(@algodiff.sum(@algodiff.pack_flt(3.0))),
  )
  // Arr + DF: array is a constant, result stays forward.
  let arr1 = _adc_const([1.0], [1])
  let df_only = @algodiff.make_forward(
    _adc_const([2.0], [1]),
    _adc_const([1.0], [1]),
    @algodiff.tag(),
  )
  let r0 = @algodiff.add(arr1, df_only)
  assert_eq(1, @algodiff.shape(r0).length())
  _adc_close(
    "Arr+DF tangent",
    1.0,
    @algodiff.unpack_arr(@algodiff.tangent(r0)).data[0],
  )
  // DF x DF with the left tag larger: the right operand is the constant.
  let df_old = @algodiff.make_forward(
    @algodiff.pack_flt(2.0),
    @algodiff.pack_flt(1.0),
    @algodiff.tag(),
  )
  let df_new = @algodiff.make_forward(
    @algodiff.pack_flt(3.0),
    @algodiff.pack_flt(1.0),
    @algodiff.tag(),
  )
  let r1 = @algodiff.mul(df_new, df_old)
  _adc_close(
    "DF x DF large-left tangent",
    2.0,
    @algodiff.unpack_flt(@algodiff.tangent(r1)),
  )
  // DR x DF with the left tag larger: result stays reverse.
  let dr_new = @algodiff.make_reverse(@algodiff.pack_flt(3.0), @algodiff.tag())
  let r2 = @algodiff.mul(dr_new, df_old)
  assert_eq(6.0, @algodiff.unpack_flt(@algodiff.primal(r2)))
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), r2)
  _adc_close(
    "DR x DF large-left grad",
    2.0,
    @algodiff.unpack_flt(@algodiff.adjval(dr_new)),
  )
  // DR x DR with the left tag larger.
  let dr_old = @algodiff.make_reverse(@algodiff.pack_flt(2.0), @algodiff.tag())
  let dr_late = @algodiff.make_reverse(@algodiff.pack_flt(3.0), @algodiff.tag())
  let r3 = @algodiff.mul(dr_late, dr_old)
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), r3)
  _adc_close(
    "DR x DR large-left grad",
    2.0,
    @algodiff.unpack_flt(@algodiff.adjval(dr_late)),
  )
}

///|
test "ad: matmul across all operand kinds" {
  let m = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let n = @ndarray.of_array([5.0, 6.0, 7.0, 8.0], [2, 2])
  // scalar x array and array x scalar scale elementwise.
  let sa = _adc_to_arr(
    @algodiff.matmul(@algodiff.pack_flt(2.0), @algodiff.pack_arr(m)),
  )
  _adc_close("matmul scalar x array", 2.0, sa[0])
  _adc_close("matmul scalar x array tail", 8.0, sa[3])
  let sb = _adc_to_arr(
    @algodiff.matmul(@algodiff.pack_arr(m), @algodiff.pack_flt(2.0)),
  )
  _adc_close("matmul array x scalar", 6.0, sb[2])
  // d/da of sum(A B) is ones @ B^T.
  let a = @algodiff.make_reverse(@algodiff.pack_arr(m), @algodiff.tag())
  let y = @algodiff.sum_(@algodiff.matmul(a, @algodiff.pack_arr(n)))
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), y)
  let ga = _adc_to_arr(@algodiff.adjval(a))
  _adc_close("matmul dA[0]", 11.0, ga[0])
  _adc_close("matmul dA[1]", 15.0, ga[1])
  // d/db of sum(A B) is A^T @ ones.
  let b = @algodiff.make_reverse(@algodiff.pack_arr(n), @algodiff.tag())
  let y2 = @algodiff.sum_(@algodiff.matmul(@algodiff.pack_arr(m), b))
  @algodiff.reverse_prop(@algodiff.pack_flt(1.0), y2)
  let gb = _adc_to_arr(@algodiff.adjval(b))
  _adc_close("matmul dB[0]", 4.0, gb[0])
  _adc_close("matmul dB[2]", 6.0, gb[2])
  // Forward mode w.r.t. either operand.
  let df_a = @algodiff.make_forward(
    @algodiff.pack_arr(m),
    @algodiff.pack_arr(@ndarray.ones([2, 2])),
    @algodiff.tag(),
  )
  let t1 = @algodiff.matmul(df_a, @algodiff.pack_arr(n))
  let td1 = _adc_to_arr(@algodiff.tangent(t1))
  _adc_close("matmul df_da[0]", 12.0, td1[0])
  let df_b = @algodiff.make_forward(
    @algodiff.pack_arr(n),
    @algodiff.pack_arr(@ndarray.ones([2, 2])),
    @algodiff.tag(),
  )
  let t2 = @algodiff.matmul(@algodiff.pack_arr(m), df_b)
  let td2 = _adc_to_arr(@algodiff.tangent(t2))
  _adc_close("matmul df_db[0]", 3.0, td2[0])
}

///|
test "ad: sum with a negative axis normalizes before building the adjoint" {
  let data = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]
  let shape = [3, 2]
  // axis=-1 must reduce the last axis, exactly like axis=1.
  let x = @algodiff.make_reverse(_adc_const(data, shape), @algodiff.tag())
  let y = @algodiff.sum(x, axis=Some(-1), keep_dims=false)
  assert_eq(1, @algodiff.shape(y).length())
  assert_eq(3, @algodiff.shape(y)[0].to_int())
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(
    @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0, 3.0], [3])),
    y,
  )
  let g = _adc_to_arr(@algodiff.adjval(x))
  assert_eq(6, g.length())
  _adc_close("sum axis=-1 row0", 1.0, g[0])
  _adc_close("sum axis=-1 row0 col1", 1.0, g[1])
  _adc_close("sum axis=-1 row1", 2.0, g[2])
  _adc_close("sum axis=-1 row2", 3.0, g[4])
  // keep_dims=true with a negative axis keeps shape [3, 1].
  let x2 = @algodiff.make_reverse(_adc_const(data, shape), @algodiff.tag())
  let y2 = @algodiff.sum(x2, axis=Some(-1), keep_dims=true)
  assert_eq(2, @algodiff.shape(y2).length())
  assert_eq(1, @algodiff.shape(y2)[1].to_int())
  @algodiff.reverse_prop(
    @algodiff.pack_arr(@ndarray.of_array([2.0, 2.0, 2.0], [3, 1])),
    y2,
  )
  let g2 = _adc_to_arr(@algodiff.adjval(x2))
  _adc_close("sum axis=-1 keep_dims g2[0]", 2.0, g2[0])
  _adc_close("sum axis=-1 keep_dims g2[5]", 2.0, g2[5])
  // axis=-2 reduces the first axis: each column gets its own adjoint.
  let x3 = @algodiff.make_reverse(_adc_const(data, shape), @algodiff.tag())
  let y3 = @algodiff.sum(x3, axis=Some(-2), keep_dims=false)
  assert_eq(1, @algodiff.shape(y3).length())
  assert_eq(2, @algodiff.shape(y3)[0].to_int())
  @algodiff.reverse_prop(
    @algodiff.pack_arr(@ndarray.of_array([4.0, 5.0], [2])),
    y3,
  )
  let g3 = _adc_to_arr(@algodiff.adjval(x3))
  _adc_close("sum axis=-2 g3[0]", 4.0, g3[0])
  _adc_close("sum axis=-2 g3[3]", 5.0, g3[3])
}

///|
test "ad: sum with the default axis reduces the whole array to shape [1]" {
  let x = @algodiff.make_reverse(
    _adc_const([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [3, 2]),
    @algodiff.tag(),
  )
  let y = @algodiff.sum(x)
  assert_eq(1, @algodiff.shape(y).length())
  assert_eq(1, @algodiff.shape(y)[0].to_int())
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(@algodiff.pack_arr(@ndarray.of_array([1.0], [1])), y)
  let g = _adc_to_arr(@algodiff.adjval(x))
  assert_eq(6, g.length())
  // A whole-array reduction passes the incoming adjoint to every element.
  for i in 0..<6 {
    _adc_close("sum default grad ${i}", 1.0, g[i])
  }
}
