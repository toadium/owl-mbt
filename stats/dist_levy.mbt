///|
/// Lévy 分布 Levy(mu, c) 的密度与分布函数，支撑 `x > mu`。覆盖 pdf / logpdf / cdf /
/// logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `c > 0`；支撑 `x > mu`，`x <= mu` 处四个尾量取 `0` / `1` 的端点值；
/// - 记 `z = sqrt(c / (2 (x - mu)))`：`cdf = erfc(z)`、`sf = erf(z)`——上尾直接取 `erf`，
///   不写 `1 - cdf`；`logcdf` / `logsf` 只对数一次；
/// - `logpdf = ln(c / (2 pi)) / 2 - c / (2 (x - mu)) - 1.5 ln(x - mu)`；
/// - `ppf(p) = mu + c / Phi^-1(p / 2)^2`、`isf(p) = mu + c / Phi^-1((1 + p) / 2)^2`：
///   上侧用 `(1 + p)` 而不是 `1 - p`，`p -> 0` 时无相消；两端显式返回 `mu` 与 `+inf`。

///|
/// 参数校验：`c > 0`。
fn _levy_check(c : Double, name : String) -> Unit raise {
  if !(c > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: c must be positive")
  }
}

///|
/// `z = sqrt(c / (2 (x - mu)))`，只对支撑内的 `x` 调用。
fn _levy_z(x : Double, mu : Double, c : Double) -> Double {
  @maths.sqrt(c / (2.0 * (x - mu)))
}

///|
/// Lévy 分布的密度函数。
pub fn levy_pdf(x : Double, mu : Double, c : Double) -> Double raise {
  _levy_check(c, "levy_pdf")
  if x <= mu {
    return 0.0
  }
  let d = x - mu
  @maths.sqrt(c / (2.0 * 3.141592653589793)) *
  @math.exp(-c / (2.0 * d)) /
  @maths.pow(d, 1.5)
}

///|
/// Lévy 分布的对数密度函数，支撑外取 `-inf`。
pub fn levy_logpdf(x : Double, mu : Double, c : Double) -> Double raise {
  _levy_check(c, "levy_logpdf")
  if x <= mu {
    return -1.0 / 0.0
  }
  let d = x - mu
  0.5 * @math.ln(c / (2.0 * 3.141592653589793)) -
  c / (2.0 * d) -
  1.5 * @math.ln(d)
}

///|
/// Lévy 分布的分布函数 `erfc(sqrt(c / (2 (x - mu))))`。
pub fn levy_cdf(x : Double, mu : Double, c : Double) -> Double raise {
  _levy_check(c, "levy_cdf")
  if x <= mu {
    return 0.0
  }
  @maths.erfc(_levy_z(x, mu, c))
}

///|
/// Lévy 分布的对数分布函数。
pub fn levy_logcdf(x : Double, mu : Double, c : Double) -> Double raise {
  _levy_check(c, "levy_logcdf")
  if x <= mu {
    return -1.0 / 0.0
  }
  @math.ln(@maths.erfc(_levy_z(x, mu, c)))
}

///|
/// Lévy 分布的上尾概率 `erf(sqrt(c / (2 (x - mu))))`，与 `cdf` 同源不相减。
pub fn levy_sf(x : Double, mu : Double, c : Double) -> Double raise {
  _levy_check(c, "levy_sf")
  if x <= mu {
    return 1.0
  }
  @maths.erf(_levy_z(x, mu, c))
}

///|
/// Lévy 分布的对数上尾概率。
pub fn levy_logsf(x : Double, mu : Double, c : Double) -> Double raise {
  _levy_check(c, "levy_logsf")
  if x <= mu {
    return 0.0
  }
  @math.ln(@maths.erf(_levy_z(x, mu, c)))
}

///|
/// Lévy 分布的分位数函数 `mu + c / Phi^-1(p / 2)^2`。
/// `p` 必须落在 `[0, 1]`；`p = 0` 取支撑下界 `mu`、`p = 1` 取 `+inf`。
pub fn levy_ppf(p : Double, mu : Double, c : Double) -> Double raise {
  _levy_check(c, "levy_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("levy_ppf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    mu
  } else if p == 1.0 {
    1.0 / 0.0
  } else {
    let q = _gauss_ppf_std(0.5 * p)
    mu + c / (q * q)
  }
}

///|
/// Lévy 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`mu + c / Phi^-1((1 + p) / 2)^2`。
pub fn levy_isf(p : Double, mu : Double, c : Double) -> Double raise {
  _levy_check(c, "levy_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("levy_isf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    1.0 / 0.0
  } else if p == 1.0 {
    mu
  } else {
    let q = _gauss_ppf_std(0.5 * (1.0 + p))
    mu + c / (q * q)
  }
}
