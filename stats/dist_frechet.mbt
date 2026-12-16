///|
/// Fréchet（极值 II 型）分布 Frechet(alpha, s) 的密度与分布函数。移植自 owl 的 ox_frechet 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `frechet_rvs`。
///
/// 精度口径：
/// - 形状 `alpha > 0`、尺度 `s > 0`；支撑 `x > 0`，`x <= 0` 时密度 0、`logpdf = -inf`、分布函数 0；
/// - 记 `r = x / s`、`t = r^(-alpha)`：`cdf = exp(-t)`、`logcdf = -t`，都是单次运算；
/// - `sf = -expm1(-t)`、`logsf = ln(-expm1(-t))`，右尾不经过 `1 - cdf` 的相减；
///   这一族与 Weibull 是倒置关系（`t` 的指数互为相反数），因此同样只需要 `expm1` 一条通路；
/// - `ppf(p) = s (-ln p)^(-1/alpha)`、`isf(p) = s (-log1p(-p))^(-1/alpha)`，端点 `0` / `+inf`。

///|
/// 参数校验：`alpha > 0`、`s > 0`。
fn _frechet_check(alpha : Double, s : Double, name : String) -> Unit raise {
  if !(alpha > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: alpha must be positive")
  }
  if !(s > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: s must be positive")
  }
}

///|
/// Fréchet 分布 Frechet(alpha, s) 的密度函数。
pub fn frechet_pdf(x : Double, alpha : Double, s : Double) -> Double raise {
  _frechet_check(alpha, s, "frechet_pdf")
  if x <= 0.0 {
    return 0.0
  }
  let r = x / s
  alpha / s * @maths.pow(r, -1.0 - alpha) * @math.exp(-@maths.pow(r, -alpha))
}

///|
/// Fréchet 分布的对数密度函数：`ln(alpha / s) - (1 + alpha) ln(x / s) - (x / s)^(-alpha)`。
pub fn frechet_logpdf(x : Double, alpha : Double, s : Double) -> Double raise {
  _frechet_check(alpha, s, "frechet_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let r = x / s
  @math.ln(alpha / s) - (1.0 + alpha) * @math.ln(r) - @maths.pow(r, -alpha)
}

///|
/// Fréchet 分布的分布函数：`exp(-(x / s)^(-alpha))`，左尾用单次 `exp`。
pub fn frechet_cdf(x : Double, alpha : Double, s : Double) -> Double raise {
  _frechet_check(alpha, s, "frechet_cdf")
  if x <= 0.0 {
    return 0.0
  }
  @math.exp(-@maths.pow(x / s, -alpha))
}

///|
/// Fréchet 分布的对数分布函数：`-(x / s)^(-alpha)`，左尾不下溢成 `-inf`。
pub fn frechet_logcdf(x : Double, alpha : Double, s : Double) -> Double raise {
  _frechet_check(alpha, s, "frechet_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  -@maths.pow(x / s, -alpha)
}

///|
/// Fréchet 分布的上尾概率 `1 - cdf`：`-expm1(-(x / s)^(-alpha))`，与 `cdf` 同源不做相减。
pub fn frechet_sf(x : Double, alpha : Double, s : Double) -> Double raise {
  _frechet_check(alpha, s, "frechet_sf")
  if x <= 0.0 {
    return 1.0
  }
  -@maths.expm1(-@maths.pow(x / s, -alpha))
}

///|
/// Fréchet 分布的对数上尾概率：`ln(1 - exp(-t))`，走 `ln(-expm1(-t))` 的单条通路。
pub fn frechet_logsf(x : Double, alpha : Double, s : Double) -> Double raise {
  _frechet_check(alpha, s, "frechet_logsf")
  if x <= 0.0 {
    return 0.0
  }
  @math.ln(-@maths.expm1(-@maths.pow(x / s, -alpha)))
}

///|
/// Fréchet 分布的分位数函数：`s (-ln p)^(-1 / alpha)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn frechet_ppf(p : Double, alpha : Double, s : Double) -> Double raise {
  _frechet_check(alpha, s, "frechet_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "frechet_ppf: p must be inside [0, 1]",
    )
  }
  s * @maths.pow(-@math.ln(p), -1.0 / alpha)
}

///|
/// Fréchet 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`s (-log1p(-p))^(-1 / alpha)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn frechet_isf(p : Double, alpha : Double, s : Double) -> Double raise {
  _frechet_check(alpha, s, "frechet_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "frechet_isf: p must be inside [0, 1]",
    )
  }
  s * @maths.pow(-@maths.log1p(-p), -1.0 / alpha)
}
