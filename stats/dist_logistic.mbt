///|
/// 逻辑分布 Logistic(mu, s) 的密度与分布函数。移植自 owl 的 ox_logistic 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `logistic_rvs`。
///
/// 精度口径：
/// - 位置 `mu` 无约束、尺度 `s > 0`；密度关于 `mu` 对称，`pdf` 用 `z = |x - mu| / s` 的对称形式；
/// - `cdf = 1 / (1 + exp(-z))` 按 `z` 的符号分两支，两支都只做一次 `exp`，不做 `1 - sf`；
/// - `logcdf` / `logsf` 用 `log1p(exp(-|z|))`，两侧对称；
/// - `ppf(p) = mu + s ln(p / (1 - p))`，`isf(p) = mu - s ln(p / (1 - p))`，端点取到 `∓inf`。

///|
/// 参数校验：`s > 0`。
fn _logistic_check(s : Double, name : String) -> Unit raise {
  if !(s > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: s must be positive")
  }
}

///|
/// 逻辑分布 Logistic(mu, s) 的密度函数。
pub fn logistic_pdf(x : Double, mu : Double, s : Double) -> Double raise {
  _logistic_check(s, "logistic_pdf")
  let z = (x - mu).abs() / s
  let e = @math.exp(-z)
  e / (s * (1.0 + e) * (1.0 + e))
}

///|
/// 逻辑分布 Logistic(mu, s) 的对数密度函数；对称形式，不经过 `ln(pdf)` 的重算。
pub fn logistic_logpdf(x : Double, mu : Double, s : Double) -> Double raise {
  _logistic_check(s, "logistic_logpdf")
  let z = (x - mu).abs() / s
  -z - @math.ln(s) - 2.0 * @maths.log1p(@math.exp(-z))
}

///|
/// 逻辑分布 Logistic(mu, s) 的分布函数。
pub fn logistic_cdf(x : Double, mu : Double, s : Double) -> Double raise {
  _logistic_check(s, "logistic_cdf")
  let z = (x - mu) / s
  if z < 0.0 {
    let e = @math.exp(z)
    e / (1.0 + e)
  } else {
    1.0 / (1.0 + @math.exp(-z))
  }
}

///|
/// 逻辑分布 Logistic(mu, s) 的对数分布函数；左尾用 `z - log1p(exp(z))`，不丢有效位。
pub fn logistic_logcdf(x : Double, mu : Double, s : Double) -> Double raise {
  _logistic_check(s, "logistic_logcdf")
  let z = (x - mu) / s
  if z < 0.0 {
    z - @maths.log1p(@math.exp(z))
  } else {
    -@maths.log1p(@math.exp(-z))
  }
}

///|
/// 逻辑分布 Logistic(mu, s) 的上尾概率 `1 - cdf`；与 `cdf` 同一组分支的镜像，不做相减。
pub fn logistic_sf(x : Double, mu : Double, s : Double) -> Double raise {
  _logistic_check(s, "logistic_sf")
  let z = (x - mu) / s
  if z < 0.0 {
    1.0 / (1.0 + @math.exp(z))
  } else {
    let e = @math.exp(-z)
    e / (1.0 + e)
  }
}

///|
/// 逻辑分布 Logistic(mu, s) 的对数上尾概率；右尾用 `-z - log1p(exp(-z))`。
pub fn logistic_logsf(x : Double, mu : Double, s : Double) -> Double raise {
  _logistic_check(s, "logistic_logsf")
  let z = (x - mu) / s
  if z < 0.0 {
    -@maths.log1p(@math.exp(z))
  } else {
    -z - @maths.log1p(@math.exp(-z))
  }
}

///|
/// 逻辑分布 Logistic(mu, s) 的分位数函数：`mu + s ln(p / (1 - p))`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `-inf` 与 `+inf`。
pub fn logistic_ppf(p : Double, mu : Double, s : Double) -> Double raise {
  _logistic_check(s, "logistic_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "logistic_ppf: p must be inside [0, 1]",
    )
  }
  mu + s * (@math.ln(p) - @maths.log1p(-p))
}

///|
/// 逻辑分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`mu - s ln(p / (1 - p))`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `-inf`。
pub fn logistic_isf(p : Double, mu : Double, s : Double) -> Double raise {
  _logistic_check(s, "logistic_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "logistic_isf: p must be inside [0, 1]",
    )
  }
  mu - s * (@math.ln(p) - @maths.log1p(-p))
}
