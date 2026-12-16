///|
/// Pareto I 型分布 Pareto(alpha, xm) 的密度与分布函数。移植自 owl 的 ox_pareto 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `pareto_rvs`。
///
/// 精度口径：
/// - 形状 `alpha > 0`、尺度（支撑下界）`xm > 0`；支撑 `x >= xm`，`x < xm` 时密度与分布函数都为 0；
/// - 尾部量一律先取 `L = ln(x / xm)`：`sf = exp(-alpha * L)`、`logsf = -alpha * L`，不做 `1 - cdf`；
/// - `cdf = -expm1(-alpha * L)`，小 `alpha * L` 一侧靠 `expm1` 保有效位；
/// - `logcdf = log1p(-exp(-alpha * L))`，右尾衰减为 `-exp(-alpha * L)`，不下溢成 `-inf`；
/// - `ppf(p) = xm * exp(-log1p(-p) / alpha)`、`isf(p) = xm * exp(-ln(p) / alpha)`，端点 `xm` / `+inf`。

///|
/// 参数校验：`alpha > 0`、`xm > 0`。
fn _pareto_check(alpha : Double, xm : Double, name : String) -> Unit raise {
  if !(alpha > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: alpha must be positive")
  }
  if !(xm > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: xm must be positive")
  }
}

///|
/// Pareto 分布 Pareto(alpha, xm) 的密度函数。
pub fn pareto_pdf(x : Double, alpha : Double, xm : Double) -> Double raise {
  _pareto_check(alpha, xm, "pareto_pdf")
  if x < xm {
    0.0
  } else {
    alpha * @maths.pow(xm / x, alpha) / x
  }
}

///|
/// Pareto 分布的对数密度函数：`ln alpha + alpha ln xm - (alpha + 1) ln x`。
pub fn pareto_logpdf(x : Double, alpha : Double, xm : Double) -> Double raise {
  _pareto_check(alpha, xm, "pareto_logpdf")
  if x < xm {
    -1.0 / 0.0
  } else {
    @math.ln(alpha) + alpha * (@math.ln(xm) - @math.ln(x)) - @math.ln(x)
  }
}

///|
/// Pareto 分布的分布函数：支撑内 `1 - (xm / x)^alpha`，支撑外取 0。
pub fn pareto_cdf(x : Double, alpha : Double, xm : Double) -> Double raise {
  _pareto_check(alpha, xm, "pareto_cdf")
  if x < xm {
    0.0
  } else {
    -@maths.expm1(-alpha * @math.ln(x / xm))
  }
}

///|
/// Pareto 分布的对数分布函数：`log1p(-exp(-alpha * L))`，右尾不丢有效位。
pub fn pareto_logcdf(x : Double, alpha : Double, xm : Double) -> Double raise {
  _pareto_check(alpha, xm, "pareto_logcdf")
  if x < xm {
    -1.0 / 0.0
  } else {
    @maths.log1p(-@math.exp(-alpha * @math.ln(x / xm)))
  }
}

///|
/// Pareto 分布的上尾概率 `1 - cdf`：`exp(-alpha * L)`，与 `cdf` 同源不做相减。
pub fn pareto_sf(x : Double, alpha : Double, xm : Double) -> Double raise {
  _pareto_check(alpha, xm, "pareto_sf")
  if x < xm {
    1.0
  } else {
    @math.exp(-alpha * @math.ln(x / xm))
  }
}

///|
/// Pareto 分布的对数上尾概率：`-alpha * ln(x / xm)`，远右尾不丢位数。
pub fn pareto_logsf(x : Double, alpha : Double, xm : Double) -> Double raise {
  _pareto_check(alpha, xm, "pareto_logsf")
  if x < xm {
    0.0
  } else {
    -alpha * @math.ln(x / xm)
  }
}

///|
/// Pareto 分布的分位数函数：`xm * exp(-log1p(-p) / alpha)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `xm` 与 `+inf`。
pub fn pareto_ppf(p : Double, alpha : Double, xm : Double) -> Double raise {
  _pareto_check(alpha, xm, "pareto_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("pareto_ppf: p must be inside [0, 1]")
  }
  xm * @math.exp(-@maths.log1p(-p) / alpha)
}

///|
/// Pareto 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`xm * exp(-ln(p) / alpha)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `xm`。
pub fn pareto_isf(p : Double, alpha : Double, xm : Double) -> Double raise {
  _pareto_check(alpha, xm, "pareto_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("pareto_isf: p must be inside [0, 1]")
  }
  xm * @math.exp(-@math.ln(p) / alpha)
}
