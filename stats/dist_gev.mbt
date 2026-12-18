///|
/// 广义极值分布 GEV(mu, sigma, xi) 的密度与分布函数。覆盖 pdf / logpdf / cdf /
/// logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `sigma > 0`、`xi` 为有限实数（不允许 NaN）；支撑由 `t = 1 + xi z > 0` 给出，
///   `xi > 0` 时下界为 `mu - sigma / xi`，`xi < 0` 时上界为 `mu - sigma / xi`；
/// - 记 `z = (x - mu) / sigma`：`logcdf = -t^(-1/xi)`，`cdf = exp(logcdf)`、
///   `logsf = log1mexp(logcdf)`、`sf = -expm1(logcdf)`，四个尾量共用同一核，
///   上尾不写 `1 - cdf`；
/// - `xi = 0` 单独成支，退化为 Gumbel：`logcdf = -exp(-z)`；
/// - `logpdf = -ln sigma + (-1/xi - 1) ln t - t^(-1/xi)`，`xi = 0` 时
///   `logpdf = -ln sigma - z - exp(-z)`；
/// - `ppf(p) = mu + sigma expm1(-xi ln(-ln p)) / xi`，`isf` 用 `-log1p(-p)` 代替
///   `-ln(1 - p)`，`p -> 0` 一侧不丢有效位；`xi = 0` 时取 `mu - sigma ln(-ln p)`。

///|
/// 参数校验：`sigma > 0` 且 `xi` 不是 NaN。
fn _gev_check(sigma : Double, xi : Double, name : String) -> Unit raise {
  if !(sigma > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: sigma must be positive")
  }
  if xi != xi {
    raise @core.OwlError::InvalidArgument("\{name}: xi must not be NaN")
  }
}

///|
/// `t = 1 + xi z`：支撑由 `t > 0` 给出。
fn _gev_t(z : Double, xi : Double) -> Double {
  1.0 + xi * z
}

///|
/// 对数分布函数 `-t^(-1/xi)`，`xi = 0` 时退化为 `-exp(-z)`。
fn _gev_logcdf_z(z : Double, t : Double, xi : Double) -> Double {
  if xi == 0.0 {
    -@math.exp(-z)
  } else {
    -@maths.pow(t, -1.0 / xi)
  }
}

///|
/// GEV 分布的分布函数。
pub fn gev_cdf(
  x : Double,
  mu : Double,
  sigma : Double,
  xi : Double,
) -> Double raise {
  _gev_check(sigma, xi, "gev_cdf")
  let z = (x - mu) / sigma
  let t = _gev_t(z, xi)
  if t <= 0.0 {
    // 支撑外：xi > 0 时落在下界以下，否则落在上界以上。
    if xi > 0.0 {
      0.0
    } else {
      1.0
    }
  } else {
    @math.exp(_gev_logcdf_z(z, t, xi))
  }
}

///|
/// GEV 分布的对数分布函数，支撑外取 `-inf` / `0`。
pub fn gev_logcdf(
  x : Double,
  mu : Double,
  sigma : Double,
  xi : Double,
) -> Double raise {
  _gev_check(sigma, xi, "gev_logcdf")
  let z = (x - mu) / sigma
  let t = _gev_t(z, xi)
  if t <= 0.0 {
    if xi > 0.0 {
      -1.0 / 0.0
    } else {
      0.0
    }
  } else {
    _gev_logcdf_z(z, t, xi)
  }
}

///|
/// GEV 分布的上尾概率：`-expm1(logcdf)`，不与 `cdf` 相减。
pub fn gev_sf(
  x : Double,
  mu : Double,
  sigma : Double,
  xi : Double,
) -> Double raise {
  _gev_check(sigma, xi, "gev_sf")
  let z = (x - mu) / sigma
  let t = _gev_t(z, xi)
  if t <= 0.0 {
    if xi > 0.0 {
      1.0
    } else {
      0.0
    }
  } else {
    -@math.expm1(_gev_logcdf_z(z, t, xi))
  }
}

///|
/// GEV 分布的对数上尾概率：`log1mexp(logcdf)`。
pub fn gev_logsf(
  x : Double,
  mu : Double,
  sigma : Double,
  xi : Double,
) -> Double raise {
  _gev_check(sigma, xi, "gev_logsf")
  let z = (x - mu) / sigma
  let t = _gev_t(z, xi)
  if t <= 0.0 {
    if xi > 0.0 {
      0.0
    } else {
      -1.0 / 0.0
    }
  } else {
    @maths.log1mexp(_gev_logcdf_z(z, t, xi))
  }
}

///|
/// GEV 分布的对数密度函数，支撑外取 `-inf`。
pub fn gev_logpdf(
  x : Double,
  mu : Double,
  sigma : Double,
  xi : Double,
) -> Double raise {
  _gev_check(sigma, xi, "gev_logpdf")
  let z = (x - mu) / sigma
  let t = _gev_t(z, xi)
  if t <= 0.0 {
    -1.0 / 0.0
  } else if xi == 0.0 {
    -@math.ln(sigma) - z - @math.exp(-z)
  } else {
    -@math.ln(sigma) +
    (-1.0 / xi - 1.0) * @math.ln(t) -
    @maths.pow(t, -1.0 / xi)
  }
}

///|
/// GEV 分布的密度函数：由 `gev_logpdf` 取指数。
pub fn gev_pdf(
  x : Double,
  mu : Double,
  sigma : Double,
  xi : Double,
) -> Double raise {
  @math.exp(gev_logpdf(x, mu, sigma, xi))
}

///|
/// GEV 分布的分位数函数：`mu + sigma expm1(-xi ln(-ln p)) / xi`。
/// `p` 必须落在 `[0, 1]`；端点按各自极限取到支撑端点或 `+inf`。
pub fn gev_ppf(
  p : Double,
  mu : Double,
  sigma : Double,
  xi : Double,
) -> Double raise {
  _gev_check(sigma, xi, "gev_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("gev_ppf: p must be inside [0, 1]")
  }
  let u = -@math.ln(p)
  if xi == 0.0 {
    mu - sigma * @math.ln(u)
  } else {
    mu + sigma * @maths.expm1(-xi * @math.ln(u)) / xi
  }
}

///|
/// GEV 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：以 `-log1p(-p)` 代替 `-ln(1 - p)`。
pub fn gev_isf(
  p : Double,
  mu : Double,
  sigma : Double,
  xi : Double,
) -> Double raise {
  _gev_check(sigma, xi, "gev_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("gev_isf: p must be inside [0, 1]")
  }
  let u = -@maths.log1p(-p)
  if xi == 0.0 {
    mu - sigma * @math.ln(u)
  } else {
    mu + sigma * @maths.expm1(-xi * @math.ln(u)) / xi
  }
}
