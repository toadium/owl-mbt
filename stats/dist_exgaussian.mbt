///|
/// 指数修正高斯分布（Exponentially Modified Gaussian）的密度与分布函数：
/// `X = Z + Y`，`Z ~ N(mu, sigma^2)`、`Y ~ Exp(lambda)` 相互独立。
/// 位置 `mu` 取任意实数，`sigma > 0`、`lambda > 0`，支撑为整条实轴。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 结构：记 `z = (x - mu) / sigma`、`k = lambda * sigma`、
/// `logA = k^2 / 2 - k z`：
/// - `pdf(x) = lambda * exp(logA) * Phi(z - k)`，`logpdf = ln(lambda) + logA + ln Phi(z - k)`，
///   `pdf = exp(logpdf)`；`ln Phi` 在远左尾走渐近展开以免 `erfc` 下溢；
/// - `cdf = Phi(z) - exp(logA) Phi(z - k)` 在对数域写成
///   `exp(ln Phi(z) + log1mexp(d))`，`d = logA + ln Phi(z - k) - ln Phi(z) < 0`，
///   左尾不做两个相近概率的相减；
/// - `sf = Phi(-z) + exp(logA) Phi(z - k)` 两项都是正数，在对数域用 log-add 合并，
///   上尾不经过 `1 - cdf`；
/// - `ppf` / `isf` 没有闭式，在 `cdf` / `sf` 上「倍增找上界 + 定长二分」求根；
/// - 端点：`ppf(0) = isf(1) = -inf`、`ppf(1) = isf(0) = +inf`。

///|
/// `ln(exp(a) + exp(b))`；取较大者做位移，避免 `exp` 上溢。
fn _exgaussian_log_add(a : Double, b : Double) -> Double {
  let m = a.max(b)
  m + @maths.log1p(@math.exp(-(a - b).abs()))
}

///|
/// `ln Phi(z)`：`z < -25` 时走 Mills 比值的渐近展开（奇项 1 - 1/z² + 3/z⁴ - ... 到 z⁻¹⁰），
/// 避免 `erfc` 在远左尾下溢后取对数得到 `-inf`。
fn _exgaussian_log_phi(z : Double) -> Double raise {
  if z < -25.0 {
    let w = 1.0 / (z * z)
    let series = 1.0 -
      w * (1.0 - w * (3.0 - w * (15.0 - w * (105.0 - w * 945.0))))
    -0.5 * z * z - @math.ln(-z) - 0.9189385332046727 + @math.ln(series)
  } else {
    gaussian_logcdf(z, 0.0, 1.0)
  }
}

///|
/// 参数校验：`sigma > 0`、`lambda > 0`。
fn _exgaussian_check(
  sigma : Double,
  lambda : Double,
  name : String,
) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
  if !(lambda > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: lambda must be positive")
  }
}

///|
/// 指数修正高斯分布的对数密度函数：
/// `ln(lambda) + k^2 / 2 - k z + ln Phi(z - k)`。
pub fn exgaussian_logpdf(
  x : Double,
  mu : Double,
  sigma : Double,
  lambda : Double,
) -> Double raise {
  _exgaussian_check(sigma, lambda, "exgaussian_logpdf")
  let z = (x - mu) / sigma
  let k = lambda * sigma
  let loga = 0.5 * k * k - k * z
  @math.ln(lambda) + loga + _exgaussian_log_phi(z - k)
}

///|
/// 指数修正高斯分布的密度函数。
pub fn exgaussian_pdf(
  x : Double,
  mu : Double,
  sigma : Double,
  lambda : Double,
) -> Double raise {
  _exgaussian_check(sigma, lambda, "exgaussian_pdf")
  @math.exp(exgaussian_logpdf(x, mu, sigma, lambda))
}

///|
/// 指数修正高斯分布的分布函数：`Phi(z) - exp(logA) Phi(z - k)`，对数域稳定计算。
pub fn exgaussian_cdf(
  x : Double,
  mu : Double,
  sigma : Double,
  lambda : Double,
) -> Double raise {
  _exgaussian_check(sigma, lambda, "exgaussian_cdf")
  let z = (x - mu) / sigma
  let k = lambda * sigma
  let loga = 0.5 * k * k - k * z
  let lcdf = _exgaussian_log_phi(z)
  let d = loga + _exgaussian_log_phi(z - k) - lcdf
  @math.exp(lcdf + @maths.log1mexp(d))
}

