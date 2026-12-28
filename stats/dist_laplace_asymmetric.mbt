///|
/// 非对称拉普拉斯分布（two-piece Laplace）的密度与分布函数。
/// 形状参数 `kappa > 0`；`kappa = 1` 退化为标准拉普拉斯分布 `Laplace(0, 1)`，
/// `kappa < 1` 右偏（右尾更重）、`kappa > 1` 左偏。覆盖 pdf / logpdf / cdf /
/// logcdf / sf / logsf / ppf / isf 八个入口，支撑为整条实轴。
///
/// 密度定义（`Z = kappa + 1 / kappa`）：
/// - `x >= 0`：`f(x) = exp(-kappa x) / Z`；
/// - `x < 0`：`f(x) = exp(x / kappa) / Z`。
///
/// 矩：均值 `1 / kappa - kappa`，方差 `kappa^2 + 1 / kappa^2`；
/// 关于 `kappa <-> 1 / kappa` 的符号镜像 `F_kappa(x) = 1 - F_{1/kappa}(-x)`。
///
/// 精度口径：
/// - `cdf` 左半支直接给 `kappa^2 / (1 + kappa^2) * exp(x / kappa)`，
///   右半支 `1 - exp(-kappa x) / (1 + kappa^2)` 与左半支在 `x = 0` 连续；
/// - `sf` 左半支收成 `(1 - kappa^2 * expm1(x / kappa)) / (1 + kappa^2)`，不与 1 相减丢位；
/// - `logcdf` / `logsf` 的接近零点一侧走 `log1p`；`logpdf` 直接成型，不经 `ln(pdf)`；
/// - `ppf` / `isf` 是 `ln` / `log1p` 的显式反解，端点取到 `-inf` / `+inf`。

///|
/// 参数校验：`kappa > 0`。
fn _laplace_asymmetric_check(kappa : Double, name : String) -> Unit raise {
  if !(kappa > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: kappa must be positive")
  }
}

///|
/// 非对称拉普拉斯分布的密度函数。
pub fn laplace_asymmetric_pdf(x : Double, kappa : Double) -> Double raise {
  _laplace_asymmetric_check(kappa, "laplace_asymmetric_pdf")
  let norm = 1.0 / (kappa + 1.0 / kappa)
  if x < 0.0 {
    norm * @math.exp(x / kappa)
  } else {
    norm * @math.exp(-kappa * x)
  }
}

///|
/// 非对称拉普拉斯分布的对数密度函数；不经过 `ln(pdf)` 的重算。
pub fn laplace_asymmetric_logpdf(x : Double, kappa : Double) -> Double raise {
  _laplace_asymmetric_check(kappa, "laplace_asymmetric_logpdf")
  let lognorm = @math.ln(kappa + 1.0 / kappa)
  if x < 0.0 {
    x / kappa - lognorm
  } else {
    -kappa * x - lognorm
  }
}

///|
/// 非对称拉普拉斯分布的分布函数。
pub fn laplace_asymmetric_cdf(x : Double, kappa : Double) -> Double raise {
  _laplace_asymmetric_check(kappa, "laplace_asymmetric_cdf")
  let k2 = kappa * kappa
  if x < 0.0 {
    k2 / (1.0 + k2) * @math.exp(x / kappa)
  } else {
    1.0 - @math.exp(-kappa * x) / (1.0 + k2)
  }
}

///|
/// 非对称拉普拉斯分布的对数分布函数。
pub fn laplace_asymmetric_logcdf(x : Double, kappa : Double) -> Double raise {
  _laplace_asymmetric_check(kappa, "laplace_asymmetric_logcdf")
  let k2 = kappa * kappa
  if x < 0.0 {
    2.0 * @math.ln(kappa) - @maths.log1p(k2) + x / kappa
  } else {
    @maths.log1p(-@math.exp(-kappa * x) / (1.0 + k2))
  }
}

///|
/// 非对称拉普拉斯分布的上尾概率；左半支用 `expm1` 收成不与 1 相减的形式。
pub fn laplace_asymmetric_sf(x : Double, kappa : Double) -> Double raise {
  _laplace_asymmetric_check(kappa, "laplace_asymmetric_sf")
  let k2 = kappa * kappa
  if x < 0.0 {
    (1.0 - k2 * @maths.expm1(x / kappa)) / (1.0 + k2)
  } else {
    @math.exp(-kappa * x) / (1.0 + k2)
  }
}

///|
/// 非对称拉普拉斯分布的对数上尾概率。
pub fn laplace_asymmetric_logsf(x : Double, kappa : Double) -> Double raise {
  _laplace_asymmetric_check(kappa, "laplace_asymmetric_logsf")
  let k2 = kappa * kappa
  if x < 0.0 {
    @math.ln(1.0 - k2 * @maths.expm1(x / kappa)) - @maths.log1p(k2)
  } else {
    -kappa * x - @maths.log1p(k2)
  }
}

///|
/// 非对称拉普拉斯分布的分位数函数。`q` 必须落在 `[0, 1]`，
/// 分界点 `p0 = kappa^2 / (1 + kappa^2)` 左侧走 `kappa * ln(...)`、右侧走 `-ln(...) / kappa`；
/// 端点分别精确取到 `-inf` / `+inf`。
pub fn laplace_asymmetric_ppf(q : Double, kappa : Double) -> Double raise {
  _laplace_asymmetric_check(kappa, "laplace_asymmetric_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "laplace_asymmetric_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return -1.0 / 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  let k2 = kappa * kappa
  let p0 = k2 / (1.0 + k2)
  if q < p0 {
    kappa * (@math.ln(q) + @maths.log1p(k2) - 2.0 * @math.ln(kappa))
  } else {
    -(@maths.log1p(-q) + @maths.log1p(k2)) / kappa
  }
}

///|
/// 非对称拉普拉斯分布的生存函数反函数 `isf(q)`。`q` 必须落在 `[0, 1]`，
/// 分界点 `s0 = 1 / (1 + kappa^2)`；端点分别精确取到 `+inf` / `-inf`。
pub fn laplace_asymmetric_isf(q : Double, kappa : Double) -> Double raise {
  _laplace_asymmetric_check(kappa, "laplace_asymmetric_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "laplace_asymmetric_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return -1.0 / 0.0
  }
  let k2 = kappa * kappa
  let s0 = 1.0 / (1.0 + k2)
  if q < s0 {
    -(@math.ln(q) + @maths.log1p(k2)) / kappa
  } else {
    kappa * (@maths.log1p(-q) + @maths.log1p(k2) - 2.0 * @math.ln(kappa))
  }
}
