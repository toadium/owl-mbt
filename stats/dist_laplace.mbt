///|
/// 拉普拉斯分布 Laplace(mu, b) 的密度与分布函数。移植自 owl 的 ox_laplace 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `laplace_rvs`。
///
/// 精度口径：
/// - 尺度 `b > 0`，位置 `mu` 无约束；密度关于 `mu` 对称；
/// - `cdf` 的左半支用 `0.5 * exp(u)`、右半支用 `1 - 0.5 * exp(-u)`，两半都不做减法抵消；
/// - `logcdf` / `logsf` 的"接近 1 的一侧"用 `log1p` 表达，避免 `ln(1 - tiny)` 丢有效位；
/// - `ppf(p)` 与 `isf(p)` 是 `ln` 的显式反解，`p = 0` / `p = 1` 分别取到 `-inf` / `+inf`。

///|
/// 参数校验：`b > 0`。
fn _laplace_check(b : Double, name : String) -> Unit raise {
  if !(b > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: b must be positive")
  }
}

///|
/// 拉普拉斯分布 Laplace(mu, b) 的密度函数。
pub fn laplace_pdf(x : Double, mu : Double, b : Double) -> Double raise {
  _laplace_check(b, "laplace_pdf")
  @math.exp(-(x - mu).abs() / b) / (2.0 * b)
}

///|
/// 拉普拉斯分布 Laplace(mu, b) 的对数密度函数；不经过 `ln(pdf)` 的重算。
pub fn laplace_logpdf(x : Double, mu : Double, b : Double) -> Double raise {
  _laplace_check(b, "laplace_logpdf")
  -(x - mu).abs() / b - @math.ln(2.0 * b)
}

///|
/// 拉普拉斯分布 Laplace(mu, b) 的分布函数。
pub fn laplace_cdf(x : Double, mu : Double, b : Double) -> Double raise {
  _laplace_check(b, "laplace_cdf")
  let u = (x - mu) / b
  if u < 0.0 {
    0.5 * @math.exp(u)
  } else {
    1.0 - 0.5 * @math.exp(-u)
  }
}

///|
/// 拉普拉斯分布 Laplace(mu, b) 的对数分布函数；`x = -inf` 时返回 `-inf`。
pub fn laplace_logcdf(x : Double, mu : Double, b : Double) -> Double raise {
  _laplace_check(b, "laplace_logcdf")
  let u = (x - mu) / b
  if u < 0.0 {
    -@math.ln(2.0) + u
  } else {
    @maths.log1p(-0.5 * @math.exp(-u))
  }
}

///|
/// 拉普拉斯分布 Laplace(mu, b) 的上尾概率 `1 - cdf`；按右半支直接计算，不与 `cdf` 相减。
pub fn laplace_sf(x : Double, mu : Double, b : Double) -> Double raise {
  _laplace_check(b, "laplace_sf")
  let u = (x - mu) / b
  if u < 0.0 {
    1.0 - 0.5 * @math.exp(u)
  } else {
    0.5 * @math.exp(-u)
  }
}

///|
/// 拉普拉斯分布 Laplace(mu, b) 的对数上尾概率；`x = +inf` 时返回 `-inf`。
pub fn laplace_logsf(x : Double, mu : Double, b : Double) -> Double raise {
  _laplace_check(b, "laplace_logsf")
  let u = (x - mu) / b
  if u < 0.0 {
    @maths.log1p(-0.5 * @math.exp(u))
  } else {
    -@math.ln(2.0) - u
  }
}

///|
/// 拉普拉斯分布 Laplace(mu, b) 的分位数函数：`u = ln(2p)` 于左半、`u = -ln(2(1-p))` 于右半。
/// `p` 必须落在 `[0, 1]`，端点分别精确取到 `-inf` / `+inf`。
pub fn laplace_ppf(p : Double, mu : Double, b : Double) -> Double raise {
  _laplace_check(b, "laplace_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "laplace_ppf: p must be inside [0, 1]",
    )
  }
  if p <= 0.5 {
    mu + b * @math.ln(2.0 * p)
  } else {
    mu - b * @math.ln(2.0 * (1.0 - p))
  }
}

///|
/// 拉普拉斯分布的生存函数反函数 `isf(p) = ppf(1 - p)`，按两侧显式反解，不做 `1 - p` 的二次代入。
/// `p` 必须落在 `[0, 1]`，端点分别精确取到 `+inf` / `-inf`。
pub fn laplace_isf(p : Double, mu : Double, b : Double) -> Double raise {
  _laplace_check(b, "laplace_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "laplace_isf: p must be inside [0, 1]",
    )
  }
  if p >= 0.5 {
    mu + b * @math.ln(2.0 * (1.0 - p))
  } else {
    mu - b * @math.ln(2.0 * p)
  }
}
