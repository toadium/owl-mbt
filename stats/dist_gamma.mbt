///|
/// Gamma 分布 Gamma(k, θ) 的密度与分布函数（形状 k、尺度 θ）。
/// 分布函数直接落在 `maths.gamma_p` / `maths.gamma_q` 上：
/// - `cdf(x) = P(k, x/θ)`，`sf(x) = Q(k, x/θ)`，两者都不经过 `1 - cdf` 相减；
/// - `pdf` 走对数形式再 `exp`，形状很大时不溢出中间量；
/// - `ppf` / `isf` 没有闭式，用二分法在 `[0, 2·(k + 10√k + 10)·θ]` 上求根，
///   二分 200 次后区间宽度已低于双精度分辨率，绝对误差 ≈ 1 ulp。
///
/// 已知边界：`cdf` / `sf` 在远尾下溢为 0 时，`logcdf` / `logsf` 返回 `-inf`。

///|
/// 参数校验：`shape > 0`、`scale > 0`。
fn _gamma_check(shape : Double, scale : Double, name : String) -> Unit raise {
  if !(shape > 0.0) || !(scale > 0.0) {
    raise @core.OwlError::InvalidArgument(
      "\{name}: shape and scale must be positive",
    )
  }
}

///|
/// Gamma 分布 Gamma(k, θ) 的对数密度函数；`x < 0` 时为 `-inf`。
pub fn gamma_logpdf(x : Double, shape : Double, scale : Double) -> Double raise {
  _gamma_check(shape, scale, "gamma_logpdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  if x == 0.0 {
    if shape < 1.0 {
      return 1.0 / 0.0
    }
    if shape > 1.0 {
      return -1.0 / 0.0
    }
    return -@math.ln(scale)
  }
  (shape - 1.0) * @math.ln(x) -
  x / scale -
  @maths.log_gamma(shape) -
  shape * @math.ln(scale)
}

///|
/// Gamma 分布 Gamma(k, θ) 的密度函数。
pub fn gamma_pdf(x : Double, shape : Double, scale : Double) -> Double raise {
  _gamma_check(shape, scale, "gamma_pdf")
  if x < 0.0 {
    return 0.0
  }
  @math.exp(gamma_logpdf(x, shape, scale))
}

///|
/// Gamma 分布 Gamma(k, θ) 的分布函数 `P(k, x/θ)`。
pub fn gamma_cdf(x : Double, shape : Double, scale : Double) -> Double raise {
  _gamma_check(shape, scale, "gamma_cdf")
  if x <= 0.0 {
    return 0.0
  }
  @maths.gamma_p(shape, x / scale)
}

///|
/// Gamma 分布的对数分布函数；下溢时返回 `-inf`。
pub fn gamma_logcdf(x : Double, shape : Double, scale : Double) -> Double raise {
  _gamma_check(shape, scale, "gamma_logcdf")
  if x <= 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(@maths.gamma_p(shape, x / scale))
}

///|
/// Gamma 分布的上尾概率 `Q(k, x/θ)`，不与 `cdf` 相减。
pub fn gamma_sf(x : Double, shape : Double, scale : Double) -> Double raise {
  _gamma_check(shape, scale, "gamma_sf")
  if x <= 0.0 {
    return 1.0
  }
  @maths.gamma_q(shape, x / scale)
}

///|
/// Gamma 分布的对数上尾概率；下溢时返回 `-inf`。
pub fn gamma_logsf(x : Double, shape : Double, scale : Double) -> Double raise {
  _gamma_check(shape, scale, "gamma_logsf")
  if x <= 0.0 {
    return 0.0
  }
  @math.ln(@maths.gamma_q(shape, x / scale))
}

///|
/// 在 `[0, hi]` 上二分求 `P(k, x/θ) = p`（`upper = false`）或 `Q = p`。
fn _gamma_quantile(
  p : Double,
  shape : Double,
  scale : Double,
  upper : Bool,
) -> Double raise {
  // 从均值 scale·shape 起步：分位数大于均值时进入倍增支，小于均值时直接二分。
  let mut hi = scale * shape
  let mut grow = 0
  let done = fn(hi : Double) -> Bool raise {
    if upper {
      @maths.gamma_q(shape, hi / scale) <= p
    } else {
      @maths.gamma_p(shape, hi / scale) >= p
    }
  }
  while !done(hi) && grow < 200 {
    hi *= 2.0
    grow += 1
  }
  let mut lo = 0.0
  let mut n = 0
  while n < 200 {
    let mid = 0.5 * (lo + hi)
    if done(mid) {
      hi = mid
    } else {
      lo = mid
    }
    n += 1
  }
  0.5 * (lo + hi)
}

///|
/// Gamma 分布的分位数函数。`p` 必须落在 `[0, 1]`；端点返回 `0` / `inf`。
pub fn gamma_ppf(p : Double, shape : Double, scale : Double) -> Double raise {
  _gamma_check(shape, scale, "gamma_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("gamma_ppf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  _gamma_quantile(p, shape, scale, false)
}

///|
/// Gamma 分布的生存函数反函数 `isf(p) = ppf(1 - p)`；上尾直接用 `Q` 求根。
pub fn gamma_isf(p : Double, shape : Double, scale : Double) -> Double raise {
  _gamma_check(shape, scale, "gamma_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("gamma_isf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  if p == 1.0 {
    return 0.0
  }
  _gamma_quantile(p, shape, scale, true)
}
