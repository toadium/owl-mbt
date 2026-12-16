///|
/// Lomax 分布（Pareto II 型）Lomax(alpha, lambda) 的密度与分布函数。移植自 owl 的 ox_lomax 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `lomax_rvs`。
///
/// 精度口径：
/// - 形状 `alpha > 0`、尺度 `lambda > 0`；支撑 `x >= 0`，`x < 0` 由 `_lomax_clamp` 夹到 0，
///   取端点极限值而不是让 `log1p` 收到负数；
/// - 记 `L = log1p(x / lambda)`、`t = alpha L`：`sf = exp(-t)`、`logsf = -t`，右尾不经过相减；
/// - `cdf = -expm1(-t)`、`logcdf = ln(-expm1(-t))`，左端 `t` 很小时 `-expm1(-t) ≈ t` 不丢有效位；
/// - `ppf(p) = lambda expm1(-log1p(-p) / alpha)`、`isf(p) = lambda expm1(-ln p / alpha)`，端点 `0` / `+inf`。
///   与 Pareto I 型的差别只在尺度点：这里下界固定为 0，尾部量全走 `log1p(x / lambda)`。

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的极限值。
fn _lomax_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`alpha > 0`、`lambda > 0`。
fn _lomax_check(alpha : Double, lambda : Double, name : String) -> Unit raise {
  if !(alpha > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: alpha must be positive")
  }
  if !(lambda > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: lambda must be positive")
  }
}

///|
/// Lomax 分布 Lomax(alpha, lambda) 的密度函数：`alpha / lambda * (1 + x / lambda)^(-alpha - 1)`。
pub fn lomax_pdf(x : Double, alpha : Double, lambda : Double) -> Double raise {
  _lomax_check(alpha, lambda, "lomax_pdf")
  let l = @maths.log1p(_lomax_clamp(x) / lambda)
  alpha / lambda * @math.exp(-(alpha + 1.0) * l)
}

///|
/// Lomax 分布的对数密度函数：`ln(alpha / lambda) - (alpha + 1) log1p(x / lambda)`。
pub fn lomax_logpdf(
  x : Double,
  alpha : Double,
  lambda : Double,
) -> Double raise {
  _lomax_check(alpha, lambda, "lomax_logpdf")
  let l = @maths.log1p(_lomax_clamp(x) / lambda)
  @math.ln(alpha / lambda) - (alpha + 1.0) * l
}

///|
/// Lomax 分布的分布函数：`1 - (1 + x / lambda)^(-alpha)`，左端用 `expm1` 保精度。
pub fn lomax_cdf(x : Double, alpha : Double, lambda : Double) -> Double raise {
  _lomax_check(alpha, lambda, "lomax_cdf")
  -@maths.expm1(-alpha * @maths.log1p(_lomax_clamp(x) / lambda))
}

///|
/// Lomax 分布的对数分布函数：`ln(1 - exp(-t))`，走 `ln(-expm1(-t))` 的单条通路。
/// 远右尾（`t` 很大）处 `-expm1(-t)` 逼近 1，`ln` 的绝对误差退到 1e-16 量级，不再承诺相对精度。
pub fn lomax_logcdf(
  x : Double,
  alpha : Double,
  lambda : Double,
) -> Double raise {
  _lomax_check(alpha, lambda, "lomax_logcdf")
  @math.ln(-@maths.expm1(-alpha * @maths.log1p(_lomax_clamp(x) / lambda)))
}

///|
/// Lomax 分布的上尾概率 `1 - cdf`：`(1 + x / lambda)^(-alpha)`，不做相减。
pub fn lomax_sf(x : Double, alpha : Double, lambda : Double) -> Double raise {
  _lomax_check(alpha, lambda, "lomax_sf")
  @math.exp(-alpha * @maths.log1p(_lomax_clamp(x) / lambda))
}

///|
/// Lomax 分布的对数上尾概率：`-alpha log1p(x / lambda)`，不下溢成 `-inf`。
pub fn lomax_logsf(x : Double, alpha : Double, lambda : Double) -> Double raise {
  _lomax_check(alpha, lambda, "lomax_logsf")
  -alpha * @maths.log1p(_lomax_clamp(x) / lambda)
}

///|
/// Lomax 分布的分位数函数：`lambda expm1(-log1p(-p) / alpha)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn lomax_ppf(p : Double, alpha : Double, lambda : Double) -> Double raise {
  _lomax_check(alpha, lambda, "lomax_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("lomax_ppf: p must be inside [0, 1]")
  }
  lambda * @maths.expm1(-@maths.log1p(-p) / alpha)
}

///|
/// Lomax 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`lambda expm1(-ln p / alpha)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn lomax_isf(p : Double, alpha : Double, lambda : Double) -> Double raise {
  _lomax_check(alpha, lambda, "lomax_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("lomax_isf: p must be inside [0, 1]")
  }
  lambda * @maths.expm1(-@math.ln(p) / alpha)
}
