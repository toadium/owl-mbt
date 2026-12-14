///|
/// F 分布 F(d1, d2) 的密度与分布函数（自由度 d1、d2）。
/// 分布函数落在不完全 Beta 上：令 `y = d1·x / (d1·x + d2)`，
/// - `cdf(x) = I_y(d1/2, d2/2)`，`sf(x) = I_{1-y}(d2/2, d1/2)`，两条尾各自直算；
/// - `pdf` 走对数形式再 `exp`，`d1`、`d2` 很大时不溢出中间量；
/// - `ppf` / `isf` 用 `maths.beta_inc_inv` 反解 y 再换回 x，误差 ≈ 1 ulp。
/// 支撑区间 `(0, ∞)`；`x <= 0` 时密度与分布函数取 0。

///|
/// 参数校验：`d1 > 0`、`d2 > 0`。
fn _f_check(d1 : Double, d2 : Double, name : String) -> Unit raise {
  if !(d1 > 0.0) || !(d2 > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: d1 and d2 must be positive")
  }
}

///|
/// F 分布 F(d1, d2) 的对数密度函数；`x <= 0` 时为 `-inf`。
pub fn f_logpdf(x : Double, d1 : Double, d2 : Double) -> Double raise {
  _f_check(d1, d2, "f_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let a = 0.5 * d1
  let b = 0.5 * d2
  0.5 * d1 * @math.ln(d1) +
  0.5 * d2 * @math.ln(d2) +
  (a - 1.0) * @math.ln(x) -
  (a + b) * @math.ln(d2 + d1 * x) -
  (@maths.log_gamma(a) + @maths.log_gamma(b) - @maths.log_gamma(a + b))
}

///|
/// F 分布 F(d1, d2) 的密度函数。
pub fn f_pdf(x : Double, d1 : Double, d2 : Double) -> Double raise {
  _f_check(d1, d2, "f_pdf")
  if x <= 0.0 {
    return 0.0
  }
  @math.exp(f_logpdf(x, d1, d2))
}

///|
/// F 分布 F(d1, d2) 的分布函数 `I_y(d1/2, d2/2)`，`y = d1·x/(d1·x + d2)`。
pub fn f_cdf(x : Double, d1 : Double, d2 : Double) -> Double raise {
  _f_check(d1, d2, "f_cdf")
  if x <= 0.0 {
    return 0.0
  }
  let y = d1 * x / (d1 * x + d2)
  @maths.beta_inc(0.5 * d1, 0.5 * d2, y)
}

///|
/// F 分布的对数分布函数；`x <= 0` 时返回 `-inf`。
pub fn f_logcdf(x : Double, d1 : Double, d2 : Double) -> Double raise {
  _f_check(d1, d2, "f_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(f_cdf(x, d1, d2))
}

///|
/// F 分布的上尾概率 `I_{1-y}(d2/2, d1/2)`，不与 `cdf` 相减。
pub fn f_sf(x : Double, d1 : Double, d2 : Double) -> Double raise {
  _f_check(d1, d2, "f_sf")
  if x <= 0.0 {
    return 1.0
  }
  @maths.beta_inc(0.5 * d2, 0.5 * d1, d2 / (d1 * x + d2))
}

///|
/// F 分布的对数上尾概率；`x <= 0` 时返回 0。
pub fn f_logsf(x : Double, d1 : Double, d2 : Double) -> Double raise {
  _f_check(d1, d2, "f_logsf")
  if x <= 0.0 {
    return 0.0
  }
  @math.ln(f_sf(x, d1, d2))
}

///|
/// F 分布的分位数函数。`p` 必须落在 `[0, 1]`；端点返回 `0` / `inf`。
pub fn f_ppf(p : Double, d1 : Double, d2 : Double) -> Double raise {
  _f_check(d1, d2, "f_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("f_ppf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  let y = @maths.beta_inc_inv(0.5 * d1, 0.5 * d2, p)
  d2 * y / (d1 * (1.0 - y))
}

///|
/// F 分布的生存函数反函数 `isf(p) = ppf(1 - p)`，在上尾 `I_{1-y}(d2/2, d1/2)` 上反解。
pub fn f_isf(p : Double, d1 : Double, d2 : Double) -> Double raise {
  _f_check(d1, d2, "f_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("f_isf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  if p == 1.0 {
    return 0.0
  }
  let z = @maths.beta_inc_inv(0.5 * d2, 0.5 * d1, p)
  d2 * (1.0 - z) / (d1 * z)
}
