///|
/// 广义正态分布（对称指数幂分布）GeneralizedNormal(mu, alpha, beta)：
/// `f(x) = beta / (2 alpha Gamma(1/beta)) exp(-(|x - mu| / alpha)^beta)`。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 精度口径：
/// - 参数 `alpha > 0`、`beta > 0`，支撑为整条实轴；
/// - `t = (|x - mu| / alpha)^beta`，上半部用上尾的 `Q(1/beta, t)` 表达：
///   `cdf = 1 - loss`、`sf = 1/2 Q`（`x >= mu`），下半部 `cdf = 1/2 Q`、`sf = 1 - loss`；
/// - `logcdf` / `logsf` 把 `1 - Q/2` 收成一次 `log1p(-Q/2)`，不经过 `exp`；
/// - `ppf` / `isf` 解 `Q(1/beta, t) = 1 - 2q`（或 `2q - 1`）得到 `t = gamma_ppf(·, 1/beta, 1)`，
///   `x = mu ± alpha t^(1/beta)`；两侧互为镜像，不做 `1 - q` 的代换；
/// - 端点：`ppf(0) = isf(1) = -inf`、`ppf(1) = isf(0) = +inf`。
/// `beta = 2` 时退化为 `N(mu, alpha^2/2)`，`beta = 1` 时为拉普拉斯分布。

///|
/// 参数校验：`alpha > 0` 且 `beta > 0`。
fn _gennorm_check(alpha : Double, beta : Double, name : String) -> Unit raise {
  if !(alpha > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: alpha must be positive")
  }
  if !(beta > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: beta must be positive")
  }
}

///|
/// 广义正态分布的对数密度函数。
pub fn generalized_normal_logpdf(
  x : Double,
  mu : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _gennorm_check(alpha, beta, "generalized_normal_logpdf")
  let z = (x - mu) / alpha
  let t = @maths.pow(z.abs(), beta)
  @math.ln(beta) -
  @math.ln(2.0) -
  @math.ln(alpha) -
  @maths.log_gamma(1.0 / beta) -
  t
}

///|
/// 广义正态分布的密度函数。
pub fn generalized_normal_pdf(
  x : Double,
  mu : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  @math.exp(generalized_normal_logpdf(x, mu, alpha, beta))
}

///|
/// 广义正态分布的分布函数：上半轴 `1 - Q/2`，下半轴 `Q/2`。
pub fn generalized_normal_cdf(
  x : Double,
  mu : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _gennorm_check(alpha, beta, "generalized_normal_cdf")
  let z = (x - mu) / alpha
  let q = @maths.gamma_q(1.0 / beta, @maths.pow(z.abs(), beta))
  if z < 0.0 {
    0.5 * q
  } else {
    1.0 - 0.5 * q
  }
}

///|
/// 广义正态分布的上尾概率：与 `cdf` 互补的两支各自直接成型，不做 `1 - cdf`。
pub fn generalized_normal_sf(
  x : Double,
  mu : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _gennorm_check(alpha, beta, "generalized_normal_sf")
  let z = (x - mu) / alpha
  let q = @maths.gamma_q(1.0 / beta, @maths.pow(z.abs(), beta))
  if z < 0.0 {
    1.0 - 0.5 * q
  } else {
    0.5 * q
  }
}

///|
/// 广义正态分布的对数分布函数：`1 - Q/2` 收成 `log1p(-Q/2)`，下半轴为 `ln(Q/2)`。
pub fn generalized_normal_logcdf(
  x : Double,
  mu : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _gennorm_check(alpha, beta, "generalized_normal_logcdf")
  let z = (x - mu) / alpha
  let q = @maths.gamma_q(1.0 / beta, @maths.pow(z.abs(), beta))
  if z < 0.0 {
    @math.ln(q) - @math.ln(2.0)
  } else {
    @maths.log1p(-0.5 * q)
  }
}

///|
/// 广义正态分布的对数上尾概率：上半轴为 `ln(Q/2)`，下半轴为 `log1p(-Q/2)`。
pub fn generalized_normal_logsf(
  x : Double,
  mu : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _gennorm_check(alpha, beta, "generalized_normal_logsf")
  let z = (x - mu) / alpha
  let q = @maths.gamma_q(1.0 / beta, @maths.pow(z.abs(), beta))
  if z < 0.0 {
    @maths.log1p(-0.5 * q)
  } else {
    @math.ln(q) - @math.ln(2.0)
  }
}

///|
/// 广义正态分布的分位数函数。`q` 必须落在 `[0, 1]`，端点取到 `±inf`。
pub fn generalized_normal_ppf(
  q : Double,
  mu : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _gennorm_check(alpha, beta, "generalized_normal_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "generalized_normal_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return -1.0 / 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  let inv_beta = 1.0 / beta
  if q < 0.5 {
    let t = gamma_ppf(1.0 - 2.0 * q, inv_beta, 1.0)
    mu - alpha * @maths.pow(t, inv_beta)
  } else {
    let t = gamma_ppf(2.0 * q - 1.0, inv_beta, 1.0)
    mu + alpha * @maths.pow(t, inv_beta)
  }
}

///|
/// 广义正态分布的生存函数反函数 `isf(q)`：与 `ppf` 互为镜像，端点取到 `+inf` / `-inf`。
pub fn generalized_normal_isf(
  q : Double,
  mu : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _gennorm_check(alpha, beta, "generalized_normal_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "generalized_normal_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return -1.0 / 0.0
  }
  let inv_beta = 1.0 / beta
  if q < 0.5 {
    let t = gamma_ppf(1.0 - 2.0 * q, inv_beta, 1.0)
    mu + alpha * @maths.pow(t, inv_beta)
  } else {
    let t = gamma_ppf(2.0 * q - 1.0, inv_beta, 1.0)
    mu - alpha * @maths.pow(t, inv_beta)
  }
}