///|
/// 指数修正高斯分布的对数分布函数：
/// `ln Phi(z) + ln(1 - exp(d))`，`d < 0`。
pub fn exgaussian_logcdf(
  x : Double,
  mu : Double,
  sigma : Double,
  lambda : Double,
) -> Double raise {
  _exgaussian_check(sigma, lambda, "exgaussian_logcdf")
  let z = (x - mu) / sigma
  let k = lambda * sigma
  let loga = 0.5 * k * k - k * z
  let lcdf = _exgaussian_log_phi(z)
  let d = loga + _exgaussian_log_phi(z - k) - lcdf
  lcdf + @maths.log1mexp(d)
}

///|
/// 指数修正高斯分布的上尾概率 `Phi(-z) + exp(logA) Phi(z - k)`。
pub fn exgaussian_sf(
  x : Double,
  mu : Double,
  sigma : Double,
  lambda : Double,
) -> Double raise {
  _exgaussian_check(sigma, lambda, "exgaussian_sf")
  @math.exp(exgaussian_logsf(x, mu, sigma, lambda))
}

///|
/// 指数修正高斯分布的对数上尾概率：两项正数在对数域合并。
pub fn exgaussian_logsf(
  x : Double,
  mu : Double,
  sigma : Double,
  lambda : Double,
) -> Double raise {
  _exgaussian_check(sigma, lambda, "exgaussian_logsf")
  let z = (x - mu) / sigma
  let k = lambda * sigma
  let loga = 0.5 * k * k - k * z
  _exgaussian_log_add(
    gaussian_logsf(z, 0.0, 1.0),
    loga + _exgaussian_log_phi(z - k),
  )
}

///|
/// 指数修正高斯分布的分位数函数：在 `cdf` 上倍增找区间再定长二分。
/// `q` 必须落在 `[0, 1]`，端点取到 `-inf` 与 `+inf`。
pub fn exgaussian_ppf(
  q : Double,
  mu : Double,
  sigma : Double,
  lambda : Double,
) -> Double raise {
  _exgaussian_check(sigma, lambda, "exgaussian_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "exgaussian_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return -1.0 / 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  let mut lo = mu - sigma
  let mut i = 0
  while i < 200 && exgaussian_cdf(lo, mu, sigma, lambda) > q {
    lo = mu + 2.0 * (lo - mu)
    i = i + 1
  }
  let mut hi = mu + sigma + 1.0 / lambda
  let mut j = 0
  while j < 200 && exgaussian_cdf(hi, mu, sigma, lambda) < q {
    hi = mu + 2.0 * (hi - mu)
    j = j + 1
  }
  let mut n = 0
  while n < 100 {
    let mid = 0.5 * (lo + hi)
    if exgaussian_cdf(mid, mu, sigma, lambda) < q {
      lo = mid
    } else {
      hi = mid
    }
    n = n + 1
  }
  0.5 * (lo + hi)
}

///|
/// 指数修正高斯分布的生存函数反函数：在 `sf` 上倍增找区间再定长二分。
/// `q` 必须落在 `[0, 1]`，端点取到 `+inf` 与 `-inf`。
pub fn exgaussian_isf(
  q : Double,
  mu : Double,
  sigma : Double,
  lambda : Double,
) -> Double raise {
  _exgaussian_check(sigma, lambda, "exgaussian_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "exgaussian_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return -1.0 / 0.0
  }
  let mut lo = mu - sigma
  let mut i = 0
  while i < 200 && exgaussian_sf(lo, mu, sigma, lambda) < q {
    lo = mu + 2.0 * (lo - mu)
    i = i + 1
  }
  let mut hi = mu + sigma + 1.0 / lambda
  let mut j = 0
  while j < 200 && exgaussian_sf(hi, mu, sigma, lambda) > q {
    hi = mu + 2.0 * (hi - mu)
    j = j + 1
  }
  let mut n = 0
  while n < 100 {
    let mid = 0.5 * (lo + hi)
    if exgaussian_sf(mid, mu, sigma, lambda) > q {
      lo = mid
    } else {
      hi = mid
    }
    n = n + 1
  }
  0.5 * (lo + hi)
}
