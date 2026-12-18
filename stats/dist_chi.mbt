///|
/// 卡方（Chi）分布 Chi(k) 的密度与分布函数：`X = sqrt(Y)`、`Y ~ chi2(k)`，
/// 即 `k` 个独立标准正态的模长。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - 自由度 `k > 0`；支撑 `x >= 0`，`x < 0` 取 0（左侧无质量）；
/// - `logpdf = (1 - k/2) ln 2 + (k - 1) ln x - x^2 / 2 - ln Gamma(k/2)`，
///   直接在对数域成型，`pdf = exp(logpdf)`，不写 `2 x f_chi2(x^2)` 的乘积；
/// - `cdf` / `sf` / `logcdf` / `logsf` 整体委托 `chi2_*` 于 `x^2`：两侧各走一次
///   卡方的上下尾，互不相减，与 `chi2` 逐位同源；
/// - `ppf(p) = sqrt(chi2_ppf(p, k))`、`isf(p) = sqrt(chi2_isf(p, k))`，两根都取
///   非负根；`k = 1` 退化为半正态、`k = 2` 退化为 Rayleigh、`k = 3` 退化为 Maxwell，
///   测试里逐点比对三族。
///
/// `x = 0` 处 `(k - 1) ln x` 是 `0 * -inf`，按 `k` 与 1 的关系单独成支。

///|
/// `ln 2`。
let _chi_ln2 : Double = 0.6931471805599453

///|
/// `ln sqrt(2 / pi) = ln 2 / 2 - ln(2 pi) / 2`，即 `k = 1` 时 `x = 0` 处的对数密度。
let _chi_ln_2_over_pi_half : Double = -0.22579135264472744

///|
/// 参数校验：`k > 0`。
fn _chi_check(k : Double, name : String) -> Unit raise {
  if !(k > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: k must be positive")
  }
}

///|
/// 卡方分布 Chi(k) 的对数密度函数；`x < 0` 为 `-inf`，`x = 0` 按 `k` 分三支。
pub fn chi_logpdf(x : Double, k : Double) -> Double raise {
  _chi_check(k, "chi_logpdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  if x == 0.0 {
    return if k > 1.0 {
      -1.0 / 0.0
    } else if k == 1.0 {
      _chi_ln_2_over_pi_half
    } else {
      1.0 / 0.0
    }
  }
  (1.0 - 0.5 * k) * _chi_ln2 +
  (k - 1.0) * @math.ln(x) -
  0.5 * x * x -
  @maths.log_gamma(0.5 * k)
}

///|
/// 卡方分布 Chi(k) 的密度函数，由对数密度取一次 `exp`。
pub fn chi_pdf(x : Double, k : Double) -> Double raise {
  _chi_check(k, "chi_pdf")
  @math.exp(chi_logpdf(x, k))
}

///|
/// 卡方分布 Chi(k) 的分布函数 `P(chi2(k) <= x^2)`。
pub fn chi_cdf(x : Double, k : Double) -> Double raise {
  _chi_check(k, "chi_cdf")
  if x <= 0.0 {
    return 0.0
  }
  chi2_cdf(x * x, k)
}

///|
/// 卡方分布的对数分布函数；`x <= 0` 与左尾下溢时返回 `-inf`。
pub fn chi_logcdf(x : Double, k : Double) -> Double raise {
  _chi_check(k, "chi_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  chi2_logcdf(x * x, k)
}

///|
/// 卡方分布的上尾概率 `P(chi2(k) > x^2)`，不与 `cdf` 相减。
pub fn chi_sf(x : Double, k : Double) -> Double raise {
  _chi_check(k, "chi_sf")
  if x <= 0.0 {
    return 1.0
  }
  chi2_sf(x * x, k)
}

///|
/// 卡方分布的对数上尾概率；右尾下溢时返回 `-inf`。
pub fn chi_logsf(x : Double, k : Double) -> Double raise {
  _chi_check(k, "chi_logsf")
  if x <= 0.0 {
    return 0.0
  }
  chi2_logsf(x * x, k)
}

///|
/// 卡方分布的分位数函数 `sqrt(chi2_ppf(p, k))`。`p` 必须落在 `[0, 1]`，
/// 端点分别取到 `0` 与 `+inf`。
pub fn chi_ppf(p : Double, k : Double) -> Double raise {
  _chi_check(k, "chi_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("chi_ppf: p must be inside [0, 1]")
  }
  @maths.sqrt(chi2_ppf(p, k))
}

///|
/// 卡方分布的生存函数反函数 `sqrt(chi2_isf(p, k))`。`p` 必须落在 `[0, 1]`，
/// 端点分别取到 `+inf` 与 `0`。
pub fn chi_isf(p : Double, k : Double) -> Double raise {
  _chi_check(k, "chi_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("chi_isf: p must be inside [0, 1]")
  }
  @maths.sqrt(chi2_isf(p, k))
}
