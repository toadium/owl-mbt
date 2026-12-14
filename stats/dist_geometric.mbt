///|
/// 几何分布 Geom(p) 的离散概率与分布函数（成功概率 p ∈ (0, 1]）。
///
/// 取值口径：k 取"首次成功之前的失败次数"，支撑集 `{0, 1, 2, ...}`。
/// - `pmf(k) = (1-p)^k · p`；`cdf(k) = 1 - (1-p)^{k+1}`、`sf(k) = (1-p)^{k+1}`，两条尾各自直算；
/// - `cdf` 用 `-expm1((k+1)·log1p(-p))`，`sf` 用 `exp((k+1)·log1p(-p))`，小 p 时不掉有效位；
/// - `ppf` / `isf` 都是"最小整数 k 使 `sf(k) ≤ p`"，倍增定界后整数二分（支撑集无上界）。
///
/// 分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零；`p = 1` 时质量全部落在 0。

///|
/// 参数校验：`0 < p ≤ 1`。
fn _geometric_check(p : Double, name : String) -> Unit raise {
  if !(p > 0.0) || p > 1.0 {
    raise @core.OwlError::InvalidArgument("\{name}: p must be inside (0, 1]")
  }
}

///|
/// 几何分布 Geom(p) 的对数概率质量函数；非整数点或 `k < 0` 时为 `-inf`。
pub fn geometric_logpmf(k : Double, p : Double) -> Double raise {
  _geometric_check(p, "geometric_logpmf")
  if k < 0.0 || k != k.floor() {
    return -1.0 / 0.0
  }
  if p == 1.0 {
    if k == 0.0 {
      return 0.0
    }
    return -1.0 / 0.0
  }
  k * @maths.log1p(-p) + @math.ln(p)
}

///|
/// 几何分布 Geom(p) 的概率质量函数。
pub fn geometric_pmf(k : Double, p : Double) -> Double raise {
  _geometric_check(p, "geometric_pmf")
  @math.exp(geometric_logpmf(k, p))
}

///|
/// 几何分布的分布函数 `P(X ≤ k) = 1 - (1-p)^{k+1}`，按 `floor(x)` 取整。
pub fn geometric_cdf(x : Double, p : Double) -> Double raise {
  _geometric_check(p, "geometric_cdf")
  if x < 0.0 {
    return 0.0
  }
  -@maths.expm1((x.floor() + 1.0) * @maths.log1p(-p))
}

///|
/// 几何分布的对数分布函数；`x < 0` 时返回 `-inf`。
pub fn geometric_logcdf(x : Double, p : Double) -> Double raise {
  _geometric_check(p, "geometric_logcdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(geometric_cdf(x, p))
}

///|
/// 几何分布的上尾概率 `P(X > k) = (1-p)^{k+1}`，不与 `cdf` 相减。
pub fn geometric_sf(x : Double, p : Double) -> Double raise {
  _geometric_check(p, "geometric_sf")
  if x < 0.0 {
    return 1.0
  }
  @math.exp((x.floor() + 1.0) * @maths.log1p(-p))
}

///|
/// 几何分布的对数上尾概率；`x < 0` 时返回 0。
pub fn geometric_logsf(x : Double, p : Double) -> Double raise {
  _geometric_check(p, "geometric_logsf")
  if x < 0.0 {
    return 0.0
  }
  @math.ln(geometric_sf(x, p))
}

///|
/// 上尾 `sf` 上的整数求根：返回最小的 k 使 `sf(k) ≤ p`。
/// `ppf` 与 `isf` 共用这一段，`ppf(p)` 等价于在 `1 - p` 上求上尾。
fn _geometric_isf_search(p : Double, p_param : Double) -> Double raise {
  let mean = (1.0 - p_param) / p_param
  let sd = (1.0 - p_param).sqrt() / p_param
  let mut hi = (mean + 10.0 * sd + 10.0).ceil()
  let mut grow = 0
  while geometric_sf(hi, p_param) > p && grow < 200 {
    hi *= 2.0
    grow += 1
  }
  let mut lo = 0.0
  let mut n = 0
  while lo < hi && n < 200 {
    let k = ((lo + hi) * 0.5).floor()
    if geometric_sf(k, p_param) <= p {
      hi = k
    } else {
      lo = k + 1.0
    }
    n += 1
  }
  lo
}

///|
/// 几何分布的分位数函数：返回最小的整数 k 使 `cdf(k) ≥ p`。
/// `p = 0` 返回 0，`p = 1` 返回 `inf`。
pub fn geometric_ppf(p : Double, p_param : Double) -> Double raise {
  _geometric_check(p_param, "geometric_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "geometric_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  _geometric_isf_search(1.0 - p, p_param)
}

///|
/// 几何分布的生存函数反函数：返回最小的整数 k 使 `sf(k) ≤ p`。
/// `p = 0` 返回 `inf`，`p = 1` 返回 0。
pub fn geometric_isf(p : Double, p_param : Double) -> Double raise {
  _geometric_check(p_param, "geometric_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "geometric_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  if p == 1.0 {
    return 0.0
  }
  _geometric_isf_search(p, p_param)
}
