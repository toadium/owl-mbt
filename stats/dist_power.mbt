///|
/// 幂分布 Power(alpha) 的密度与分布函数，支撑 `(0, 1)`。覆盖 pdf / logpdf / cdf /
/// logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `alpha > 0`；支撑 `0 < x < 1`，两端按 `x -> 0+` 与 `x -> 1-` 的极限取值；
/// - `cdf = x^alpha`、`logcdf = alpha ln x` 都是一次幂或一次乘，没有级数；
/// - `sf = -expm1(alpha ln x)`、`logsf = log1mexp(alpha ln x)`，上尾不写 `1 - cdf`；
/// - `logpdf = ln alpha + (alpha - 1) ln x`；
/// - `ppf(p) = p^(1/alpha)`、`isf(p) = exp(log1p(-p) / alpha)`：上侧用 `log1p(-p)`
///   再取指数，`p -> 0` 时 `isf` 不丢有效位。

///|
/// 参数校验：`alpha > 0`。
fn _power_check(alpha : Double, name : String) -> Unit raise {
  if !(alpha > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: alpha must be positive")
  }
}

///|
/// 幂分布的对数密度函数，支撑外按端点极限取值。
pub fn power_logpdf(x : Double, alpha : Double) -> Double raise {
  _power_check(alpha, "power_logpdf")
  if x <= 0.0 {
    // alpha > 1 时 x^(alpha-1) -> 0；alpha = 1 时密度为 1；alpha < 1 时按右极限记为 +inf。
    if alpha > 1.0 {
      -1.0 / 0.0
    } else if alpha == 1.0 {
      0.0
    } else {
      1.0 / 0.0
    }
  } else if x >= 1.0 {
    // 上端点：alpha > 1 时密度发散，alpha = 1 时为 1，alpha < 1 时趋于 0。
    if alpha > 1.0 {
      1.0 / 0.0
    } else if alpha == 1.0 {
      0.0
    } else {
      -1.0 / 0.0
    }
  } else {
    @math.ln(alpha) + (alpha - 1.0) * @math.ln(x)
  }
}

///|
/// 幂分布的密度函数：由 `power_logpdf` 取指数。
pub fn power_pdf(x : Double, alpha : Double) -> Double raise {
  @math.exp(power_logpdf(x, alpha))
}

///|
/// 幂分布的分布函数 `x^alpha`，支撑外取 `0` / `1`。
pub fn power_cdf(x : Double, alpha : Double) -> Double raise {
  _power_check(alpha, "power_cdf")
  if x <= 0.0 {
    0.0
  } else if x >= 1.0 {
    1.0
  } else {
    @maths.pow(x, alpha)
  }
}

///|
/// 幂分布的对数分布函数 `alpha ln x`。
pub fn power_logcdf(x : Double, alpha : Double) -> Double raise {
  _power_check(alpha, "power_logcdf")
  if x <= 0.0 {
    -1.0 / 0.0
  } else if x >= 1.0 {
    0.0
  } else {
    alpha * @math.ln(x)
  }
}

///|
/// 幂分布的上尾概率：`-expm1(alpha ln x)`。
pub fn power_sf(x : Double, alpha : Double) -> Double raise {
  _power_check(alpha, "power_sf")
  if x <= 0.0 {
    1.0
  } else if x >= 1.0 {
    0.0
  } else {
    -@math.expm1(alpha * @math.ln(x))
  }
}

///|
/// 幂分布的对数上尾概率：`log1mexp(alpha ln x)`。
pub fn power_logsf(x : Double, alpha : Double) -> Double raise {
  _power_check(alpha, "power_logsf")
  if x <= 0.0 {
    0.0
  } else if x >= 1.0 {
    -1.0 / 0.0
  } else {
    @maths.log1mexp(alpha * @math.ln(x))
  }
}

///|
/// 幂分布的分位数函数：`p^(1/alpha)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `1`。
pub fn power_ppf(p : Double, alpha : Double) -> Double raise {
  _power_check(alpha, "power_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("power_ppf: p must be inside [0, 1]")
  }
  @maths.pow(p, 1.0 / alpha)
}

///|
/// 幂分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`exp(log1p(-p) / alpha)`。
pub fn power_isf(p : Double, alpha : Double) -> Double raise {
  _power_check(alpha, "power_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("power_isf: p must be inside [0, 1]")
  }
  @math.exp(@maths.log1p(-p) / alpha)
}
