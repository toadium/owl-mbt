///|
/// Gumbel（极值 I 型）分布 Gumbel(mu, beta) 的密度与分布函数。移植自 owl 的 ox_gumbel 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `gumbel_rvs`。
///
/// 精度口径：
/// - 位置 `mu` 无约束、尺度 `beta > 0`；支撑为全体实数，没有支撑分支；
/// - 记 `z = (x - mu) / beta`、`u = exp(-z)`：`pdf = u * exp(-u) / beta`、`logpdf = -z - u - ln beta`；
/// - `cdf = exp(-u)`、`logcdf = -u`，都是单次 `exp`，不做 `1 - sf`；
/// - `sf = -expm1(-u)`；`logsf = ln(1 - exp(-u)) = ln(-expm1(-u))`，两端都不丢有效位；
/// - `ppf(p) = mu - beta ln(-ln p)`、`isf(p) = mu - beta ln(-ln(1 - p))`，端点 `∓inf`。

///|
/// `ln(1 - exp(-u))`，`u > 0`：`-expm1(-u)` 在 `u` 很小时仍保相对精度，取对数不需要分支。
fn _gumbel_log1mexp(u : Double) -> Double {
  @math.ln(-@maths.expm1(-u))
}

///|
/// 参数校验：`beta > 0`。
fn _gumbel_check(beta : Double, name : String) -> Unit raise {
  if !(beta > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: beta must be positive")
  }
}

///|
/// Gumbel 分布 Gumbel(mu, beta) 的密度函数：`u * exp(-u) / beta`，`u = exp(-(x - mu) / beta)`。
pub fn gumbel_pdf(x : Double, mu : Double, beta : Double) -> Double raise {
  _gumbel_check(beta, "gumbel_pdf")
  let u = @math.exp(-(x - mu) / beta)
  u * @math.exp(-u) / beta
}

///|
/// Gumbel 分布的对数密度函数：`-(z + u) - ln beta`，`z = (x - mu) / beta`。
pub fn gumbel_logpdf(x : Double, mu : Double, beta : Double) -> Double raise {
  _gumbel_check(beta, "gumbel_logpdf")
  let z = (x - mu) / beta
  -(z + @math.exp(-z)) - @math.ln(beta)
}

///|
/// Gumbel 分布的分布函数：`exp(-u)`，`u = exp(-(x - mu) / beta)`。
pub fn gumbel_cdf(x : Double, mu : Double, beta : Double) -> Double raise {
  _gumbel_check(beta, "gumbel_cdf")
  @math.exp(-@math.exp(-(x - mu) / beta))
}

///|
/// Gumbel 分布的对数分布函数：`-u`，左尾不下溢成 `-inf`。
pub fn gumbel_logcdf(x : Double, mu : Double, beta : Double) -> Double raise {
  _gumbel_check(beta, "gumbel_logcdf")
  -@math.exp(-(x - mu) / beta)
}

///|
/// Gumbel 分布的上尾概率 `1 - cdf`：`-expm1(-u)`，与 `cdf` 同源不做相减。
pub fn gumbel_sf(x : Double, mu : Double, beta : Double) -> Double raise {
  _gumbel_check(beta, "gumbel_sf")
  -@maths.expm1(-@math.exp(-(x - mu) / beta))
}

///|
/// Gumbel 分布的对数上尾概率：`ln(1 - exp(-u))`，走 `_gumbel_log1mexp` 的单条通路。
pub fn gumbel_logsf(x : Double, mu : Double, beta : Double) -> Double raise {
  _gumbel_check(beta, "gumbel_logsf")
  _gumbel_log1mexp(@math.exp(-(x - mu) / beta))
}

///|
/// Gumbel 分布的分位数函数：`mu - beta ln(-ln p)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `-inf` 与 `+inf`。
pub fn gumbel_ppf(p : Double, mu : Double, beta : Double) -> Double raise {
  _gumbel_check(beta, "gumbel_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("gumbel_ppf: p must be inside [0, 1]")
  }
  mu - beta * @math.ln(-@math.ln(p))
}

///|
/// Gumbel 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`mu - beta ln(-ln(1 - p))`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `-inf`。
pub fn gumbel_isf(p : Double, mu : Double, beta : Double) -> Double raise {
  _gumbel_check(beta, "gumbel_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("gumbel_isf: p must be inside [0, 1]")
  }
  mu - beta * @math.ln(-@maths.log1p(-p))
}
