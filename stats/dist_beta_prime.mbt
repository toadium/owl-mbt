///|
/// Beta prime 分布（倒 Beta / inverted beta）BetaPrime(a, b) 的密度与分布函数。
/// 移植自 owl 的 ox_beta_prime 一节，覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `beta_prime_rvs`。
///
/// 精度口径：
/// - 两个形状 `a > 0`、`b > 0`；支撑 `x > 0`，`x < 0` 由 `_beta_prime_clamp` 夹到 0；
/// - 记 `z = x / (1 + x)`：`cdf = I_z(a, b)`、`sf = I_{1-z}(b, a)`，右尾走补参数的
///   不完全 Beta 而不是 `1 - cdf`；
/// - `logcdf` / `logsf` 取对应 `I` 的对数；`I` 本身已下溢到 0 时返回 `-inf`，极端尾部不承诺相对精度；
/// - `ppf(p) = y / (1 - y)`、`isf(p) = (1 - y) / y`，其中 `y = I^{-1}(p)`，复用的仍是
///   `maths.beta_inc_inv` 的二分求根，绝对误差约 1 ulp；
/// - `logpdf` 用 `lnΓ` 组合代替 `ln B`，形状参数很大时不下溢。

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的极限值。
fn _beta_prime_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`a > 0`、`b > 0`。
fn _beta_prime_check(a : Double, b : Double, name : String) -> Unit raise {
  if !(a > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: a must be positive")
  }
  if !(b > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: b must be positive")
  }
}

///|
/// `ln B(a, b)`，由 `lnΓ` 组合得到。
fn _beta_prime_log_beta(a : Double, b : Double) -> Double {
  @maths.log_gamma(a) + @maths.log_gamma(b) - @maths.log_gamma(a + b)
}

///|
/// Beta prime 分布 BetaPrime(a, b) 的密度函数：`x^(a - 1) (1 + x)^(-a - b) / B(a, b)`。
pub fn beta_prime_pdf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_prime_check(a, b, "beta_prime_pdf")
  let t = _beta_prime_clamp(x)
  @maths.pow(t, a - 1.0) * @maths.pow(1.0 + t, -(a + b)) / @maths.beta(a, b)
}

///|
/// Beta prime 分布的对数密度函数：`(a - 1) ln x - (a + b) log1p(x) - ln B(a, b)`。
pub fn beta_prime_logpdf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_prime_check(a, b, "beta_prime_logpdf")
  let t = _beta_prime_clamp(x)
  (a - 1.0) * @math.ln(t) -
  (a + b) * @maths.log1p(t) -
  _beta_prime_log_beta(a, b)
}

///|
/// Beta prime 分布的分布函数：`I_{x / (1 + x)}(a, b)`。
pub fn beta_prime_cdf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_prime_check(a, b, "beta_prime_cdf")
  let t = _beta_prime_clamp(x)
  @maths.beta_inc(a, b, t / (1.0 + t))
}

///|
/// Beta prime 分布的对数分布函数：`ln I_{x / (1 + x)}(a, b)`。
pub fn beta_prime_logcdf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_prime_check(a, b, "beta_prime_logcdf")
  let t = _beta_prime_clamp(x)
  @math.ln(@maths.beta_inc(a, b, t / (1.0 + t)))
}

///|
/// Beta prime 分布的上尾概率 `1 - cdf`：`I_{1 / (1 + x)}(b, a)`，不做相减。
pub fn beta_prime_sf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_prime_check(a, b, "beta_prime_sf")
  let t = _beta_prime_clamp(x)
  @maths.beta_inc(b, a, 1.0 / (1.0 + t))
}

///|
/// Beta prime 分布的对数上尾概率：`ln I_{1 / (1 + x)}(b, a)`。
pub fn beta_prime_logsf(x : Double, a : Double, b : Double) -> Double raise {
  _beta_prime_check(a, b, "beta_prime_logsf")
  let t = _beta_prime_clamp(x)
  @math.ln(@maths.beta_inc(b, a, 1.0 / (1.0 + t)))
}

///|
/// Beta prime 分布的分位数函数：`y / (1 - y)`，`y` 是 `I^{-1}(p; a, b)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn beta_prime_ppf(p : Double, a : Double, b : Double) -> Double raise {
  _beta_prime_check(a, b, "beta_prime_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "beta_prime_ppf: p must be inside [0, 1]",
    )
  }
  let y = @maths.beta_inc_inv(a, b, p)
  y / (1.0 - y)
}

///|
/// Beta prime 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`(1 - y) / y`，`y = I^{-1}(p; b, a)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn beta_prime_isf(p : Double, a : Double, b : Double) -> Double raise {
  _beta_prime_check(a, b, "beta_prime_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "beta_prime_isf: p must be inside [0, 1]",
    )
  }
  let y = @maths.beta_inc_inv(b, a, p)
  (1.0 - y) / y
}
