///|
/// 指数分布 Exp(λ) 的密度与分布函数。移植自 owl 的 ox_exponential 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `exponential_rvs`。
///
/// 精度口径：
/// - 支撑区间是 `[0, ∞)`，`x < 0` 时密度与分布函数为 0；
/// - `cdf` 用 `-expm1(-λx)`，小 `x` 不因 `1 - exp` 抵消丢有效位；
/// - `sf` 用 `exp(-λx)`，大 `x` 直接下溢到 0，不经过 1 相减；
/// - `ppf` 用 `-log1p(-p) / λ`，小 `p` 保持相对精度；
/// - `logcdf` 按 `λx` 大小在两支之间切换，避免 `ln(1 - tiny)` 吃光有效位。

///|
/// 参数校验：`lambda > 0`。
fn _exp_check(lambda : Double, name : String) -> Unit raise {
  if lambda <= 0.0 {
    raise @core.OwlError::InvalidArgument("\{name}: lambda must be positive")
  }
}

///|
/// 指数分布 Exp(λ) 的密度函数；`x < 0` 时为 0。
pub fn exponential_pdf(x : Double, lambda : Double) -> Double raise {
  _exp_check(lambda, "exponential_pdf")
  if x < 0.0 {
    return 0.0
  }
  lambda * @math.exp(-lambda * x)
}

///|
/// 指数分布 Exp(λ) 的对数密度函数；`x < 0` 时为 `-inf`。
pub fn exponential_logpdf(x : Double, lambda : Double) -> Double raise {
  _exp_check(lambda, "exponential_logpdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(lambda) - lambda * x
}

///|
/// 指数分布 Exp(λ) 的分布函数；小 `x` 用 `expm1` 保持相对精度。
pub fn exponential_cdf(x : Double, lambda : Double) -> Double raise {
  _exp_check(lambda, "exponential_cdf")
  if x <= 0.0 {
    return 0.0
  }
  -@maths.expm1(-lambda * x)
}

///|
/// 指数分布 Exp(λ) 的对数分布函数；`x <= 0` 时为 `-inf`。
pub fn exponential_logcdf(x : Double, lambda : Double) -> Double raise {
  _exp_check(lambda, "exponential_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let lx = lambda * x
  if lx < 0.6931471805599453 {
    @math.ln(-@maths.expm1(-lx))
  } else {
    @maths.log1p(-@math.exp(-lx))
  }
}

///|
/// 指数分布 Exp(λ) 的上尾概率 `1 - cdf`：`exp(-λx)`，不与 `cdf` 相减。
pub fn exponential_sf(x : Double, lambda : Double) -> Double raise {
  _exp_check(lambda, "exponential_sf")
  if x <= 0.0 {
    return 1.0
  }
  @math.exp(-lambda * x)
}

///|
/// 指数分布 Exp(λ) 的对数上尾概率：`-λx`，对任意大的 `x` 都不下溢。
pub fn exponential_logsf(x : Double, lambda : Double) -> Double raise {
  _exp_check(lambda, "exponential_logsf")
  if x <= 0.0 {
    return 0.0
  }
  -lambda * x
}

///|
/// 指数分布 Exp(λ) 的分位数函数 `-ln(1 - p) / λ`；`p = 1` 时返回 `inf`。
pub fn exponential_ppf(p : Double, lambda : Double) -> Double raise {
  _exp_check(lambda, "exponential_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "exponential_ppf: p must be inside [0, 1]",
    )
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  -@maths.log1p(-p) / lambda
}

///|
/// 指数分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`-ln(p) / λ`；`p = 0` 时返回 `inf`。
pub fn exponential_isf(p : Double, lambda : Double) -> Double raise {
  _exp_check(lambda, "exponential_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "exponential_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  -@math.ln(p) / lambda
}
