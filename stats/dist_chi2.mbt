///|
/// 卡方分布 χ²(k) 的密度与分布函数（自由度 k）。
/// χ²(k) 就是 Gamma(k/2, 2)，所有入口都委托给 `dist_gamma.mbt`，
/// 这里只负责参数校验与 `k/2`、`2` 的换算，保证两条路径的数值完全同源。

///|
/// 参数校验：`k > 0`。
fn _chi2_check(k : Double, name : String) -> Unit raise {
  if !(k > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: k must be positive")
  }
}

///|
/// 卡方分布 χ²(k) 的对数密度函数；`x < 0` 时为 `-inf`。
pub fn chi2_logpdf(x : Double, k : Double) -> Double raise {
  _chi2_check(k, "chi2_logpdf")
  gamma_logpdf(x, 0.5 * k, 2.0)
}

///|
/// 卡方分布 χ²(k) 的密度函数。
pub fn chi2_pdf(x : Double, k : Double) -> Double raise {
  _chi2_check(k, "chi2_pdf")
  gamma_pdf(x, 0.5 * k, 2.0)
}

///|
/// 卡方分布 χ²(k) 的分布函数。
pub fn chi2_cdf(x : Double, k : Double) -> Double raise {
  _chi2_check(k, "chi2_cdf")
  gamma_cdf(x, 0.5 * k, 2.0)
}

///|
/// 卡方分布的对数分布函数；下溢时返回 `-inf`。
pub fn chi2_logcdf(x : Double, k : Double) -> Double raise {
  _chi2_check(k, "chi2_logcdf")
  gamma_logcdf(x, 0.5 * k, 2.0)
}

///|
/// 卡方分布的上尾概率，不与 `cdf` 相减。
pub fn chi2_sf(x : Double, k : Double) -> Double raise {
  _chi2_check(k, "chi2_sf")
  gamma_sf(x, 0.5 * k, 2.0)
}

///|
/// 卡方分布的对数上尾概率；下溢时返回 `-inf`。
pub fn chi2_logsf(x : Double, k : Double) -> Double raise {
  _chi2_check(k, "chi2_logsf")
  gamma_logsf(x, 0.5 * k, 2.0)
}

///|
/// 卡方分布的分位数函数。`p` 必须落在 `[0, 1]`；端点返回 `0` / `inf`。
pub fn chi2_ppf(p : Double, k : Double) -> Double raise {
  _chi2_check(k, "chi2_ppf")
  gamma_ppf(p, 0.5 * k, 2.0)
}

///|
/// 卡方分布的生存函数反函数 `isf(p) = ppf(1 - p)`；上尾直接用 `Q` 求根。
pub fn chi2_isf(p : Double, k : Double) -> Double raise {
  _chi2_check(k, "chi2_isf")
  gamma_isf(p, 0.5 * k, 2.0)
}
