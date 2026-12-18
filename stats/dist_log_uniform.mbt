///|
/// 对数均匀分布 LogUniform(a, b)（`ln X` 在 `[ln a, ln b]` 上均匀）的密度与分布函数。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - 支撑 `0 < a < b < +inf`，取值域为闭区间 `[a, b]`，端点上的密度为 `1 / (b ln(b/a))`；
///   区间外 `pdf = 0`、`logpdf = -inf`，与 `uniform` 的支撑口径一致；
/// - 记 `L = ln(b/a)`：`cdf = log1p((x - a) / a) / L`、`sf = log1p((b - x) / x) / L`，
///   两侧都不写 `1 - cdf`，`x` 贴近某个端点时由 `log1p` 保住有效位；
/// - `logcdf = ln(log1p((x - a) / a)) - ln L`、`logsf = ln(log1p((b - x) / x)) - ln L`；
/// - `ppf(p) = a exp(p L)`、`isf(p) = b exp(-p L)`，端点精确取到 `a` / `b`；
/// - 标准化的 `L` 只算一次，六个入口共用同一口径。

///|
/// 参数校验：`0 < a < b`。
fn _log_uniform_check(a : Double, b : Double, name : String) -> Unit raise {
  if !(a > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: a must be positive")
  }
  if !(b > a) {
    raise @core.OwlError::InvalidArgument("\{name}: b must be greater than a")
  }
}

///|
/// 对数均匀分布 LogUniform(a, b) 的密度函数：`1 / (x ln(b/a))`，区间外为 0。
pub fn log_uniform_pdf(x : Double, a : Double, b : Double) -> Double raise {
  _log_uniform_check(a, b, "log_uniform_pdf")
  if x < a || x > b {
    return 0.0
  }
  1.0 / (x * @math.ln(b / a))
}

///|
/// 对数均匀分布的对数密度函数：`-ln x - ln ln(b/a)`，区间外为 `-inf`。
pub fn log_uniform_logpdf(x : Double, a : Double, b : Double) -> Double raise {
  _log_uniform_check(a, b, "log_uniform_logpdf")
  if x < a || x > b {
    return -1.0 / 0.0
  }
  -@math.ln(x) - @math.ln(@math.ln(b / a))
}

///|
/// 对数均匀分布的分布函数：`ln(x / a) / ln(b / a)`，下端由 `log1p` 保住有效位。
pub fn log_uniform_cdf(x : Double, a : Double, b : Double) -> Double raise {
  _log_uniform_check(a, b, "log_uniform_cdf")
  if x <= a {
    return 0.0
  }
  if x >= b {
    return 1.0
  }
  @maths.log1p((x - a) / a) / @math.ln(b / a)
}

///|
/// 对数均匀分布的对数分布函数：`ln(ln(x / a)) - ln(ln(b / a))`。
pub fn log_uniform_logcdf(x : Double, a : Double, b : Double) -> Double raise {
  _log_uniform_check(a, b, "log_uniform_logcdf")
  if x <= a {
    return -1.0 / 0.0
  }
  if x >= b {
    return 0.0
  }
  @math.ln(@maths.log1p((x - a) / a)) - @math.ln(@math.ln(b / a))
}

///|
/// 对数均匀分布的上尾概率 `1 - cdf`：`ln(b / x) / ln(b / a)`，不做相减。
pub fn log_uniform_sf(x : Double, a : Double, b : Double) -> Double raise {
  _log_uniform_check(a, b, "log_uniform_sf")
  if x <= a {
    return 1.0
  }
  if x >= b {
    return 0.0
  }
  @maths.log1p((b - x) / x) / @math.ln(b / a)
}

///|
/// 对数均匀分布的对数上尾概率：`ln(ln(b / x)) - ln(ln(b / a))`。
pub fn log_uniform_logsf(x : Double, a : Double, b : Double) -> Double raise {
  _log_uniform_check(a, b, "log_uniform_logsf")
  if x <= a {
    return 0.0
  }
  if x >= b {
    return -1.0 / 0.0
  }
  @math.ln(@maths.log1p((b - x) / x)) - @math.ln(@math.ln(b / a))
}

///|
/// 对数均匀分布的分位数函数：`a exp(p ln(b / a))`。
/// `p` 必须落在 `[0, 1]`，端点精确取到 `a` 与 `b`。
pub fn log_uniform_ppf(p : Double, a : Double, b : Double) -> Double raise {
  _log_uniform_check(a, b, "log_uniform_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "log_uniform_ppf: p must be inside [0, 1]",
    )
  }
  a * @math.exp(p * @math.ln(b / a))
}

///|
/// 对数均匀分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`b exp(-p ln(b / a))`。
/// `p` 必须落在 `[0, 1]`，端点精确取到 `b` 与 `a`。
pub fn log_uniform_isf(p : Double, a : Double, b : Double) -> Double raise {
  _log_uniform_check(a, b, "log_uniform_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "log_uniform_isf: p must be inside [0, 1]",
    )
  }
  b * @math.exp(-p * @math.ln(b / a))
}
