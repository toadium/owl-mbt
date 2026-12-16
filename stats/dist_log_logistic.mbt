///|
/// 对数逻辑分布（Fisk / log-logistic）LogLogistic(alpha, beta) 的密度与分布函数。
/// 移植自 owl 的 ox_log_logistic 一节，覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `log_logistic_rvs`。
///
/// 精度口径：
/// - 尺度 `alpha > 0`、形状 `beta > 0`；支撑 `x > 0`，`x <= 0` 由 `_log_logistic_clamp` 夹到 0；
/// - 记 `r = x / alpha`、`z = r^beta`：`cdf = z / (1 + z)` 写成 `-expm1(-log1p z)`，
///   `sf = exp(-log1p z)`，右尾不做相减；
/// - `logcdf = -log1p(1 / z)`、`logsf = -log1p(z)`：前者在 `z` 很大时退化成 `-1/z`、在 `z` 很小时
///   退化成 `ln z`，两端都不出现 `ln(1 - 小数)` 的抵消，因此不需要按 `z` 分两支；
/// - `ppf(p) = alpha (p / (1 - p))^(1/beta)`、`isf(p) = alpha ((1 - p) / p)^(1/beta)`，端点 `0` / `+inf`；
/// - `pdf` 用幂式 `beta / alpha * r^(beta - 1) / (1 + z)^2`，`x = 0` 处按 `beta` 的三种情形自然分派，
///   不写支撑端点的专门判定；`logpdf` 在 `x = 0` 处只剩 `(beta - 1) ln r`，`beta = 1` 的 `0 · (-inf)`
///   不在契约内（`pdf` 侧仍给出 `1 / alpha`）。

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的极限值。
fn _log_logistic_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`alpha > 0`、`beta > 0`。
fn _log_logistic_check(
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
/// 对数逻辑分布 LogLogistic(alpha, beta) 的密度函数：`beta / alpha * r^(beta - 1) / (1 + z)^2`。
pub fn log_logistic_pdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _log_logistic_check(alpha, beta, "log_logistic_pdf")
  let r = _log_logistic_clamp(x) / alpha
  let z = @maths.pow(r, beta)
  beta / alpha * @maths.pow(r, beta - 1.0) / @maths.pow(1.0 + z, 2.0)
}

///|
/// 对数逻辑分布的对数密度函数：`ln(beta / alpha) + (beta - 1) ln r - 2 log1p(z)`。
pub fn log_logistic_logpdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _log_logistic_check(alpha, beta, "log_logistic_logpdf")
  let r = _log_logistic_clamp(x) / alpha
  let z = @maths.pow(r, beta)
  @math.ln(beta / alpha) + (beta - 1.0) * @math.ln(r) - 2.0 * @maths.log1p(z)
}

///|
/// 对数逻辑分布的分布函数：`1 - 1 / (1 + z)`，左端用 `expm1` 保精度。
pub fn log_logistic_cdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _log_logistic_check(alpha, beta, "log_logistic_cdf")
  let r = _log_logistic_clamp(x) / alpha
  -@maths.expm1(-@maths.log1p(@maths.pow(r, beta)))
}

///|
/// 对数逻辑分布的对数分布函数：`-log1p(1 / z)`，两端都不做近 1 的对数。
pub fn log_logistic_logcdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _log_logistic_check(alpha, beta, "log_logistic_logcdf")
  let r = _log_logistic_clamp(x) / alpha
  -@maths.log1p(1.0 / @maths.pow(r, beta))
}

///|
/// 对数逻辑分布的上尾概率 `1 - cdf`：`1 / (1 + z)`，不做相减。
pub fn log_logistic_sf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _log_logistic_check(alpha, beta, "log_logistic_sf")
  let r = _log_logistic_clamp(x) / alpha
  @math.exp(-@maths.log1p(@maths.pow(r, beta)))
}

///|
/// 对数逻辑分布的对数上尾概率：`-log1p(z)`，远右尾不丢有效位。
pub fn log_logistic_logsf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _log_logistic_check(alpha, beta, "log_logistic_logsf")
  let r = _log_logistic_clamp(x) / alpha
  -@maths.log1p(@maths.pow(r, beta))
}

///|
/// 对数逻辑分布的分位数函数：`alpha (p / (1 - p))^(1 / beta)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn log_logistic_ppf(
  p : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _log_logistic_check(alpha, beta, "log_logistic_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "log_logistic_ppf: p must be inside [0, 1]",
    )
  }
  alpha * @maths.pow(p / (1.0 - p), 1.0 / beta)
}

///|
/// 对数逻辑分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`alpha ((1 - p) / p)^(1 / beta)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn log_logistic_isf(
  p : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _log_logistic_check(alpha, beta, "log_logistic_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "log_logistic_isf: p must be inside [0, 1]",
    )
  }
  alpha * @maths.pow((1.0 - p) / p, 1.0 / beta)
}
