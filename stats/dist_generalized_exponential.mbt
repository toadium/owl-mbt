///|
/// 广义指数分布（Generalized Exponential，Gupta–Kundu）GE(beta, lambda) 的密度与分布函数。
/// 形状参数 `beta > 0`、率参数 `lambda > 0`，支撑 `(0, +inf)`；
/// `beta = 1` 退化为 `Exponential(lambda)`。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 结构：取 `y = lambda x`、`w = 1 - exp(-y) = -expm1(-y) in (0, 1)`：
/// - `cdf = w^beta`，`pdf = beta lambda exp(-y) w^(beta - 1)`，`logpdf` 在对数域成型；
/// - `sf = 1 - w^beta = -expm1(beta ln w)`，`logsf = log1mexp(beta ln w)`，上尾不相减；
/// - `ppf(q) = -log1p(-q^(1 / beta)) / lambda`、`isf(q) = -log1p(-(1 - q)^(1 / beta)) / lambda`；
/// - 支撑外 `x <= 0`：`cdf = 0`、`sf = 1`、`logcdf = -inf`、`logsf = 0`、`pdf = 0`、`logpdf = -inf`；
/// - 端点：`ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`。

///|
/// 参数校验：`beta > 0` 且 `lambda > 0`。
fn _gexp_check(beta : Double, lambda : Double, name : String) -> Unit raise {
  if !(beta > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: beta must be positive")
  }
  if !(lambda > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: lambda must be positive")
  }
}

///|
/// `w = 1 - exp(-lambda x)`，仅对 `x > 0` 调用。
fn _gexp_w(x : Double, lambda : Double) -> Double {
  -@maths.expm1(-lambda * x)
}

///|
/// 广义指数分布的对数密度函数。
pub fn generalized_exponential_logpdf(
  x : Double,
  beta : Double,
  lambda : Double,
) -> Double raise {
  _gexp_check(beta, lambda, "generalized_exponential_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let y = lambda * x
  let w = _gexp_w(x, lambda)
  @math.ln(beta) + @math.ln(lambda) - y + (beta - 1.0) * @math.ln(w)
}

///|
/// 广义指数分布的密度函数。
pub fn generalized_exponential_pdf(
  x : Double,
  beta : Double,
  lambda : Double,
) -> Double raise {
  @math.exp(generalized_exponential_logpdf(x, beta, lambda))
}

///|
/// 广义指数分布的分布函数 `(1 - exp(-lambda x))^beta`。
pub fn generalized_exponential_cdf(
  x : Double,
  beta : Double,
  lambda : Double,
) -> Double raise {
  _gexp_check(beta, lambda, "generalized_exponential_cdf")
  if x <= 0.0 {
    return 0.0
  }
  @maths.pow(_gexp_w(x, lambda), beta)
}

///|
/// 广义指数分布的对数分布函数：`beta * ln(1 - exp(-lambda x))`。
pub fn generalized_exponential_logcdf(
  x : Double,
  beta : Double,
  lambda : Double,
) -> Double raise {
  _gexp_check(beta, lambda, "generalized_exponential_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  beta * @math.ln(_gexp_w(x, lambda))
}

///|
/// 广义指数分布的上尾概率 `1 - (1 - exp(-lambda x))^beta`，走 `-expm1` 不与 `cdf` 相减。
pub fn generalized_exponential_sf(
  x : Double,
  beta : Double,
  lambda : Double,
) -> Double raise {
  _gexp_check(beta, lambda, "generalized_exponential_sf")
  if x <= 0.0 {
    return 1.0
  }
  -@maths.expm1(beta * @math.ln(_gexp_w(x, lambda)))
}

///|
/// 广义指数分布的对数上尾概率：`log1mexp(beta * ln(1 - exp(-lambda x)))`。
pub fn generalized_exponential_logsf(
  x : Double,
  beta : Double,
  lambda : Double,
) -> Double raise {
  _gexp_check(beta, lambda, "generalized_exponential_logsf")
  if x <= 0.0 {
    return 0.0
  }
  @maths.log1mexp(beta * @math.ln(_gexp_w(x, lambda)))
}

///|
/// 广义指数分布的分位数函数：`-log1p(-q^(1 / beta)) / lambda`。
/// `q` 必须落在 `[0, 1]`，端点取到 `0` / `+inf`。
pub fn generalized_exponential_ppf(
  q : Double,
  beta : Double,
  lambda : Double,
) -> Double raise {
  _gexp_check(beta, lambda, "generalized_exponential_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "generalized_exponential_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  -@maths.log1p(-@maths.pow(q, 1.0 / beta)) / lambda
}

///|
/// 广义指数分布的生存函数反函数：`-log1p(-(1 - q)^(1 / beta)) / lambda`，
/// 端点取到 `+inf` / `0`。
pub fn generalized_exponential_isf(
  q : Double,
  beta : Double,
  lambda : Double,
) -> Double raise {
  _gexp_check(beta, lambda, "generalized_exponential_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "generalized_exponential_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return 0.0
  }
  -@maths.log1p(-@maths.pow(1.0 - q, 1.0 / beta)) / lambda
}
