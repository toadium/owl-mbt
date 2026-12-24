///|
/// 非中心卡方分布 χ²(k, λ) 的密度与分布函数（自由度 `k > 0`、非中心参数 `λ ≥ 0`）。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 结构：χ²(k, λ) 是中心卡方的 Poisson 混合——
/// 取 `J ~ Poisson(λ/2)`，则 `χ²(k, λ) = χ²(k + 2J)`。
/// 于是四个尾量都是同一族权重的加权和：
/// - `cdf(x) = Σ_j w_j · χ²_cdf(x; k + 2j)`
/// - `sf(x)  = Σ_j w_j · χ²_sf(x; k + 2j)`（上尾直接累加，不做 `1 - cdf`）
/// - `pdf(x) = Σ_j w_j · χ²_pdf(x; k + 2j)`
/// 其中 `w_j = exp(-λ/2) (λ/2)^j / j!`。
///
/// 数值口径：
/// - 权重在以对数域递推（`ln w_{j+1} = ln w_j + ln(λ/2) - ln(j+1)`）后单项取 exp，
///   `λ` 很大时 `exp(-λ/2)` 也不下溢为零；
/// - 截断取 `j ≤ ⌈λ/2 + 10√(λ/2 + 1) + 40⌉`，该处的 Poisson 尾已低于 1e-30，
///   且 `χ²(x; k + 2j)` 随 `j` 迅速减小，截断误差远在双精度之下；
/// - `λ = 0` 退化为中心卡方，单支返回 `χ²` 对应入口（用例逐点互校）；
/// - `ppf` / `isf` 无闭式：先倍增找上界，再在该区间上定长二分（80 次）。

///|
/// 参数校验：`k > 0`、`λ ≥ 0`。
fn _noncentral_chi2_check(
  k : Double,
  lambda : Double,
  name : String,
) -> Unit raise {
  if !(k > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: k must be positive")
  }
  if !(lambda >= 0.0) {
    raise @core.OwlError::InvalidArgument(
      "\{name}: lambda must be non-negative",
    )
  }
}

///|
/// 混合权重的截断下标 `⌈λ/2 + 10√(λ/2 + 1) + 40⌉`。
fn _noncentral_chi2_jmax(lambda : Double) -> Int32 {
  let half = 0.5 * lambda
  (half + 10.0 * @maths.sqrt(half + 1.0) + 40.0).ceil().to_int()
}

///|
/// `cdf` 的 Poisson 混合求和。
fn _noncentral_chi2_cdf_mix(
  x : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  let half = 0.5 * lambda
  if half <= 0.0 {
    return chi2_cdf(x, k)
  }
  let lnhalf = @math.ln(half)
  let jmax = _noncentral_chi2_jmax(lambda)
  let mut lnw = -half
  let mut acc = 0.0
  let mut j = 0
  while j <= jmax {
    acc = acc + @math.exp(lnw) * chi2_cdf(x, k + 2.0 * j.to_double())
    j = j + 1
    lnw = lnw + lnhalf - @math.ln(j.to_double())
  }
  acc
}

///|
/// `sf` 的 Poisson 混合求和（上尾直接累加）。
fn _noncentral_chi2_sf_mix(
  x : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  let half = 0.5 * lambda
  if half <= 0.0 {
    return chi2_sf(x, k)
  }
  let lnhalf = @math.ln(half)
  let jmax = _noncentral_chi2_jmax(lambda)
  let mut lnw = -half
  let mut acc = 0.0
  let mut j = 0
  while j <= jmax {
    acc = acc + @math.exp(lnw) * chi2_sf(x, k + 2.0 * j.to_double())
    j = j + 1
    lnw = lnw + lnhalf - @math.ln(j.to_double())
  }
  acc
}

