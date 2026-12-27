///|
/// 对数 Student-t 分布 LogT(df, mu, sigma)：`X = exp(mu + sigma * T)`，
/// 其中 `T ~ StudentT(df)`。覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf
/// 八个入口，支撑为 `(0, +inf)`。
///
/// 精度口径：
/// - 参数 `df > 0`、`sigma > 0`，`mu` 为对数位置；
/// - 四个尾量在 `y = (ln x - mu) / sigma` 上直接委托 `student_* (y, df)`，
///   不是先算密度再积分，也不做 `1 - cdf`；
/// - `logpdf = student_logpdf(y, df) - ln sigma - ln x`，密度在对数域成型；
/// - `ppf = exp(mu + sigma * student_ppf(q, df))`，`isf` 由对称性
///   `isf(q) = exp(mu - sigma * student_ppf(q, df))` 与 `ppf` 互为镜像，
///   两侧都只取一次 `exp`，不做 `1 - q` 的代换；
/// - 支撑外 `x <= 0`：`cdf = 0`、`sf = 1`、`logcdf = -inf`、`logsf = 0`、`pdf = 0`；
/// - 端点：`ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`。
/// `df = 1` 时退化为对数柯西分布。

///|
/// 参数校验：`df > 0` 且 `sigma > 0`。
fn _log_t_check(df : Double, sigma : Double, name : String) -> Unit raise {
  if !(df > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: df must be positive")
  }
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 对数 Student-t 分布的对数密度函数。
pub fn log_t_logpdf(
  x : Double,
  df : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_t_check(df, sigma, "log_t_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let y = (@math.ln(x) - mu) / sigma
  student_logpdf(y, df) - @math.ln(sigma) - @math.ln(x)
}

///|
/// 对数 Student-t 分布的密度函数。
pub fn log_t_pdf(
  x : Double,
  df : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  @math.exp(log_t_logpdf(x, df, mu, sigma))
}

///|
/// 对数 Student-t 分布的分布函数：`student_cdf((ln x - mu) / sigma, df)`。
pub fn log_t_cdf(
  x : Double,
  df : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_t_check(df, sigma, "log_t_cdf")
  if x <= 0.0 {
    return 0.0
  }
  student_cdf((@math.ln(x) - mu) / sigma, df)
}

///|
/// 对数 Student-t 分布的上尾概率：直接委托 `student_sf`，不做 `1 - cdf`。
pub fn log_t_sf(
  x : Double,
  df : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_t_check(df, sigma, "log_t_sf")
  if x <= 0.0 {
    return 1.0
  }
  student_sf((@math.ln(x) - mu) / sigma, df)
}

///|
/// 对数 Student-t 分布的对数分布函数：直接委托 `student_logcdf`。
pub fn log_t_logcdf(
  x : Double,
  df : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_t_check(df, sigma, "log_t_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  student_logcdf((@math.ln(x) - mu) / sigma, df)
}

///|
/// 对数 Student-t 分布的对数上尾概率：直接委托 `student_logsf`。
pub fn log_t_logsf(
  x : Double,
  df : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_t_check(df, sigma, "log_t_logsf")
  if x <= 0.0 {
    return 0.0
  }
  student_logsf((@math.ln(x) - mu) / sigma, df)
}

///|
/// 对数 Student-t 分布的分位数函数。`q` 必须落在 `[0, 1]`，端点取到 `0` / `+inf`。
pub fn log_t_ppf(
  q : Double,
  df : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_t_check(df, sigma, "log_t_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument("log_t_ppf: q must be inside [0, 1]")
  }
  if q <= 0.0 {
    return 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  @math.exp(mu + sigma * student_ppf(q, df))
}

///|
/// 对数 Student-t 分布的生存函数反函数 `isf(q)`：由对称性取 `-student_ppf`，
/// 端点取到 `+inf` / `0`。
pub fn log_t_isf(
  q : Double,
  df : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _log_t_check(df, sigma, "log_t_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument("log_t_isf: q must be inside [0, 1]")
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return 0.0
  }
  @math.exp(mu - sigma * student_ppf(q, df))
}
