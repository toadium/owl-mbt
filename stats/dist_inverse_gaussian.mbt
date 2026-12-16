///|
/// 逆高斯（Wald）分布 IG(mu, lambda) 的密度与分布函数。移植自 owl 的 ox_gaussian 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `gaussian_rvs` 一族的逆高斯变换。
///
/// 精度口径：
/// - 均值 `mu > 0`、形状 `lambda > 0`，支撑为 `x > 0`；
/// - `cdf(x) = Phi(u) + exp(2 lambda / mu) Phi(-v)`，其中 `u = sqrt(lambda / x) (x/mu - 1)`、
///   `v = sqrt(lambda / x) (x/mu + 1)`；第二项在左尾与第一项同阶，因此**不能**省略，
///   也不做 `1 - cdf`；
/// - `logcdf` 用 `logaddexp` 把两项放进对数域，左尾不丢有效位；
///   `logsf` 是两项之差，远右尾（`sf` 已远小于 1）受相减限制，测试覆盖到 `sf ~ 1e-3`；
/// - `ppf` / `isf` 没有闭式，用「倍增找上界 + 定长二分」求根，与 0.5.7 起离散族的分位做法一致。

///|
/// 参数校验：`mu > 0` 且 `lambda > 0`。
fn _inverse_gaussian_check(
  mu : Double,
  lambda : Double,
  name : String,
) -> Unit raise {
  if !(mu > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: mu must be positive")
  }
  if !(lambda > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: lambda must be positive")
  }
}

///|
/// `ln(exp(a) + exp(b))`；两项都有限，取较大者做位移，避免 `exp` 上溢。
fn _ig_log_add(a : Double, b : Double) -> Double {
  let m = a.max(b)
  m + @maths.log1p(@math.exp(-(a - b).abs()))
}

///|
/// cdf 的第二项 `exp(2 lambda / mu) * Phi(-v)`，在对数域装配后再取指数：
/// 指数上的量在支撑左端与 `ln Phi(u)` 同阶，常数项单独求幂会直接上溢。
fn _ig_second_term(x : Double, mu : Double, lambda : Double) -> Double raise {
  let v = @maths.sqrt(lambda / x) * (x / mu + 1.0)
  @math.exp(2.0 * lambda / mu + gaussian_logcdf(-v, 0.0, 1.0))
}

///|
/// 逆高斯分布 IG(mu, lambda) 的密度函数；`x <= 0` 时为 0。
pub fn inverse_gaussian_pdf(
  x : Double,
  mu : Double,
  lambda : Double,
) -> Double raise {
  _inverse_gaussian_check(mu, lambda, "inverse_gaussian_pdf")
  if x <= 0.0 {
    return 0.0
  }
  let d = x - mu
  @maths.sqrt(lambda / (2.0 * @core.pi * x * x * x)) *
  @math.exp(-lambda * d * d / (2.0 * mu * mu * x))
}

///|
/// 逆高斯分布 IG(mu, lambda) 的对数密度函数；`x <= 0` 时为 `-inf`。
pub fn inverse_gaussian_logpdf(
  x : Double,
  mu : Double,
  lambda : Double,
) -> Double raise {
  _inverse_gaussian_check(mu, lambda, "inverse_gaussian_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let d = x - mu
  0.5 * (@math.ln(lambda) - @math.ln(2.0 * @core.pi) - 3.0 * @math.ln(x)) -
  lambda * d * d / (2.0 * mu * mu * x)
}

///|
/// 逆高斯分布 IG(mu, lambda) 的分布函数。
pub fn inverse_gaussian_cdf(
  x : Double,
  mu : Double,
  lambda : Double,
) -> Double raise {
  _inverse_gaussian_check(mu, lambda, "inverse_gaussian_cdf")
  if x <= 0.0 {
    return 0.0
  }
  let u = @maths.sqrt(lambda / x) * (x / mu - 1.0)
  gaussian_cdf(u, 0.0, 1.0) + _ig_second_term(x, mu, lambda)
}

///|
/// 逆高斯分布 IG(mu, lambda) 的对数分布函数；`x <= 0` 时为 `-inf`。
pub fn inverse_gaussian_logcdf(
  x : Double,
  mu : Double,
  lambda : Double,
) -> Double raise {
  _inverse_gaussian_check(mu, lambda, "inverse_gaussian_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let u = @maths.sqrt(lambda / x) * (x / mu - 1.0)
  let v = @maths.sqrt(lambda / x) * (x / mu + 1.0)
  _ig_log_add(
    gaussian_logcdf(u, 0.0, 1.0),
    2.0 * lambda / mu + gaussian_logcdf(-v, 0.0, 1.0),
  )
}

///|
/// 逆高斯分布 IG(mu, lambda) 的上尾概率 `1 - cdf`；按同一个两项差直接计算。
pub fn inverse_gaussian_sf(
  x : Double,
  mu : Double,
  lambda : Double,
) -> Double raise {
  _inverse_gaussian_check(mu, lambda, "inverse_gaussian_sf")
  if x <= 0.0 {
    return 1.0
  }
  let u = @maths.sqrt(lambda / x) * (x / mu - 1.0)
  gaussian_sf(u, 0.0, 1.0) - _ig_second_term(x, mu, lambda)
}

///|
/// 逆高斯分布 IG(mu, lambda) 的对数上尾概率；`x` 远大于均值时受相减限制。
pub fn inverse_gaussian_logsf(
  x : Double,
  mu : Double,
  lambda : Double,
) -> Double raise {
  _inverse_gaussian_check(mu, lambda, "inverse_gaussian_logsf")
  if x <= 0.0 {
    return 0.0
  }
  @math.ln(inverse_gaussian_sf(x, mu, lambda))
}

///|
/// 逆高斯分布 IG(mu, lambda) 的分位数函数：先倍增找上界，再定长二分。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn inverse_gaussian_ppf(
  p : Double,
  mu : Double,
  lambda : Double,
) -> Double raise {
  _inverse_gaussian_check(mu, lambda, "inverse_gaussian_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "inverse_gaussian_ppf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 0.0
  }
  if p >= 1.0 {
    return 1.0 / 0.0
  }
  let mut hi = mu
  let mut k = 0
  while k < 64 && inverse_gaussian_cdf(hi, mu, lambda) < p {
    hi = 2.0 * hi
    k = k + 1
  }
  let mut lo = 0.0
  let mut j = 0
  while j < 100 {
    let mid = 0.5 * (lo + hi)
    if inverse_gaussian_cdf(mid, mu, lambda) < p {
      lo = mid
    } else {
      hi = mid
    }
    j = j + 1
  }
  0.5 * (lo + hi)
}

///|
/// 逆高斯分布的生存函数反函数 `isf(p) = ppf(1 - p)`：在 `sf` 上二分，
/// 不经过 `1 - p` 的二次代入。`p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn inverse_gaussian_isf(
  p : Double,
  mu : Double,
  lambda : Double,
) -> Double raise {
  _inverse_gaussian_check(mu, lambda, "inverse_gaussian_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "inverse_gaussian_isf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 1.0 / 0.0
  }
  if p >= 1.0 {
    return 0.0
  }
  let mut hi = mu
  let mut k = 0
  while k < 64 && inverse_gaussian_sf(hi, mu, lambda) > p {
    hi = 2.0 * hi
    k = k + 1
  }
  let mut lo = 0.0
  let mut j = 0
  while j < 100 {
    let mid = 0.5 * (lo + hi)
    if inverse_gaussian_sf(mid, mu, lambda) > p {
      lo = mid
    } else {
      hi = mid
    }
    j = j + 1
  }
  0.5 * (lo + hi)
}