///|
/// `pdf` 的 Poisson 混合求和。
fn _noncentral_chi2_pdf_mix(
  x : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  let half = 0.5 * lambda
  if half <= 0.0 {
    return chi2_pdf(x, k)
  }
  let lnhalf = @math.ln(half)
  let jmax = _noncentral_chi2_jmax(lambda)
  let mut lnw = -half
  let mut acc = 0.0
  let mut j = 0
  while j <= jmax {
    acc = acc + @math.exp(lnw) * chi2_pdf(x, k + 2.0 * j.to_double())
    j = j + 1
    lnw = lnw + lnhalf - @math.ln(j.to_double())
  }
  acc
}

///|
/// 非中心卡方分布的分布函数；`x ≤ 0` 时为 0。
pub fn noncentral_chi2_cdf(
  x : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_chi2_check(k, lambda, "noncentral_chi2_cdf")
  if x <= 0.0 {
    return 0.0
  }
  _noncentral_chi2_cdf_mix(x, k, lambda).max(0.0).min(1.0)
}

///|
/// 非中心卡方分布的对数分布函数；`x ≤ 0` 时为 `-inf`。
pub fn noncentral_chi2_logcdf(
  x : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  @math.ln(noncentral_chi2_cdf(x, k, lambda))
}

///|
/// 非中心卡方分布的生存函数；`x ≤ 0` 时为 1。
pub fn noncentral_chi2_sf(
  x : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_chi2_check(k, lambda, "noncentral_chi2_sf")
  if x <= 0.0 {
    return 1.0
  }
  _noncentral_chi2_sf_mix(x, k, lambda).max(0.0).min(1.0)
}

///|
/// 非中心卡方分布的对数上尾概率；`x ≤ 0` 时为 0。
pub fn noncentral_chi2_logsf(
  x : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  @math.ln(noncentral_chi2_sf(x, k, lambda))
}

///|
/// 非中心卡方分布的密度函数；`x ≤ 0` 时为 0。
pub fn noncentral_chi2_pdf(
  x : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_chi2_check(k, lambda, "noncentral_chi2_pdf")
  if x <= 0.0 {
    return 0.0
  }
  _noncentral_chi2_pdf_mix(x, k, lambda).max(0.0)
}

///|
/// 非中心卡方分布的对数密度函数；`x ≤ 0` 时为 `-inf`。
pub fn noncentral_chi2_logpdf(
  x : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  @math.ln(noncentral_chi2_pdf(x, k, lambda))
}

///|
/// 非中心卡方分布的分位函数；`p` 必须落在 `[0, 1]`，
/// 端点返回 `0` / `+inf`。无闭式：倍增找上界后在 `[0, hi]` 上定长二分（80 次）。
pub fn noncentral_chi2_ppf(
  p : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_chi2_check(k, lambda, "noncentral_chi2_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "noncentral_chi2_ppf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 0.0
  }
  if p >= 1.0 {
    return 1.0 / 0.0
  }
  let mut hi = chi2_ppf(p, k) + 1.0
  while noncentral_chi2_cdf(hi, k, lambda) < p {
    hi = 2.0 * hi
  }
  let mut lo = 0.0
  let mut i = 0
  while i < 80 {
    let mid = 0.5 * (lo + hi)
    if noncentral_chi2_cdf(mid, k, lambda) < p {
      lo = mid
    } else {
      hi = mid
    }
    i = i + 1
  }
  0.5 * (lo + hi)
}

///|
/// 非中心卡方分布的生存函数反函数；端点返回 `+inf` / `0`。
/// 在 `[0, hi]` 上对 `sf(x) = p` 定长二分（80 次）。
pub fn noncentral_chi2_isf(
  p : Double,
  k : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_chi2_check(k, lambda, "noncentral_chi2_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "noncentral_chi2_isf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 1.0 / 0.0
  }
  if p >= 1.0 {
    return 0.0
  }
  let mut hi = chi2_ppf(1.0 - p, k) + 1.0
  while noncentral_chi2_sf(hi, k, lambda) > p {
    hi = 2.0 * hi
  }
  let mut lo = 0.0
  let mut i = 0
  while i < 80 {
    let mid = 0.5 * (lo + hi)
    if noncentral_chi2_sf(mid, k, lambda) > p {
      lo = mid
    } else {
      hi = mid
    }
    i = i + 1
  }
  0.5 * (lo + hi)
}
