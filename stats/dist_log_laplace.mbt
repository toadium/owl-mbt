///|
/// 对数拉普拉斯分布 LogLaplace(mu, b)：`X = exp(Y)`，其中 `Y ~ Laplace(mu, b)`。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口，
/// 支撑为 `(0, +inf)`。`b = 1 / c`、`mu = 0` 时与常见单参数 Log-Laplace(c) 同族。
///
/// 精度口径：
/// - 参数 `b > 0`，`mu` 为对数位置；
/// - 四个尾量在 `y = ln x` 上直接委托 `laplace_* (y, mu, b)`，不做 `1 - cdf`；
/// - `logpdf = laplace_logpdf(ln x, mu, b) - ln x`，密度在对数域成型，`pdf = exp(logpdf)`；
/// - `ppf = exp(laplace_ppf(q, mu, b))`、`isf = exp(laplace_isf(q, mu, b))`，
///   两侧各只取一次 `exp`，不做 `1 - q` 的代换；
/// - 支撑外 `x <= 0`：`cdf = 0`、`sf = 1`、`logcdf = -inf`、`logsf = 0`、`pdf = 0`、`logpdf = -inf`；
/// - 端点：`ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`。

///|
/// 参数校验：`b > 0`。
fn _log_laplace_check(b : Double, name : String) -> Unit raise {
  if !(b > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: b must be positive")
  }
}

///|
/// 对数拉普拉斯分布的对数密度函数。
pub fn log_laplace_logpdf(x : Double, mu : Double, b : Double) -> Double raise {
  _log_laplace_check(b, "log_laplace_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  laplace_logpdf(@math.ln(x), mu, b) - @math.ln(x)
}

///|
/// 对数拉普拉斯分布的密度函数。
pub fn log_laplace_pdf(x : Double, mu : Double, b : Double) -> Double raise {
  @math.exp(log_laplace_logpdf(x, mu, b))
}

///|
/// 对数拉普拉斯分布的分布函数：`laplace_cdf(ln x, mu, b)`。
pub fn log_laplace_cdf(x : Double, mu : Double, b : Double) -> Double raise {
  _log_laplace_check(b, "log_laplace_cdf")
  if x <= 0.0 {
    return 0.0
  }
  laplace_cdf(@math.ln(x), mu, b)
}

///|
/// 对数拉普拉斯分布的上尾概率：直接委托 `laplace_sf`，不做 `1 - cdf`。
pub fn log_laplace_sf(x : Double, mu : Double, b : Double) -> Double raise {
  _log_laplace_check(b, "log_laplace_sf")
  if x <= 0.0 {
    return 1.0
  }
  laplace_sf(@math.ln(x), mu, b)
}

///|
/// 对数拉普拉斯分布的对数分布函数：直接委托 `laplace_logcdf`。
pub fn log_laplace_logcdf(x : Double, mu : Double, b : Double) -> Double raise {
  _log_laplace_check(b, "log_laplace_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  laplace_logcdf(@math.ln(x), mu, b)
}

///|
/// 对数拉普拉斯分布的对数上尾概率：直接委托 `laplace_logsf`。
pub fn log_laplace_logsf(x : Double, mu : Double, b : Double) -> Double raise {
  _log_laplace_check(b, "log_laplace_logsf")
  if x <= 0.0 {
    return 0.0
  }
  laplace_logsf(@math.ln(x), mu, b)
}

///|
/// 对数拉普拉斯分布的分位数函数。`q` 必须落在 `[0, 1]`，端点取到 `0` / `+inf`。
pub fn log_laplace_ppf(q : Double, mu : Double, b : Double) -> Double raise {
  _log_laplace_check(b, "log_laplace_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "log_laplace_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  @math.exp(laplace_ppf(q, mu, b))
}

///|
/// 对数拉普拉斯分布的生存函数反函数 `isf(q)`：直接委托 `laplace_isf`，
/// 端点取到 `+inf` / `0`。
pub fn log_laplace_isf(q : Double, mu : Double, b : Double) -> Double raise {
  _log_laplace_check(b, "log_laplace_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "log_laplace_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return 0.0
  }
  @math.exp(laplace_isf(q, mu, b))
}
