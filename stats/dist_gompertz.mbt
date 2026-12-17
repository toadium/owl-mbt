///|
/// Gompertz 分布 Gompertz(eta, b)（生存分析里的 Gompertz–Makeham 核心项）的密度与分布函数。
/// 移植自 owl 的 ox_gompertz 一节，覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `gompertz_rvs`。
///
/// 精度口径：
/// - 率参数 `eta > 0`、尺度 `b > 0`；支撑 `x >= 0`，`x < 0` 由 `_gompertz_clamp` 夹到 0；
/// - 记 `k = b / eta * expm1(eta x)`：`sf = exp(-k)`、`logsf = -k`，右尾不经过相减；
/// - `cdf = -expm1(-k)`、`logcdf = ln(-expm1(-k))`：`x` 很小时 `k` 用 `expm1` 保住有效位，
///   `-expm1(-k) ≈ k` 也不丢精度；
/// - `ppf(p) = log1p(-eta / b * log1p(-p)) / eta`、`isf(p) = log1p(-eta / b * ln p) / eta`，
///   端点 `0` / `+inf`；
/// - 与 Gumbel 无关：这里是 `expm1` 线性率的累积，不是极值分布。

///|
/// 把 `x` 夹到 `[0, +inf)`：支撑外取 `x = 0` 的极限值。
fn _gompertz_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`eta > 0`、`b > 0`。
fn _gompertz_check(eta : Double, b : Double, name : String) -> Unit raise {
  if !(eta > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: eta must be positive")
  }
  if !(b > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: b must be positive")
  }
}

///|
/// `k = b / eta * (exp(eta x) - 1)`，`x` 很小时靠 `expm1` 保精度。
fn _gompertz_k(x : Double, eta : Double, b : Double) -> Double {
  b / eta * @maths.expm1(eta * _gompertz_clamp(x))
}

///|
/// Gompertz 分布 Gompertz(eta, b) 的密度函数：`b exp(eta x) exp(-k)`。
pub fn gompertz_pdf(x : Double, eta : Double, b : Double) -> Double raise {
  _gompertz_check(eta, b, "gompertz_pdf")
  let t = _gompertz_clamp(x)
  b * @math.exp(eta * t - _gompertz_k(t, eta, b))
}

///|
/// Gompertz 分布的对数密度函数：`ln b + eta x - k`。
pub fn gompertz_logpdf(x : Double, eta : Double, b : Double) -> Double raise {
  _gompertz_check(eta, b, "gompertz_logpdf")
  let t = _gompertz_clamp(x)
  @math.ln(b) + eta * t - _gompertz_k(t, eta, b)
}

///|
/// Gompertz 分布的分布函数：`1 - exp(-k)`，左端用 `expm1` 保精度。
pub fn gompertz_cdf(x : Double, eta : Double, b : Double) -> Double raise {
  _gompertz_check(eta, b, "gompertz_cdf")
  -@maths.expm1(-_gompertz_k(x, eta, b))
}

///|
/// Gompertz 分布的对数分布函数：`ln(1 - exp(-k))`，走 `ln(-expm1(-k))` 的单条通路。
pub fn gompertz_logcdf(x : Double, eta : Double, b : Double) -> Double raise {
  _gompertz_check(eta, b, "gompertz_logcdf")
  @math.ln(-@maths.expm1(-_gompertz_k(x, eta, b)))
}

///|
/// Gompertz 分布的上尾概率 `1 - cdf`：`exp(-k)`，不做相减。
pub fn gompertz_sf(x : Double, eta : Double, b : Double) -> Double raise {
  _gompertz_check(eta, b, "gompertz_sf")
  @math.exp(-_gompertz_k(x, eta, b))
}

///|
/// Gompertz 分布的对数上尾概率：`-k`，远右尾不下溢成 `-inf`。
pub fn gompertz_logsf(x : Double, eta : Double, b : Double) -> Double raise {
  _gompertz_check(eta, b, "gompertz_logsf")
  -_gompertz_k(x, eta, b)
}

///|
/// Gompertz 分布的分位数函数：`log1p(-eta / b * log1p(-p)) / eta`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn gompertz_ppf(p : Double, eta : Double, b : Double) -> Double raise {
  _gompertz_check(eta, b, "gompertz_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "gompertz_ppf: p must be inside [0, 1]",
    )
  }
  @maths.log1p(-eta / b * @maths.log1p(-p)) / eta
}

///|
/// Gompertz 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`log1p(-eta / b * ln p) / eta`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `+inf` 与 `0`。
pub fn gompertz_isf(p : Double, eta : Double, b : Double) -> Double raise {
  _gompertz_check(eta, b, "gompertz_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "gompertz_isf: p must be inside [0, 1]",
    )
  }
  @maths.log1p(-eta / b * @math.ln(p)) / eta
}
