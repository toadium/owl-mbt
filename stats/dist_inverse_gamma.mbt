///|
/// 逆 Gamma 分布 InvGamma(alpha, beta) 的密度与分布函数，支撑 `x > 0`。覆盖 pdf / logpdf /
/// cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `alpha > 0`、`beta > 0`；支撑 `(0, +inf)`，`x <= 0` 处按端点取 `0` / `1`；
/// - 若 `Y ~ Gamma(alpha, 1)`，则 `beta / Y ~ InvGamma(alpha, beta)`，于是
///   `cdf(x) = Q(alpha, beta / x) = gamma_sf(beta / x, alpha, 1)`、
///   `sf(x) = P(alpha, beta / x) = gamma_cdf(beta / x, alpha, 1)`——两侧各走一侧不完全 Gamma，
///   不写 `1 - cdf`；
/// - `logpdf = alpha ln beta - ln Gamma(alpha) - (alpha + 1) ln x - beta / x`，先在对数域成型再取
///   一次 `exp`，`beta^alpha` 不会在中间步骤溢出；
/// - `ppf(p) = beta / gamma_isf(p, alpha, 1)`、`isf(p) = beta / gamma_ppf(p, alpha, 1)`：
///   上侧与下侧各用一侧的 Gamma 分位，`p -> 1` 时无 `1 - p` 相消。

///|
/// 参数校验：`alpha > 0` 且 `beta > 0`。
fn _inverse_gamma_check(
  alpha : Double,
  beta : Double,
  name : String,
) -> Unit raise {
  if !(alpha > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: alpha must be positive")
  }
  if !(beta > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: beta must be positive")
  }
}

///|
/// 逆 Gamma 分布的对数密度函数，支撑外取 `-inf`。
pub fn inverse_gamma_logpdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _inverse_gamma_check(alpha, beta, "inverse_gamma_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  alpha * @math.ln(beta) -
  @maths.log_gamma(alpha) -
  (alpha + 1.0) * @math.ln(x) -
  beta / x
}

///|
/// 逆 Gamma 分布的密度函数。
pub fn inverse_gamma_pdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _inverse_gamma_check(alpha, beta, "inverse_gamma_pdf")
  if x <= 0.0 {
    return 0.0
  }
  @math.exp(inverse_gamma_logpdf(x, alpha, beta))
}

///|
/// 逆 Gamma 分布的分布函数 `Q(alpha, beta / x)`。
pub fn inverse_gamma_cdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _inverse_gamma_check(alpha, beta, "inverse_gamma_cdf")
  if x <= 0.0 {
    return 0.0
  }
  gamma_sf(beta / x, alpha, 1.0)
}

///|
/// 逆 Gamma 分布的对数分布函数。
pub fn inverse_gamma_logcdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _inverse_gamma_check(alpha, beta, "inverse_gamma_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  gamma_logsf(beta / x, alpha, 1.0)
}

///|
/// 逆 Gamma 分布的上尾概率 `P(alpha, beta / x)`。
pub fn inverse_gamma_sf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _inverse_gamma_check(alpha, beta, "inverse_gamma_sf")
  if x <= 0.0 {
    return 1.0
  }
  gamma_cdf(beta / x, alpha, 1.0)
}

///|
/// 逆 Gamma 分布的对数上尾概率。
pub fn inverse_gamma_logsf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _inverse_gamma_check(alpha, beta, "inverse_gamma_logsf")
  if x <= 0.0 {
    return 0.0
  }
  gamma_logcdf(beta / x, alpha, 1.0)
}

///|
/// 逆 Gamma 分布的分位数函数 `beta / gamma_isf(p, alpha, 1)`。
/// `p` 必须落在 `[0, 1]`；`p = 0` 取下界 `0`、`p = 1` 取 `+inf`。
pub fn inverse_gamma_ppf(
  p : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _inverse_gamma_check(alpha, beta, "inverse_gamma_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "inverse_gamma_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    0.0
  } else {
    beta / gamma_isf(p, alpha, 1.0)
  }
}

///|
/// 逆 Gamma 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`beta / gamma_ppf(p, alpha, 1)`。
pub fn inverse_gamma_isf(
  p : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _inverse_gamma_check(alpha, beta, "inverse_gamma_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "inverse_gamma_isf: p must be inside [0, 1]",
    )
  }
  if p == 1.0 {
    0.0
  } else {
    beta / gamma_ppf(p, alpha, 1.0)
  }
}
