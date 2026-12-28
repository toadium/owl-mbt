///|
/// Birnbaum–Saunders（fatigue-life）分布 BS(alpha, beta) 的密度与分布函数。
/// 形状参数 `alpha > 0`、尺度参数 `beta > 0`（中位数），支撑 `(0, +inf)`。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 结构：取标准正态 `Z`，
/// `z(x) = (1 / alpha) (sqrt(x / beta) - sqrt(beta / x)) = (x - beta) / (alpha sqrt(beta x))`，
/// - `cdf = Phi(z)`、`sf = 1 - Phi(z)` 直接委托 `gaussian_*`（上尾走 `erfc`，不相减）；
/// - `pdf = phi(z) · (x + beta) / (2 alpha x sqrt(beta x))`，`logpdf` 在对数域成型，
///   `pdf = exp(logpdf)`；
/// - `ppf(q)`：令 `z = Phi^{-1}(q)`，解 `u - 1 / u = alpha z`（`u = sqrt(x / beta)`）得
///   `u = (alpha z + sqrt(alpha^2 z^2 + 4)) / 2`，负 `z` 一侧改用等价的
///   `u = 2 / (sqrt(alpha^2 z^2 + 4) - alpha z)` 避开相消，`x = beta u^2`；
/// - `isf(q)`：由 `z = -Phi^{-1}(q)` 走同一条 `u` 路径，两侧不做 `1 - q` 的代换；
/// - 支撑外 `x <= 0`：`cdf = 0`、`sf = 1`、`logcdf = -inf`、`logsf = 0`、`pdf = 0`、`logpdf = -inf`；
/// - 端点：`ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`。

///|
/// `ln(sqrt(2 pi)) = 0.5 ln(2 pi)`。
let _bs_ln_sqrt_2pi : Double = 0.918938533204672742

///|
/// 参数校验：`alpha > 0` 且 `beta > 0`。
fn _bs_check(alpha : Double, beta : Double, name : String) -> Unit raise {
  if !(alpha > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: alpha must be positive")
  }
  if !(beta > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: beta must be positive")
  }
}

///|
/// 标准化变量 `z(x) = (x - beta) / (alpha sqrt(beta x))`，仅对 `x > 0` 调用。
fn _bs_z(x : Double, alpha : Double, beta : Double) -> Double {
  (x - beta) / (alpha * @maths.sqrt(beta * x))
}

///|
/// 由 `z = Phi^{-1}(q)` 解出 `u = sqrt(x / beta)`：`alpha z >= 0` 走直接式，
/// 负侧走有理化式 `2 / (root - alpha z)` 避免大 `|z|` 下两近大数相减。
fn _bs_u(z : Double, alpha : Double) -> Double {
  let az = alpha * z
  let root = @maths.sqrt(az * az + 4.0)
  if az >= 0.0 {
    0.5 * (root + az)
  } else {
    2.0 / (root - az)
  }
}

///|
/// Birnbaum–Saunders 分布的对数密度函数。
pub fn birnbaum_saunders_logpdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _bs_check(alpha, beta, "birnbaum_saunders_logpdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  let z = _bs_z(x, alpha, beta)
  -_bs_ln_sqrt_2pi -
  0.5 * z * z +
  @math.ln(x + beta) -
  @math.ln(2.0 * alpha) -
  @math.ln(x) -
  0.5 * @math.ln(beta * x)
}

///|
/// Birnbaum–Saunders 分布的密度函数。
pub fn birnbaum_saunders_pdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  @math.exp(birnbaum_saunders_logpdf(x, alpha, beta))
}

///|
/// Birnbaum–Saunders 分布的分布函数 `Phi(z(x))`。
pub fn birnbaum_saunders_cdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _bs_check(alpha, beta, "birnbaum_saunders_cdf")
  if x <= 0.0 {
    return 0.0
  }
  gaussian_cdf(_bs_z(x, alpha, beta), 0.0, 1.0)
}

///|
/// Birnbaum–Saunders 分布的对数分布函数 `ln Phi(z(x))`。
pub fn birnbaum_saunders_logcdf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _bs_check(alpha, beta, "birnbaum_saunders_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  gaussian_logcdf(_bs_z(x, alpha, beta), 0.0, 1.0)
}

///|
/// Birnbaum–Saunders 分布的上尾概率 `1 - Phi(z(x))`，直接走 `gaussian_sf`。
pub fn birnbaum_saunders_sf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _bs_check(alpha, beta, "birnbaum_saunders_sf")
  if x <= 0.0 {
    return 1.0
  }
  gaussian_sf(_bs_z(x, alpha, beta), 0.0, 1.0)
}

///|
/// Birnbaum–Saunders 分布的对数上尾概率，直接走 `gaussian_logsf`。
pub fn birnbaum_saunders_logsf(
  x : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _bs_check(alpha, beta, "birnbaum_saunders_logsf")
  if x <= 0.0 {
    return 0.0
  }
  gaussian_logsf(_bs_z(x, alpha, beta), 0.0, 1.0)
}

///|
/// Birnbaum–Saunders 分布的分位数函数。`q` 必须落在 `[0, 1]`，
/// 端点取到 `0` / `+inf`。
pub fn birnbaum_saunders_ppf(
  q : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _bs_check(alpha, beta, "birnbaum_saunders_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "birnbaum_saunders_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 0.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  let z = gaussian_ppf(q, 0.0, 1.0)
  let u = _bs_u(z, alpha)
  beta * u * u
}

///|
/// Birnbaum–Saunders 分布的生存函数反函数 `isf(q)`：取 `z = -Phi^{-1}(q)`
/// 走同一条 `u` 路径，端点取到 `+inf` / `0`。
pub fn birnbaum_saunders_isf(
  q : Double,
  alpha : Double,
  beta : Double,
) -> Double raise {
  _bs_check(alpha, beta, "birnbaum_saunders_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "birnbaum_saunders_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return 0.0
  }
  let z = -gaussian_ppf(q, 0.0, 1.0)
  let u = _bs_u(z, alpha)
  beta * u * u
}
