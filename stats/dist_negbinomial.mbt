///|
/// 负二项分布 NB(r, p) 的离散概率与分布函数（次数 r > 0、成功概率 p ∈ (0, 1]）。
///
/// 取值口径：k 取"第 r 次成功之前累计的失败次数"，支撑集 `{0, 1, 2, ...}`；
/// r 允许非整数，经 Gamma 函数连续化。
/// - `pmf(k) = Γ(k+r) / (k! · Γ(r)) · p^r · (1-p)^k`，对数形式组装，大 k 不溢出；
/// - `cdf(k) = I_p(r, k+1)`、`sf(k) = I_{1-p}(k+1, r)`，直接落在不完全 Beta 上，两条尾各自直算；
/// - `ppf` / `isf` 都是"最小整数 k 使 `sf(k) ≤ p`"，倍增定界后整数二分（支撑集无上界）。
///
/// 分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零；`p = 1` 时质量全部落在 0。

///|
/// 参数校验：`r > 0`、`0 < p ≤ 1`。
fn _negbinomial_check(r : Double, p : Double, name : String) -> Unit raise {
  if !(r > 0.0) || !(p > 0.0) || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "\{name}: requires r > 0 and p in (0, 1]",
    )
  }
}

///|
/// 负二项分布 NB(r, p) 的对数概率质量函数；非整数点或 `k < 0` 时为 `-inf`。
pub fn negbinomial_logpmf(k : Double, r : Double, p : Double) -> Double raise {
  _negbinomial_check(r, p, "negbinomial_logpmf")
  if k < 0.0 || k != k.floor() {
    return -1.0 / 0.0
  }
  if p == 1.0 {
    if k == 0.0 {
      return 0.0
    }
    return -1.0 / 0.0
  }
  @maths.log_gamma(k + r) -
  @maths.log_gamma(k + 1.0) -
  @maths.log_gamma(r) +
  r * @math.ln(p) +
  k * @maths.log1p(-p)
}

///|
/// 负二项分布 NB(r, p) 的概率质量函数。
pub fn negbinomial_pmf(k : Double, r : Double, p : Double) -> Double raise {
  _negbinomial_check(r, p, "negbinomial_pmf")
  @math.exp(negbinomial_logpmf(k, r, p))
}

///|
/// 负二项分布的分布函数 `I_p(r, k+1)`，按 `floor(x)` 取整。
pub fn negbinomial_cdf(x : Double, r : Double, p : Double) -> Double raise {
  _negbinomial_check(r, p, "negbinomial_cdf")
  if x < 0.0 {
    return 0.0
  }
  @maths.beta_inc(r, x.floor() + 1.0, p)
}

///|
/// 负二项分布的对数分布函数；`x < 0` 时返回 `-inf`。
pub fn negbinomial_logcdf(x : Double, r : Double, p : Double) -> Double raise {
  _negbinomial_check(r, p, "negbinomial_logcdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(negbinomial_cdf(x, r, p))
}

///|
/// 负二项分布的上尾概率 `I_{1-p}(k+1, r)`，不与 `cdf` 相减。
pub fn negbinomial_sf(x : Double, r : Double, p : Double) -> Double raise {
  _negbinomial_check(r, p, "negbinomial_sf")
  if x < 0.0 {
    return 1.0
  }
  @maths.beta_inc(x.floor() + 1.0, r, 1.0 - p)
}

///|
/// 负二项分布的对数上尾概率；`x < 0` 时返回 0。
pub fn negbinomial_logsf(x : Double, r : Double, p : Double) -> Double raise {
  _negbinomial_check(r, p, "negbinomial_logsf")
  if x < 0.0 {
    return 0.0
  }
  @math.ln(negbinomial_sf(x, r, p))
}

///|
/// 上尾 `sf` 上的整数求根：返回最小的 k 使 `sf(k) ≤ p`。
/// `ppf` 与 `isf` 共用这一段，`ppf(p)` 等价于在 `1 - p` 上求上尾。
fn _negbinomial_isf_search(
  p : Double,
  r : Double,
  p_param : Double,
) -> Double raise {
  let mean = r * (1.0 - p_param) / p_param
  let sd = (r * (1.0 - p_param)).sqrt() / p_param
  let mut hi = (mean + 10.0 * sd + 10.0).ceil()
  let mut grow = 0
  while negbinomial_sf(hi, r, p_param) > p && grow < 200 {
    hi *= 2.0
    grow += 1
  }
  let mut lo = 0.0
  let mut n = 0
  while lo < hi && n < 200 {
    let k = ((lo + hi) * 0.5).floor()
    if negbinomial_sf(k, r, p_param) <= p {
      hi = k
    } else {
      lo = k + 1.0
    }
    n += 1
  }
  lo
}

///|
/// 负二项分布的分位数函数：返回最小的整数 k 使 `cdf(k) ≥ p`。
/// `p = 0` 返回 0，`p = 1` 返回 `inf`。
pub fn negbinomial_ppf(
  p : Double,
  r : Double,
  p_param : Double,
) -> Double raise {
  _negbinomial_check(r, p_param, "negbinomial_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "negbinomial_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  _negbinomial_isf_search(1.0 - p, r, p_param)
}

///|
/// 负二项分布的生存函数反函数：返回最小的整数 k 使 `sf(k) ≤ p`。
/// `p = 0` 返回 `inf`，`p = 1` 返回 0。
pub fn negbinomial_isf(
  p : Double,
  r : Double,
  p_param : Double,
) -> Double raise {
  _negbinomial_check(r, p_param, "negbinomial_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "negbinomial_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  if p == 1.0 {
    return 0.0
  }
  _negbinomial_isf_search(p, r, p_param)
}
