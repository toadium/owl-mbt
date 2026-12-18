///|
/// 逆卡方分布 InvChi2(k) 的密度与分布函数，支撑 `x > 0`。覆盖 pdf / logpdf / cdf /
/// logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：`InvChi2(k) = InvGamma(k / 2, 1 / 2)`，八个入口整体委托 `inverse_gamma_*`，
/// 不重复推导公式；`k > 0`，支撑端点与分位端点由被委托方统一给出。

///|
/// 参数校验：`k > 0`。
fn _inverse_chi2_check(k : Double, name : String) -> Unit raise {
  if !(k > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: k must be positive")
  }
}

///|
/// 逆卡方分布的对数密度函数。
pub fn inverse_chi2_logpdf(x : Double, k : Double) -> Double raise {
  _inverse_chi2_check(k, "inverse_chi2_logpdf")
  inverse_gamma_logpdf(x, 0.5 * k, 0.5)
}

///|
/// 逆卡方分布的密度函数。
pub fn inverse_chi2_pdf(x : Double, k : Double) -> Double raise {
  _inverse_chi2_check(k, "inverse_chi2_pdf")
  inverse_gamma_pdf(x, 0.5 * k, 0.5)
}

///|
/// 逆卡方分布的分布函数。
pub fn inverse_chi2_cdf(x : Double, k : Double) -> Double raise {
  _inverse_chi2_check(k, "inverse_chi2_cdf")
  inverse_gamma_cdf(x, 0.5 * k, 0.5)
}

///|
/// 逆卡方分布的对数分布函数。
pub fn inverse_chi2_logcdf(x : Double, k : Double) -> Double raise {
  _inverse_chi2_check(k, "inverse_chi2_logcdf")
  inverse_gamma_logcdf(x, 0.5 * k, 0.5)
}

///|
/// 逆卡方分布的上尾概率。
pub fn inverse_chi2_sf(x : Double, k : Double) -> Double raise {
  _inverse_chi2_check(k, "inverse_chi2_sf")
  inverse_gamma_sf(x, 0.5 * k, 0.5)
}

///|
/// 逆卡方分布的对数上尾概率。
pub fn inverse_chi2_logsf(x : Double, k : Double) -> Double raise {
  _inverse_chi2_check(k, "inverse_chi2_logsf")
  inverse_gamma_logsf(x, 0.5 * k, 0.5)
}

///|
/// 逆卡方分布的分位数函数。
pub fn inverse_chi2_ppf(p : Double, k : Double) -> Double raise {
  _inverse_chi2_check(k, "inverse_chi2_ppf")
  inverse_gamma_ppf(p, 0.5 * k, 0.5)
}

///|
/// 逆卡方分布的生存函数反函数。
pub fn inverse_chi2_isf(p : Double, k : Double) -> Double raise {
  _inverse_chi2_check(k, "inverse_chi2_isf")
  inverse_gamma_isf(p, 0.5 * k, 0.5)
}
