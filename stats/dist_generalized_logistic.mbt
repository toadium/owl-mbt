///|
/// 广义逻辑分布（Type I）GeneralizedLogistic(mu, s, alpha)：
/// `F(x) = (1 + exp(-z))^(-alpha)`、`z = (x - mu) / s`，覆盖率与尾部形状
/// 由 `alpha > 0` 控制（`alpha = 1` 即标准逻辑分布），支撑为整条实轴。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 精度口径：
/// - 参数 `s > 0`、`alpha > 0`；
/// - 四个尾量共用 `logcdf = -alpha * log1pexp(-z)`，`sf = -expm1(logcdf)`、
///   `logsf = log1mexp(logcdf)`，上尾不进 `1 - cdf` 的相消；
/// - `logpdf = ln alpha - ln s - z - (alpha + 1) * log1pexp(-z)`，密度在对数域成型；
/// - `ppf = mu - s ln(expm1(-ln q / alpha))`，`isf` 把 `-ln q` 换成 `-log1p(-q)`
///   两者都只做一次 `expm1` 与一次 `ln`，不做 `1 - q` 的代换；
/// - 端点：`ppf(0) = isf(1) = -inf`、`ppf(1) = isf(0) = +inf`。

///|
/// 参数校验：`s > 0` 且 `alpha > 0`。
fn _genlogistic_check(s : Double, alpha : Double, name : String) -> Unit raise {
  if !(s > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: s must be positive")
  }
  if !(alpha > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: alpha must be positive")
  }
}

///|
/// 广义逻辑分布的对数分布函数：`-alpha * log1pexp(-z)`。
pub fn generalized_logistic_logcdf(
  x : Double,
  mu : Double,
  s : Double,
  alpha : Double,
) -> Double raise {
  _genlogistic_check(s, alpha, "generalized_logistic_logcdf")
  let z = (x - mu) / s
  -alpha * @maths.log1pexp(-z)
}

///|
/// 广义逻辑分布的分布函数：`(1 + exp(-z))^(-alpha)`。
pub fn generalized_logistic_cdf(
  x : Double,
  mu : Double,
  s : Double,
  alpha : Double,
) -> Double raise {
  @math.exp(generalized_logistic_logcdf(x, mu, s, alpha))
}

///|
/// 广义逻辑分布的上尾概率：`-expm1(logcdf)`，不经过 `1 - cdf`。
pub fn generalized_logistic_sf(
  x : Double,
  mu : Double,
  s : Double,
  alpha : Double,
) -> Double raise {
  -@maths.expm1(generalized_logistic_logcdf(x, mu, s, alpha))
}

///|
/// 广义逻辑分布的对数上尾概率：`log1mexp(logcdf)`。
pub fn generalized_logistic_logsf(
  x : Double,
  mu : Double,
  s : Double,
  alpha : Double,
) -> Double raise {
  @maths.log1mexp(generalized_logistic_logcdf(x, mu, s, alpha))
}

///|
/// 广义逻辑分布的对数密度函数：
/// `ln alpha - ln s - z - (alpha + 1) * log1pexp(-z)`。
pub fn generalized_logistic_logpdf(
  x : Double,
  mu : Double,
  s : Double,
  alpha : Double,
) -> Double raise {
  _genlogistic_check(s, alpha, "generalized_logistic_logpdf")
  let z = (x - mu) / s
  @math.ln(alpha) - @math.ln(s) - z - (alpha + 1.0) * @maths.log1pexp(-z)
}

///|
/// 广义逻辑分布的密度函数。
pub fn generalized_logistic_pdf(
  x : Double,
  mu : Double,
  s : Double,
  alpha : Double,
) -> Double raise {
  @math.exp(generalized_logistic_logpdf(x, mu, s, alpha))
}

///|
/// 广义逻辑分布的分位数函数。`q` 必须落在 `[0, 1]`，端点取到 `±inf`。
pub fn generalized_logistic_ppf(
  q : Double,
  mu : Double,
  s : Double,
  alpha : Double,
) -> Double raise {
  _genlogistic_check(s, alpha, "generalized_logistic_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "generalized_logistic_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return -1.0 / 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  mu - s * @math.ln(@maths.expm1(-@math.ln(q) / alpha))
}

///|
/// 广义逻辑分布的生存函数反函数 `isf(q)`：`-ln q` 换成 `-log1p(-q)`，
/// 端点取到 `+inf` / `-inf`。
pub fn generalized_logistic_isf(
  q : Double,
  mu : Double,
  s : Double,
  alpha : Double,
) -> Double raise {
  _genlogistic_check(s, alpha, "generalized_logistic_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "generalized_logistic_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return -1.0 / 0.0
  }
  mu - s * @math.ln(@maths.expm1(-@maths.log1p(-q) / alpha))
}
