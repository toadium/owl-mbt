///|
/// 折合正态分布 FoldedNormal(mu, sigma) 的密度与分布函数：`|Y|`、`Y ~ N(mu, sigma^2)`。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - 尺度 `sigma > 0`，均值 `mu` 可取任意实数（`mu` 与 `-mu` 给出同一分布）；
/// - 支撑 `x >= 0`，`x < 0` 由 `_folded_normal_clamp` 夹到 0，取该点右极限；
/// - `pdf = (phi((x - mu) / sigma) + phi((x + mu) / sigma)) / sigma`，两项都是同一
///   标准正态密度，直接委托 `gaussian_pdf`（第二项即 `gaussian_pdf(-x, mu, sigma)`）；
/// - `logpdf` 用对数域加法把两项并起来，大 `|mu|` 时不下溢；
/// - `cdf = Phi((x - mu) / sigma) - Phi((-x - mu) / sigma)`（即落在 `[-x, x]` 内的概率），
///   `sf = Phi((mu - x) / sigma 一侧的上尾) + Phi((-x - mu) / sigma)`：两尾各自取一次
///   正态尾，**不写** `1 - cdf`；`x = 0` 处 `cdf` 恰为 `0`；
/// - `logsf` 在对数域合并两项；`logcdf` 取 `ln(cdf)`，量级小于 1e-16 时受相减限制；
/// - `ppf` / `isf` 没有闭式，用「倍增找上界 + 定长二分」求根，与逆高斯同法。
///
/// `mu = 0` 时退化为半正态，测试里与 `half_normal_*` 逐点比对。

///|
/// `ln(exp(a) + exp(b))`；取较大者做位移，避免 `exp` 上溢。
fn _folded_normal_log_add(a : Double, b : Double) -> Double {
  let m = a.max(b)
  m + @maths.log1p(@math.exp(-(a - b).abs()))
}

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的右极限。
fn _folded_normal_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`sigma > 0`。
fn _folded_normal_check(sigma : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
}

///|
/// 折合正态分布 FoldedNormal(mu, sigma) 的密度函数。
pub fn folded_normal_pdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _folded_normal_check(sigma, "folded_normal_pdf")
  let u = _folded_normal_clamp(x)
  gaussian_pdf(u, mu, sigma) + gaussian_pdf(-u, mu, sigma)
}

///|
/// 折合正态分布的对数密度函数：两项在对数域合并。
pub fn folded_normal_logpdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _folded_normal_check(sigma, "folded_normal_logpdf")
  let u = _folded_normal_clamp(x)
  _folded_normal_log_add(
    gaussian_logpdf(u, mu, sigma),
    gaussian_logpdf(-u, mu, sigma),
  )
}

///|
/// 折合正态分布的分布函数 `Phi((x - mu) / sigma) - Phi((-x - mu) / sigma)`。
pub fn folded_normal_cdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _folded_normal_check(sigma, "folded_normal_cdf")
  let u = _folded_normal_clamp(x)
  gaussian_cdf(u, mu, sigma) - gaussian_cdf(-u, mu, sigma)
}

///|
/// 折合正态分布的对数分布函数；`x = 0` 处返回 `-inf`。
pub fn folded_normal_logcdf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _folded_normal_check(sigma, "folded_normal_logcdf")
  @math.ln(folded_normal_cdf(x, mu, sigma))
}

///|
/// 折合正态分布的上尾概率 `P(|N(mu, sigma^2)| > x)`：两个正态尾相加，不与 `cdf` 相减。
pub fn folded_normal_sf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _folded_normal_check(sigma, "folded_normal_sf")
  let u = _folded_normal_clamp(x)
  gaussian_sf(u, mu, sigma) + gaussian_cdf(-u, mu, sigma)
}

///|
/// 折合正态分布的对数上尾概率：两个正态尾在对数域合并，右尾不丢有效位。
pub fn folded_normal_logsf(
  x : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _folded_normal_check(sigma, "folded_normal_logsf")
  let u = _folded_normal_clamp(x)
  _folded_normal_log_add(
    gaussian_logsf(u, mu, sigma),
    gaussian_logcdf(-u, mu, sigma),
  )
}

///|
/// 折合正态分布的分位数函数：在 `cdf` 上倍增找上界再定长二分。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn folded_normal_ppf(
  p : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _folded_normal_check(sigma, "folded_normal_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "folded_normal_ppf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 0.0
  }
  if p >= 1.0 {
    return 1.0 / 0.0
  }
  let mut hi = (mu.abs() + sigma) * 2.0
  let mut k = 0
  while k < 64 && folded_normal_cdf(hi, mu, sigma) < p {
    hi = 2.0 * hi
    k = k + 1
  }
  let mut lo = 0.0
  let mut j = 0
  while j < 100 {
    let mid = 0.5 * (lo + hi)
    if folded_normal_cdf(mid, mu, sigma) < p {
      lo = mid
    } else {
      hi = mid
    }
    j = j + 1
  }
  0.5 * (lo + hi)
}

///|
/// 折合正态分布的生存函数反函数 `isf(p) = ppf(1 - p)`：在 `sf` 上二分，
/// 不经过 `1 - p` 的二次代入。`p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn folded_normal_isf(
  p : Double,
  mu : Double,
  sigma : Double,
) -> Double raise {
  _folded_normal_check(sigma, "folded_normal_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "folded_normal_isf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 1.0 / 0.0
  }
  if p >= 1.0 {
    return 0.0
  }
  let mut hi = (mu.abs() + sigma) * 2.0
  let mut k = 0
  while k < 64 && folded_normal_sf(hi, mu, sigma) > p {
    hi = 2.0 * hi
    k = k + 1
  }
  let mut lo = 0.0
  let mut j = 0
  while j < 100 {
    let mid = 0.5 * (lo + hi)
    if folded_normal_sf(mid, mu, sigma) > p {
      lo = mid
    } else {
      hi = mid
    }
    j = j + 1
  }
  0.5 * (lo + hi)
}
