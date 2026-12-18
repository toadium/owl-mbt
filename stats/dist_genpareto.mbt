///|
/// 广义 Pareto 分布 GPD(xi, sigma) 的密度与分布函数（极值理论里的 peaks-over-threshold
/// 分布）。覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 形状 `xi` 取任意实数、尺度 `sigma > 0`：
/// - `xi > 0`：支撑 `[0, +inf)`，重尾（Pareto 型）；
/// - `xi = 0`：退化为 `Exp(1 / sigma)`；
/// - `xi < 0`：支撑 `[0, -sigma / xi]`，短尾、有上界。
///
/// 精度口径：
/// - 记 `t = xi x / sigma`、`H = -log1p(t) / xi`（`xi = 0` 时 `H = -x / sigma`），
///   四个尾量由同一个 `H` 派生：`logsf = H`、`sf = exp H`、`cdf = -expm1 H`、
///   `logcdf = ln(-expm1 H)`，两侧都不写 `1 - cdf`；
/// - `logpdf = (xi + 1) H - ln sigma`、`pdf = exp((xi + 1) H) / sigma`，`logpdf` 不经过 `exp`；
/// - `ppf(p) = sigma ((1 - p)^(-xi) - 1) / xi`、`isf(p) = sigma (p^(-xi) - 1) / xi`，
///   两式都收在 `expm1` 上（`xi = 0` 时为 `-sigma log1p(-p)` / `-sigma ln p`），
///   `p` 取端点时由 `ln 0 = -inf` 自然落到 `+inf` 或上界 `-sigma / xi`；
/// - 支撑外：`x < 0` 取 `(pdf 0, logpdf -inf, cdf 0, logcdf -inf, sf 1, logsf 0)`；
///   `xi < 0` 且 `x > -sigma / xi` 取 `(0, -inf, 1, 0, 0, -inf)`。
///   上界本身不算支撑外，由 `log1p(-1) = -inf` 取到极限。

///|
/// 参数校验：`sigma > 0`；`xi` 不作限制。
fn _genpareto_check(xi : Double, sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
  if xi != xi {
    raise @core.OwlError::InvalidArgument("\{name}: xi must not be NaN")
  }
}

///|
/// 支撑下界外：`x < 0`。
fn _genpareto_below(x : Double) -> Bool {
  x < 0.0
}

///|
/// 支撑上界外：只在 `xi < 0` 时存在上界 `-sigma / xi`。
fn _genpareto_above(x : Double, xi : Double, sigma : Double) -> Bool {
  if xi < 0.0 {
    x > -sigma / xi
  } else {
    false
  }
}

///|
/// 核心尾量 `H = -log1p(t) / xi`，`xi = 0` 时取极限 `-x / sigma`。
fn _genpareto_h(x : Double, xi : Double, sigma : Double) -> Double {
  if xi == 0.0 {
    -x / sigma
  } else {
    -@maths.log1p(xi * x / sigma) / xi
  }
}

///|
/// `(u^(-xi) - 1) / xi`，`xi = 0` 时取极限 `-ln u`。
fn _genpareto_pow(u : Double, xi : Double) -> Double {
  if xi == 0.0 {
    -@math.ln(u)
  } else {
    @maths.expm1(-xi * @math.ln(u)) / xi
  }
}

///|
/// 广义 Pareto 分布 GPD(xi, sigma) 的密度函数：`exp((xi + 1) H) / sigma`。
pub fn genpareto_pdf(x : Double, xi : Double, sigma : Double) -> Double raise {
  _genpareto_check(xi, sigma, "genpareto_pdf")
  if _genpareto_below(x) {
    return 0.0
  }
  if _genpareto_above(x, xi, sigma) {
    return 0.0
  }
  @math.exp((xi + 1.0) * _genpareto_h(x, xi, sigma)) / sigma
}

///|
/// 广义 Pareto 分布的对数密度函数：`(xi + 1) H - ln sigma`。
pub fn genpareto_logpdf(
  x : Double,
  xi : Double,
  sigma : Double,
) -> Double raise {
  _genpareto_check(xi, sigma, "genpareto_logpdf")
  if _genpareto_below(x) {
    return -1.0 / 0.0
  }
  if _genpareto_above(x, xi, sigma) {
    return -1.0 / 0.0
  }
  (xi + 1.0) * _genpareto_h(x, xi, sigma) - @math.ln(sigma)
}

///|
/// 广义 Pareto 分布的分布函数：`-expm1(H)`，支撑外取下界 0 或上界 1。
pub fn genpareto_cdf(x : Double, xi : Double, sigma : Double) -> Double raise {
  _genpareto_check(xi, sigma, "genpareto_cdf")
  if _genpareto_below(x) {
    return 0.0
  }
  if _genpareto_above(x, xi, sigma) {
    return 1.0
  }
  -@maths.expm1(_genpareto_h(x, xi, sigma))
}

///|
/// 广义 Pareto 分布的对数分布函数：`ln(-expm1 H)`。
pub fn genpareto_logcdf(
  x : Double,
  xi : Double,
  sigma : Double,
) -> Double raise {
  _genpareto_check(xi, sigma, "genpareto_logcdf")
  if _genpareto_below(x) {
    return -1.0 / 0.0
  }
  if _genpareto_above(x, xi, sigma) {
    return 0.0
  }
  @math.ln(-@maths.expm1(_genpareto_h(x, xi, sigma)))
}

///|
/// 广义 Pareto 分布的上尾概率 `1 - cdf`：`exp H`，不与 `cdf` 相减。
pub fn genpareto_sf(x : Double, xi : Double, sigma : Double) -> Double raise {
  _genpareto_check(xi, sigma, "genpareto_sf")
  if _genpareto_below(x) {
    return 1.0
  }
  if _genpareto_above(x, xi, sigma) {
    return 0.0
  }
  @math.exp(_genpareto_h(x, xi, sigma))
}

///|
/// 广义 Pareto 分布的对数上尾概率：`H`，远右尾不下溢。
pub fn genpareto_logsf(x : Double, xi : Double, sigma : Double) -> Double raise {
  _genpareto_check(xi, sigma, "genpareto_logsf")
  if _genpareto_below(x) {
    return 0.0
  }
  if _genpareto_above(x, xi, sigma) {
    return -1.0 / 0.0
  }
  _genpareto_h(x, xi, sigma)
}

///|
/// 广义 Pareto 分布的分位数函数：`sigma ((1 - p)^(-xi) - 1) / xi`。
/// `p` 必须落在 `[0, 1]`；`xi > 0` 时 `p = 1` 取到 `+inf`，
/// `xi < 0` 时 `p = 1` 取到上界 `-sigma / xi`。
pub fn genpareto_ppf(p : Double, xi : Double, sigma : Double) -> Double raise {
  _genpareto_check(xi, sigma, "genpareto_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "genpareto_ppf: p must be inside [0, 1]",
    )
  }
  sigma * _genpareto_pow(1.0 - p, xi)
}

///|
/// 广义 Pareto 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`sigma (p^(-xi) - 1) / xi`。
/// `p` 必须落在 `[0, 1]`；`p = 0` 取到 `+inf` 或上界。
pub fn genpareto_isf(p : Double, xi : Double, sigma : Double) -> Double raise {
  _genpareto_check(xi, sigma, "genpareto_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "genpareto_isf: p must be inside [0, 1]",
    )
  }
  sigma * _genpareto_pow(p, xi)
}
