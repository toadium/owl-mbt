///|
/// Weibull 分布 Weibull(k, lambda) 的密度与分布函数。移植自 owl 的 ox_weibull 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `weibull_rvs`。
///
/// 精度口径：
/// - 形状 `k > 0`、尺度 `lambda > 0`；支撑 `x >= 0`，`x <= 0` 时密度 0、`logpdf = -inf`、
///   分布函数 0、上尾 1（`k = 1` 在 `x = 0` 处的密度极限是 `1 / lambda`，这里按 `k > 1` 的极限取 0）；
/// - 全程只用 `t = (x / lambda)^k`：`sf = exp(-t)`、`logsf = -t`，右尾不经过 `1 - cdf`；
/// - `cdf = -expm1(-t)`，小 `t` 一侧靠 `expm1` 保有效位；`logcdf = log1p(-exp(-t))`；
/// - `ppf(p) = lambda * (-log1p(-p))^(1/k)`、`isf(p) = lambda * (-ln p)^(1/k)`，端点 `0` / `+inf`。

///|
/// 参数校验：`k > 0`、`lambda > 0`。
fn _weibull_check(k : Double, lambda : Double, name : String) -> Unit raise {
  if !(k > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: k must be positive")
  }
  if !(lambda > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: lambda must be positive")
  }
}

///|
/// Weibull 分布 Weibull(k, lambda) 的密度函数。
pub fn weibull_pdf(x : Double, k : Double, lambda : Double) -> Double raise {
  _weibull_check(k, lambda, "weibull_pdf")
  if x <= 0.0 {
    return 0.0
  }
  let r = x / lambda
  k / lambda * @maths.pow(r, k - 1.0) * @math.exp(-@maths.pow(r, k))
}

///|
/// Weibull 分布的对数密度函数：`ln(k / lambda) + (k - 1) ln(x / lambda) - (x / lambda)^k`。
pub fn weibull_logpdf(x : Double, k : Double, lambda : Double) -> Double raise {
  _weibull_check(k, lambda, "weibull_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let r = x / lambda
  @math.ln(k / lambda) + (k - 1.0) * @math.ln(r) - @maths.pow(r, k)
}

///|
/// Weibull 分布的分布函数：`1 - exp(-(x / lambda)^k)`，小 `x` 用 `expm1` 保精度。
pub fn weibull_cdf(x : Double, k : Double, lambda : Double) -> Double raise {
  _weibull_check(k, lambda, "weibull_cdf")
  if x <= 0.0 {
    return 0.0
  }
  -@maths.expm1(-@maths.pow(x / lambda, k))
}

///|
/// Weibull 分布的对数分布函数：`log1p(-exp(-(x / lambda)^k))`，右尾退化为 `-exp(-t)`。
pub fn weibull_logcdf(x : Double, k : Double, lambda : Double) -> Double raise {
  _weibull_check(k, lambda, "weibull_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  @maths.log1p(-@math.exp(-@maths.pow(x / lambda, k)))
}

///|
/// Weibull 分布的上尾概率 `1 - cdf`：`exp(-(x / lambda)^k)`，不做相减。
pub fn weibull_sf(x : Double, k : Double, lambda : Double) -> Double raise {
  _weibull_check(k, lambda, "weibull_sf")
  if x <= 0.0 {
    return 1.0
  }
  @math.exp(-@maths.pow(x / lambda, k))
}

///|
/// Weibull 分布的对数上尾概率：`-(x / lambda)^k`，远右尾不丢位数。
pub fn weibull_logsf(x : Double, k : Double, lambda : Double) -> Double raise {
  _weibull_check(k, lambda, "weibull_logsf")
  if x <= 0.0 {
    return 0.0
  }
  -@maths.pow(x / lambda, k)
}

///|
/// Weibull 分布的分位数函数：`lambda * (-log1p(-p))^(1 / k)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn weibull_ppf(p : Double, k : Double, lambda : Double) -> Double raise {
  _weibull_check(k, lambda, "weibull_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "weibull_ppf: p must be inside [0, 1]",
    )
  }
  lambda * @maths.pow(-@maths.log1p(-p), 1.0 / k)
}

///|
/// Weibull 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`lambda * (-ln p)^(1 / k)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn weibull_isf(p : Double, k : Double, lambda : Double) -> Double raise {
  _weibull_check(k, lambda, "weibull_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "weibull_isf: p must be inside [0, 1]",
    )
  }
  lambda * @maths.pow(-@math.ln(p), 1.0 / k)
}
