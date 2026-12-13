///|
/// 均匀分布 U(a, b) 的密度与分布函数。移植自 owl 的 ox_uniform 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `uniform_rvs`。
///
/// 精度口径：
/// - 支撑区间取闭区间 `[a, b]`，端点上的密度为 `1 / (b - a)`；
/// - `cdf` 用 `(x - a) / (b - a)`，`sf` 用 `(b - x) / (b - a)`，两者互补但不互相相减；
/// - `ppf` / `isf` 是线性变换，`p` 落在 `[0, 1]` 时端点精确取到 `a` / `b`。

///|
/// 参数校验：`b > a`。
fn _uniform_check(a : Double, b : Double, name : String) -> Unit raise {
  if b <= a {
    raise @core.OwlError::InvalidArgument("\{name}: b must be greater than a")
  }
}

///|
/// 均匀分布 U(a, b) 的密度函数；区间外为 0。
pub fn uniform_pdf(x : Double, a : Double, b : Double) -> Double raise {
  _uniform_check(a, b, "uniform_pdf")
  if x < a || x > b {
    return 0.0
  }
  1.0 / (b - a)
}

///|
/// 均匀分布 U(a, b) 的对数密度函数；区间外为 `-inf`。
pub fn uniform_logpdf(x : Double, a : Double, b : Double) -> Double raise {
  _uniform_check(a, b, "uniform_logpdf")
  if x < a || x > b {
    return -1.0 / 0.0
  }
  -@math.ln(b - a)
}

///|
/// 均匀分布 U(a, b) 的分布函数。
pub fn uniform_cdf(x : Double, a : Double, b : Double) -> Double raise {
  _uniform_check(a, b, "uniform_cdf")
  if x <= a {
    return 0.0
  }
  if x >= b {
    return 1.0
  }
  (x - a) / (b - a)
}

///|
/// 均匀分布 U(a, b) 的对数分布函数；`x <= a` 时返回 `-inf`。
pub fn uniform_logcdf(x : Double, a : Double, b : Double) -> Double raise {
  _uniform_check(a, b, "uniform_logcdf")
  if x <= a {
    return -1.0 / 0.0
  }
  if x >= b {
    return 0.0
  }
  @math.ln((x - a) / (b - a))
}

///|
/// 均匀分布 U(a, b) 的上尾概率 `1 - cdf`；直接按右端点计算，不与 `cdf` 相减。
pub fn uniform_sf(x : Double, a : Double, b : Double) -> Double raise {
  _uniform_check(a, b, "uniform_sf")
  if x <= a {
    return 1.0
  }
  if x >= b {
    return 0.0
  }
  (b - x) / (b - a)
}

///|
/// 均匀分布 U(a, b) 的对数上尾概率；`x >= b` 时返回 `-inf`。
pub fn uniform_logsf(x : Double, a : Double, b : Double) -> Double raise {
  _uniform_check(a, b, "uniform_logsf")
  if x <= a {
    return 0.0
  }
  if x >= b {
    return -1.0 / 0.0
  }
  @math.ln((b - x) / (b - a))
}

///|
/// 均匀分布 U(a, b) 的分位数函数：`a + p * (b - a)`。
/// `p` 必须落在 `[0, 1]`，端点精确返回 `a` / `b`。
pub fn uniform_ppf(p : Double, a : Double, b : Double) -> Double raise {
  _uniform_check(a, b, "uniform_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "uniform_ppf: p must be inside [0, 1]",
    )
  }
  a + p * (b - a)
}

///|
/// 均匀分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`b - p * (b - a)`。
/// `p` 必须落在 `[0, 1]`，端点精确返回 `b` / `a`。
pub fn uniform_isf(p : Double, a : Double, b : Double) -> Double raise {
  _uniform_check(a, b, "uniform_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "uniform_isf: p must be inside [0, 1]",
    )
  }
  b - p * (b - a)
}
