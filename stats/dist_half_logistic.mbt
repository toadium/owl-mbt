///|
/// 半逻辑分布 HalfLogistic(sigma)（标准逻辑分布取绝对值）的密度与分布函数。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - 尺度 `sigma > 0`；支撑 `x >= 0`，`x < 0` 由 `_half_logistic_clamp` 夹到 0；
/// - 记 `u = x / sigma`、`e = exp(-u)`：`sf = 2 e / (1 + e)`、`logsf = ln 2 - u - log1p(e)`，
///   右尾不做相减；
/// - `cdf = -expm1(logsf)`、`logcdf = ln(-expm1(logsf))`，与 `logsf` 同源，左端 `u` 很小时
///   `cdf ≈ u / 2` 不丢有效位；
/// - `pdf = 2 e / (sigma (1 + e)^2)`、`logpdf = ln 2 - ln sigma - u - 2 log1p(e)`，
///   `u` 很大时 `e` 下溢到 0，两式都自然退到 0 / `-inf` 而不出现 `0 · inf`；
/// - `ppf(p) = sigma (log1p p - log1p(-p))`、`isf(p) = sigma (ln(2 - p) - ln p)`，
///   端点分别取到 `0` / `+inf`。
///
/// 与逻辑分布的差别只在支撑：逻辑分布对称于 `mu`，半逻辑是它取绝对值后的 `[0, +inf)` 版本，
/// 因此没有位置参数，`cdf` 也不是 `1 / (1 + exp(-z))` 的两支形式。

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的极限值。
fn _half_logistic_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`sigma > 0`。
fn _half_logistic_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 半逻辑分布 HalfLogistic(sigma) 的密度函数：`2 exp(-u) / (sigma (1 + exp(-u))^2)`。
pub fn half_logistic_pdf(x : Double, sigma : Double) -> Double raise {
  _half_logistic_check(sigma, "half_logistic_pdf")
  let u = _half_logistic_clamp(x) / sigma
  let e = @math.exp(-u)
  2.0 * e / (sigma * (1.0 + e) * (1.0 + e))
}

///|
/// 半逻辑分布的对数密度函数：`ln 2 - ln sigma - u - 2 log1p(exp(-u))`。
pub fn half_logistic_logpdf(x : Double, sigma : Double) -> Double raise {
  _half_logistic_check(sigma, "half_logistic_logpdf")
  let u = _half_logistic_clamp(x) / sigma
  @math.ln(2.0) - @math.ln(sigma) - u - 2.0 * @maths.log1p(@math.exp(-u))
}

///|
/// 半逻辑分布的分布函数：`1 - 2 exp(-u) / (1 + exp(-u))`，由 `logsf` 走一次 `expm1`。
pub fn half_logistic_cdf(x : Double, sigma : Double) -> Double raise {
  _half_logistic_check(sigma, "half_logistic_cdf")
  let u = _half_logistic_clamp(x) / sigma
  -@maths.expm1(@math.ln(2.0) - u - @maths.log1p(@math.exp(-u)))
}

///|
/// 半逻辑分布的对数分布函数：`ln(-expm1(logsf))`，左端 `u` 很小时 `cdf ≈ u / 2`。
pub fn half_logistic_logcdf(x : Double, sigma : Double) -> Double raise {
  _half_logistic_check(sigma, "half_logistic_logcdf")
  let u = _half_logistic_clamp(x) / sigma
  @math.ln(-@maths.expm1(@math.ln(2.0) - u - @maths.log1p(@math.exp(-u))))
}

///|
/// 半逻辑分布的上尾概率 `1 - cdf`：`2 exp(-u) / (1 + exp(-u))`，不做相减。
pub fn half_logistic_sf(x : Double, sigma : Double) -> Double raise {
  _half_logistic_check(sigma, "half_logistic_sf")
  let u = _half_logistic_clamp(x) / sigma
  let e = @math.exp(-u)
  2.0 * e / (1.0 + e)
}

///|
/// 半逻辑分布的对数上尾概率：`ln 2 - u - log1p(exp(-u))`，远右尾不下溢成 `-inf`。
pub fn half_logistic_logsf(x : Double, sigma : Double) -> Double raise {
  _half_logistic_check(sigma, "half_logistic_logsf")
  let u = _half_logistic_clamp(x) / sigma
  @math.ln(2.0) - u - @maths.log1p(@math.exp(-u))
}

///|
/// 半逻辑分布的分位数函数：`sigma (log1p p - log1p(-p))`，即 `sigma ln((1 + p) / (1 - p))`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn half_logistic_ppf(p : Double, sigma : Double) -> Double raise {
  _half_logistic_check(sigma, "half_logistic_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "half_logistic_ppf: p must be inside [0, 1]",
    )
  }
  sigma * (@maths.log1p(p) - @maths.log1p(-p))
}

///|
/// 半逻辑分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`sigma (ln(2 - p) - ln p)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn half_logistic_isf(p : Double, sigma : Double) -> Double raise {
  _half_logistic_check(sigma, "half_logistic_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "half_logistic_isf: p must be inside [0, 1]",
    )
  }
  sigma * (@math.ln(2.0 - p) - @math.ln(p))
}
