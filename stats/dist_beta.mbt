///|
/// Beta 分布 Beta(a, b) 的密度与分布函数，支撑区间 `(0, 1)`。
/// - `cdf(x) = I_x(a, b)`，`sf(x) = I_{1-x}(b, a)`，两条路径都由不完全 Beta 直接给出；
/// - `pdf` 走对数形式再 `exp`，端点按形状参数取极限（`a < 1` 时 `x→0` 发散）；
/// - `ppf` / `isf` 用 `maths.beta_inc_inv` 的二分求根，绝对误差约 1 ulp。

///|
/// 参数校验：`a > 0`、`b > 0`。
fn _beta_check(a : Double, b : Double, name : String) -> Unit raise {
  if !(a > 0.0) || !(b > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: a and b must be positive")
  }
}

///|
/// Beta 分布 Beta(a, b) 的对数密度函数；区间外为 `-inf`。
pub fn beta_logpdf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_check(a, b, "beta_logpdf")
  if x < 0.0 || x > 1.0 {
    return -1.0 / 0.0
  }
  if x == 0.0 {
    if a < 1.0 {
      return 1.0 / 0.0
    }
    if a > 1.0 {
      return -1.0 / 0.0
    }
    return @math.ln(b)
  }
  if x == 1.0 {
    if b < 1.0 {
      return 1.0 / 0.0
    }
    if b > 1.0 {
      return -1.0 / 0.0
    }
    return @math.ln(a)
  }
  (a - 1.0) * @math.ln(x) +
  (b - 1.0) * @math.ln(1.0 - x) -
  (@maths.log_gamma(a) + @maths.log_gamma(b) - @maths.log_gamma(a + b))
}

///|
/// Beta 分布 Beta(a, b) 的密度函数。
pub fn beta_pdf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_check(a, b, "beta_pdf")
  if x < 0.0 || x > 1.0 {
    return 0.0
  }
  @math.exp(beta_logpdf(x, a, b))
}

///|
/// Beta 分布 Beta(a, b) 的分布函数 `I_x(a, b)`。
pub fn beta_cdf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_check(a, b, "beta_cdf")
  if x <= 0.0 {
    return 0.0
  }
  if x >= 1.0 {
    return 1.0
  }
  @maths.beta_inc(a, b, x)
}

///|
/// Beta 分布的对数分布函数；`x <= 0` 时返回 `-inf`。
pub fn beta_logcdf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_check(a, b, "beta_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  if x >= 1.0 {
    return 0.0
  }
  @math.ln(@maths.beta_inc(a, b, x))
}

///|
/// Beta 分布的上尾概率 `I_{1-x}(b, a)`，不与 `cdf` 相减。
pub fn beta_sf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_check(a, b, "beta_sf")
  if x <= 0.0 {
    return 1.0
  }
  if x >= 1.0 {
    return 0.0
  }
  @maths.beta_inc(b, a, 1.0 - x)
}

///|
/// Beta 分布的对数上尾概率；`x >= 1` 时返回 `-inf`。
pub fn beta_logsf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_check(a, b, "beta_logsf")
  if x <= 0.0 {
    return 0.0
  }
  if x >= 1.0 {
    return -1.0 / 0.0
  }
  @math.ln(@maths.beta_inc(b, a, 1.0 - x))
}

///|
/// Beta 分布的分位数函数。`p` 必须落在 `[0, 1]`；端点返回 `0` / `1`。
pub fn beta_ppf(p : Double, a : Double, b : Double) -> Double raise {
  _beta_check(a, b, "beta_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("beta_ppf: p must be inside [0, 1]")
  }
  @maths.beta_inc_inv(a, b, p)
}

///|
/// Beta 分布的生存函数反函数 `isf(p) = ppf(1 - p)`，在上尾 `I_{1-x}(b,a)` 上直接求根。
pub fn beta_isf(p : Double, a : Double, b : Double) -> Double raise {
  _beta_check(a, b, "beta_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("beta_isf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    return 1.0
  }
  if p == 1.0 {
    return 0.0
  }
  // 直接在上尾上二分：sf 单调递减，避免 1 - inv 在 x→0 时丢有效位。
  let mut lo = 0.0
  let mut hi = 1.0
  let mut n = 0
  while n < 200 {
    let mid = 0.5 * (lo + hi)
    if beta_sf(mid, a, b) > p {
      lo = mid
    } else {
      hi = mid
    }
    n += 1
  }
  0.5 * (lo + hi)
}
