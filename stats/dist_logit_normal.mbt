///|
/// Logit-normal 分布 LogitNormal(mu, sigma) 的密度与分布函数。覆盖 pdf / logpdf /
/// cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `sigma > 0`；支撑 `0 < x < 1`，两端取端点极限；
/// - 记 `z = ln x - ln(1 - x)`：`cdf = Phi((z - mu) / sigma)`，四个尾量直接委托
///   `gaussian_cdf` / `gaussian_logcdf` / `gaussian_sf` / `gaussian_logsf`，
///   正态那条路径的尾部精度与这里逐位一致；
/// - `log(1 - x)` 一律写成 `log1p(-x)`，`x -> 1` 一侧不丢有效位；
/// - `logpdf = gaussian_logpdf(z, mu, sigma) - ln x - ln(1 - x)`，雅可比项
///   `1 / (x (1 - x))` 进入对数域后是两项相减，不会溢出；
/// - `ppf(p) = 1 / (1 + exp(-gaussian_ppf(p, mu, sigma)))`，`isf` 用
///   `gaussian_isf` 对称取，避免 `1 - p` 相消。

///|
/// 参数校验：`sigma > 0`。
fn _logit_normal_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// `z = ln x - ln(1 - x)`，`ln(1 - x)` 写成 `log1p(-x)`。
fn _logit(x : Double) -> Double {
  @math.ln(x) - @maths.log1p(-x)
}

///|
/// Logit-normal 分布的分布函数。
pub fn logit_normal_cdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _logit_normal_check(sigma, "logit_normal_cdf")
  if x <= 0.0 {
    return 0.0
  }
  if x >= 1.0 {
    return 1.0
  }
  gaussian_cdf(_logit(x), mu, sigma)
}

///|
/// Logit-normal 分布的对数分布函数。
pub fn logit_normal_logcdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _logit_normal_check(sigma, "logit_normal_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  if x >= 1.0 {
    return 0.0
  }
  gaussian_logcdf(_logit(x), mu, sigma)
}

///|
/// Logit-normal 分布的上尾概率。
pub fn logit_normal_sf(x : Double, mu : Double, sigma : Double) -> Double raise {
  _logit_normal_check(sigma, "logit_normal_sf")
  if x <= 0.0 {
    return 1.0
  }
  if x >= 1.0 {
    return 0.0
  }
  gaussian_sf(_logit(x), mu, sigma)
}

///|
/// Logit-normal 分布的对数上尾概率。
pub fn logit_normal_logsf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _logit_normal_check(sigma, "logit_normal_logsf")
  if x <= 0.0 {
    return 0.0
  }
  if x >= 1.0 {
    return -1.0 / 0.0
  }
  gaussian_logsf(_logit(x), mu, sigma)
}

///|
/// Logit-normal 分布的对数密度函数，支撑外取 `-inf`。
pub fn logit_normal_logpdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _logit_normal_check(sigma, "logit_normal_logpdf")
  if x <= 0.0 || x >= 1.0 {
    return -1.0 / 0.0
  }
  gaussian_logpdf(_logit(x), mu, sigma) - @math.ln(x) - @maths.log1p(-x)
}

///|
/// Logit-normal 分布的密度函数：由 `logit_normal_logpdf` 取指数。
pub fn logit_normal_pdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  @math.exp(logit_normal_logpdf(x, mu, sigma))
}

///|
/// Logit-normal 分布的分位数函数：`1 / (1 + exp(-gaussian_ppf(p)))`。
pub fn logit_normal_ppf(
  p : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _logit_normal_check(sigma, "logit_normal_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "logit_normal_ppf: p must be inside [0, 1]",
    )
  }
  1.0 / (1.0 + @math.exp(-gaussian_ppf(p, mu, sigma)))
}

///|
/// Logit-normal 分布的生存函数反函数：由 `gaussian_isf` 对称取得。
pub fn logit_normal_isf(
  p : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _logit_normal_check(sigma, "logit_normal_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "logit_normal_isf: p must be inside [0, 1]",
    )
  }
  1.0 / (1.0 + @math.exp(-gaussian_isf(p, mu, sigma)))
}
