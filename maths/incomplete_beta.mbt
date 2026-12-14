///|
/// 正则化不完全 Beta 函数 I_x(a, b) 与连分式核。
/// 算法与 Numerical Recipes `betacf` 同源：连分式 + 对称变换
/// `I_x(a,b) = 1 - I_{1-x}(b,a)`，收敛阈值 EPS = 1e-15、迭代上限 10000。
///
/// 精度口径：`x < (a+1)/(a+b+2)` 直接算，否则翻到 `1-x` 一侧再补 1，
/// 两侧都只做一次 `1 - p`，不会在中间反复相减。

///|
/// 收敛阈值。
let _beta_eps : Double = 1.0e-15

///|
/// 迭代上限；超过即抛错。
let _beta_itmax : Int32 = 10000

///|
/// 不完全 Beta 的连分式核，要求 `0 <= x < 1`。
fn _betacf(a : Double, b : Double, x : Double, itmax : Int32) -> Double raise {
  let qab = a + b
  let qap = a + 1.0
  let qam = a - 1.0
  let mut c = 1.0
  let mut d = 1.0 - qab * x / qap
  d = 1.0 / d
  let mut h = d
  let mut m = 1
  while m <= itmax {
    let fm = m.to_double()
    let aa = fm * (b - fm) * x / ((qam + fm * 2.0) * (a + fm * 2.0))
    d = 1.0 + aa * d
    c = 1.0 + aa / c
    d = 1.0 / d
    h *= d * c
    let aa2 = -(a + fm) * (qab + fm) * x / ((a + fm * 2.0) * (qap + fm * 2.0))
    d = 1.0 + aa2 * d
    c = 1.0 + aa2 / c
    d = 1.0 / d
    let del = d * c
    h *= del
    if (del - 1.0).abs() < _beta_eps {
      return h
    }
    m += 1
  }
  raise @core.OwlError::InvalidArgument(
    "beta_inc: continued fraction did not converge",
  )
}

///|
/// 参数校验：`a > 0`、`b > 0`、`0 <= x <= 1`。
fn _beta_inc_check(a : Double, b : Double, x : Double) -> Unit raise {
  if !(a > 0.0) || !(b > 0.0) || x.is_nan() || x < 0.0 || x > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "beta_inc: requires a > 0, b > 0 and x in [0, 1]",
    )
  }
}

///|
/// 正则化不完全 Beta 函数 I_x(a, b)。
pub fn beta_inc(a : Double, b : Double, x : Double) -> Double raise {
  _beta_inc_check(a, b, x)
  if x == 0.0 {
    return 0.0
  }
  if x == 1.0 {
    return 1.0
  }
  let bt = @math.exp(
    log_gamma(a + b) -
    log_gamma(a) -
    log_gamma(b) +
    a * @math.ln(x) +
    b * @math.ln(1.0 - x),
  )
  if x < (a + 1.0) / (a + b + 2.0) {
    bt * _betacf(a, b, x, _beta_itmax) / a
  } else {
    1.0 - bt * _betacf(b, a, 1.0 - x, _beta_itmax) / b
  }
}

///|
/// 非正则化不完全 Beta 函数 B_x(a, b) = I_x(a, b) · B(a, b)。
pub fn beta_lower(a : Double, b : Double, x : Double) -> Double raise {
  _beta_inc_check(a, b, x)
  beta_inc(a, b, x) * beta(a, b)
}

///|
/// 不完全 Beta 的反函数：解 I_y(a, b) = p，`y` 落在 `[0, 1]`。
/// 用二分法在 `[0, 1]` 上求根，200 次后区间宽度低于双精度分辨率。
pub fn beta_inc_inv(a : Double, b : Double, p : Double) -> Double raise {
  _beta_inc_check(a, b, p)
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return 1.0
  }
  let mut lo = 0.0
  let mut hi = 1.0
  let mut n = 0
  while n < 200 {
    let mid = 0.5 * (lo + hi)
    if beta_inc(a, b, mid) < p {
      lo = mid
    } else {
      hi = mid
    }
    n += 1
  }
  0.5 * (lo + hi)
}
