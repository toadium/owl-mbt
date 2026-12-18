///|
/// Nakagami-m 分布 Nakagami(m, omega) 的密度与分布函数。覆盖 pdf / logpdf / cdf /
/// logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `m >= 1/2`、`omega > 0`；支撑 `x >= 0`，`x < 0` 由 `_nakagami_clamp` 夹到 0；
/// - 记 `t = m x^2 / omega`：`cdf = P(m, t)`，四个尾量直接委托 `gamma_cdf` /
///   `gamma_logcdf` / `gamma_sf` / `gamma_logsf` 在 `scale = 1` 上的实现，
///   于是 Maxwell(sigma) 恰为 `Nakagami(3/2, 3 sigma^2)`，两条路径逐位同源；
/// - `logpdf = ln 2 + m ln m - ln Gamma(m) - m ln omega + (2m - 1) ln x - m x^2 / omega`，
///   `pdf` 由该式取 `exp`，两者不会各自漂移；
/// - `x = 0` 处：`m = 1/2` 时密度取常数因子（`x^0 = 1`），`m > 1/2` 时为 `0` / `-inf`；
/// - `ppf(p) = sqrt(omega / m * Gamma_ppf(p, m, 1))`、`isf` 同理，端点 `0` / `+inf`。

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的右极限。
fn _nakagami_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`m >= 1/2` 且 `omega > 0`。
fn _nakagami_check(m : Double, omega : Double, name : String) -> Unit raise {
  if !(m >= 0.5) {
    raise @core.OwlError::InvalidArgument("\{name}: m must be at least 1/2")
  }
  if !(omega > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: omega must be positive")
  }
}

///|
/// 与 `x` 无关的对数归一化因子 `ln 2 + m ln m - ln Gamma(m) - m ln omega`。
fn _nakagami_log_norm(m : Double, omega : Double) -> Double {
  @math.ln(2.0) + m * @math.ln(m) - @maths.log_gamma(m) - m * @math.ln(omega)
}

///|
/// Nakagami 分布的对数密度函数。
pub fn nakagami_logpdf(x : Double, m : Double, omega : Double) -> Double raise {
  _nakagami_check(m, omega, "nakagami_logpdf")
  let xs = _nakagami_clamp(x)
  let norm = _nakagami_log_norm(m, omega)
  if xs == 0.0 {
    // 2m - 1 为 0 时 x 的幂次取 1，密度停在归一化常数上。
    if 2.0 * m - 1.0 == 0.0 {
      norm
    } else {
      -1.0 / 0.0
    }
  } else {
    norm + (2.0 * m - 1.0) * @math.ln(xs) - m * xs * xs / omega
  }
}

///|
/// Nakagami 分布的密度函数：由 `nakagami_logpdf` 取指数。
pub fn nakagami_pdf(x : Double, m : Double, omega : Double) -> Double raise {
  @math.exp(nakagami_logpdf(x, m, omega))
}

///|
/// Nakagami 分布的分布函数：`P(m, m x^2 / omega)`，委托给 `Gamma(m, 1)`。
pub fn nakagami_cdf(x : Double, m : Double, omega : Double) -> Double raise {
  _nakagami_check(m, omega, "nakagami_cdf")
  let xs = _nakagami_clamp(x)
  gamma_cdf(m * xs * xs / omega, m, 1.0)
}

///|
/// Nakagami 分布的对数分布函数：委托给 `Gamma(m, 1)`，`x = 0` 处返回 `-inf`。
pub fn nakagami_logcdf(x : Double, m : Double, omega : Double) -> Double raise {
  _nakagami_check(m, omega, "nakagami_logcdf")
  let xs = _nakagami_clamp(x)
  gamma_logcdf(m * xs * xs / omega, m, 1.0)
}

///|
/// Nakagami 分布的上尾概率 `1 - cdf`：委托给 `Gamma(m, 1)` 的上尾，不与 `cdf` 相减。
pub fn nakagami_sf(x : Double, m : Double, omega : Double) -> Double raise {
  _nakagami_check(m, omega, "nakagami_sf")
  let xs = _nakagami_clamp(x)
  gamma_sf(m * xs * xs / omega, m, 1.0)
}

///|
/// Nakagami 分布的对数上尾概率：委托给 `Gamma(m, 1)` 的对数上尾。
pub fn nakagami_logsf(x : Double, m : Double, omega : Double) -> Double raise {
  _nakagami_check(m, omega, "nakagami_logsf")
  let xs = _nakagami_clamp(x)
  gamma_logsf(m * xs * xs / omega, m, 1.0)
}

///|
/// Nakagami 分布的分位数函数：`sqrt(omega / m * Gamma_ppf(p, m, 1))`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn nakagami_ppf(p : Double, m : Double, omega : Double) -> Double raise {
  _nakagami_check(m, omega, "nakagami_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "nakagami_ppf: p must be inside [0, 1]",
    )
  }
  @maths.sqrt(omega / m * gamma_ppf(p, m, 1.0))
}

///|
/// Nakagami 分布的生存函数反函数 `isf(p) = ppf(1 - p)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn nakagami_isf(p : Double, m : Double, omega : Double) -> Double raise {
  _nakagami_check(m, omega, "nakagami_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "nakagami_isf: p must be inside [0, 1]",
    )
  }
  @maths.sqrt(omega / m * gamma_isf(p, m, 1.0))
}
