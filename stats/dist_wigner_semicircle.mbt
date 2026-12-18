///|
/// Wigner 半圆分布 WignerSemicircle(R) 的密度与分布函数：支撑 `[-R, R]`、
/// 密度正比于 `sqrt(R^2 - x^2)`（随机矩阵理论里的半圆律）。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - 半径 `R > 0`；支撑闭区间 `[-R, R]`；`|x| > R` 时密度为 0、对数密度为 `-inf`；
/// - `pdf = 2 sqrt(R^2 - x^2) / (pi R^2)`、`logpdf = ln(2 / (pi R^2)) + ln(R^2 - x^2) / 2`，
///   两端 `logpdf` 自然取到 `-inf`，不写 `sqrt(0)` 的除法；
/// - `cdf = 1/2 + (x sqrt(R^2 - x^2) + R^2 asin(x / R)) / (pi R^2)`；
/// - `sf` 用 `acos` 的倒数形式 `(R^2 acos(x / R) - x sqrt(R^2 - x^2)) / (pi R^2)`，
///   不写 `1 - cdf`：右尾不再与 `1/2` 相消；
/// - `ppf` / `isf` 没有闭式，在 `[-R, R]` 上定长二分，端点是支撑两端。

///|
/// `ln(2 / pi)`。
let _wigner_ln_2_over_pi : Double = -0.45158270528945488

///|
/// 参数校验：`radius > 0`。
fn _wigner_semicircle_check(radius : Double, name : String) -> Unit raise {
  if !(radius > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: radius must be positive")
  }
}

///|
/// Wigner 半圆分布的对数密度函数；支撑外为 `-inf`。
pub fn wigner_semicircle_logpdf(x : Double, radius : Double) -> Double raise {
  _wigner_semicircle_check(radius, "wigner_semicircle_logpdf")
  let gap = radius * radius - x * x
  if gap <= 0.0 {
    return -1.0 / 0.0
  }
  _wigner_ln_2_over_pi - 2.0 * @math.ln(radius) + 0.5 * @math.ln(gap)
}

///|
/// Wigner 半圆分布的密度函数，由对数密度取一次 `exp`。
pub fn wigner_semicircle_pdf(x : Double, radius : Double) -> Double raise {
  _wigner_semicircle_check(radius, "wigner_semicircle_pdf")
  @math.exp(wigner_semicircle_logpdf(x, radius))
}

///|
/// Wigner 半圆分布的分布函数。
pub fn wigner_semicircle_cdf(x : Double, radius : Double) -> Double raise {
  _wigner_semicircle_check(radius, "wigner_semicircle_cdf")
  if x <= -radius {
    return 0.0
  }
  if x >= radius {
    return 1.0
  }
  let r2 = radius * radius
  let norm = @core.pi * r2
  0.5 + (x * @maths.sqrt(r2 - x * x) + r2 * @math.asin(x / radius)) / norm
}

///|
/// Wigner 半圆分布的对数分布函数；`x <= -radius` 时为 `-inf`。
pub fn wigner_semicircle_logcdf(x : Double, radius : Double) -> Double raise {
  _wigner_semicircle_check(radius, "wigner_semicircle_logcdf")
  if x <= -radius {
    return -1.0 / 0.0
  }
  if x >= radius {
    return 0.0
  }
  let r2 = radius * radius
  let norm = @core.pi * r2
  @math.ln(
    0.5 + (x * @maths.sqrt(r2 - x * x) + r2 * @math.asin(x / radius)) / norm,
  )
}

///|
/// Wigner 半圆分布的上尾概率 `(R^2 acos(x / R) - x sqrt(R^2 - x^2)) / (pi R^2)`。
pub fn wigner_semicircle_sf(x : Double, radius : Double) -> Double raise {
  _wigner_semicircle_check(radius, "wigner_semicircle_sf")
  if x <= -radius {
    return 1.0
  }
  if x >= radius {
    return 0.0
  }
  let r2 = radius * radius
  let norm = @core.pi * r2
  (r2 * @math.acos(x / radius) - x * @maths.sqrt(r2 - x * x)) / norm
}

///|
/// Wigner 半圆分布的对数上尾概率；`x >= radius` 时为 `-inf`。
pub fn wigner_semicircle_logsf(x : Double, radius : Double) -> Double raise {
  _wigner_semicircle_check(radius, "wigner_semicircle_logsf")
  if x <= -radius {
    return 0.0
  }
  if x >= radius {
    return -1.0 / 0.0
  }
  let r2 = radius * radius
  let norm = @core.pi * r2
  @math.ln((r2 * @math.acos(x / radius) - x * @maths.sqrt(r2 - x * x)) / norm)
}

///|
/// Wigner 半圆分布的分位数函数：在 `cdf` 上定长二分。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `-radius` 与 `radius`。
pub fn wigner_semicircle_ppf(p : Double, radius : Double) -> Double raise {
  _wigner_semicircle_check(radius, "wigner_semicircle_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "wigner_semicircle_ppf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return -radius
  }
  if p >= 1.0 {
    return radius
  }
  let mut lo = -radius
  let mut hi = radius
  let mut j = 0
  while j < 100 {
    let mid = 0.5 * (lo + hi)
    if wigner_semicircle_cdf(mid, radius) < p {
      lo = mid
    } else {
      hi = mid
    }
    j = j + 1
  }
  0.5 * (lo + hi)
}

///|
/// Wigner 半圆分布的生存函数反函数：在 `sf` 上二分。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `radius` 与 `-radius`。
pub fn wigner_semicircle_isf(p : Double, radius : Double) -> Double raise {
  _wigner_semicircle_check(radius, "wigner_semicircle_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "wigner_semicircle_isf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return radius
  }
  if p >= 1.0 {
    return -radius
  }
  let mut lo = -radius
  let mut hi = radius
  let mut j = 0
  while j < 100 {
    let mid = 0.5 * (lo + hi)
    if wigner_semicircle_sf(mid, radius) > p {
      lo = mid
    } else {
      hi = mid
    }
    j = j + 1
  }
  0.5 * (lo + hi)
}
