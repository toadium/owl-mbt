///|
/// 非中心 F 分布 F'(d1, d2, λ) 的密度与分布函数
/// （自由度 `d1 > 0`、`d2 > 0`，非中心参数 `λ ≥ 0`）。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 结构：`F' = (χ²(d1, λ) / d1) / (χ²(d2) / d2)`。取 `J ~ Poisson(λ/2)`，
/// 则 `χ²(d1, λ) = χ²(d1 + 2J)`，条件于 `J = j` 有
/// `F' | j = c_j · F(d1 + 2j, d2)`，其中 `c_j = (d1 + 2j) / d1`。
/// 于是（记 `y = d1 x / (d1 x + d2)`，**与 j 无关**，`a_j = (d1 + 2j) / 2`、`b = d2 / 2`）：
/// - `cdf(x) = Σ_j w_j · I_y(a_j, b)`
/// - `sf(x)  = Σ_j w_j · I_{1-y}(b, a_j)`（上尾直接加权，不做 `1 - cdf`）
/// - `pdf(x) = Σ_j w_j · f(x / c_j; d1 + 2j, d2) / c_j`
/// 其中 `w_j = exp(-λ/2) (λ/2)^j / j!`。
///
/// 数值口径：
/// - 权重在对数域递推（`ln w_{j+1} = ln w_j + ln(λ/2) - ln(j+1)`）后单项取 exp；
/// - 截断 `j ≤ ⌈λ/2 + 10√(λ/2 + 1) + 40⌉`（Poisson 尾低于 1e-30）；
/// - `λ = 0` 退化为中心 F，三处混合求和各自单支返回 `f_cdf` / `f_sf` / `f_pdf`；
/// - `ppf` / `isf` 无闭式：倍增找上界后在 `[0, hi]` 上定长二分（80 次）。

///|
/// 参数校验：`d1 > 0`、`d2 > 0`、`λ ≥ 0`。
fn _noncentral_f_check(
  d1 : Double,
  d2 : Double,
  lambda : Double,
  name : String,
) -> Unit raise {
  if !(d1 > 0.0) || !(d2 > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: d1 and d2 must be positive")
  }
  if !(lambda >= 0.0) {
    raise @core.OwlError::InvalidArgument(
      "\{name}: lambda must be non-negative",
    )
  }
}

///|
/// 混合权重的截断下标 `⌈λ/2 + 10√(λ/2 + 1) + 40⌉`。
fn _noncentral_f_jmax(lambda : Double) -> Int32 {
  let half = 0.5 * lambda
  (half + 10.0 * @maths.sqrt(half + 1.0) + 40.0).ceil().to_int()
}

///|
/// `cdf` 的 Poisson 混合求和。
fn _noncentral_f_cdf_mix(
  x : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  let half = 0.5 * lambda
  let y = d1 * x / (d1 * x + d2)
  let b = 0.5 * d2
  let lnhalf = @math.ln(half)
  let jmax = _noncentral_f_jmax(lambda)
  let mut lnw = -half
  let mut acc = 0.0
  let mut j = 0
  while j <= jmax {
    let a = 0.5 * (d1 + 2.0 * j.to_double())
    acc = acc + @math.exp(lnw) * @maths.beta_inc(a, b, y)
    j = j + 1
    lnw = lnw + lnhalf - @math.ln(j.to_double())
  }
  acc
}

///|
/// `sf` 的 Poisson 混合求和（上尾直接累加）。
fn _noncentral_f_sf_mix(
  x : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  let half = 0.5 * lambda
  let z = d2 / (d1 * x + d2)
  let b = 0.5 * d2
  let lnhalf = @math.ln(half)
  let jmax = _noncentral_f_jmax(lambda)
  let mut lnw = -half
  let mut acc = 0.0
  let mut j = 0
  while j <= jmax {
    let a = 0.5 * (d1 + 2.0 * j.to_double())
    acc = acc + @math.exp(lnw) * @maths.beta_inc(b, a, z)
    j = j + 1
    lnw = lnw + lnhalf - @math.ln(j.to_double())
  }
  acc
}

///|
/// `pdf` 的 Poisson 混合求和：条件于 `J = j` 时 `F' = c_j · F(d1 + 2j, d2)`。
fn _noncentral_f_pdf_mix(
  x : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  let half = 0.5 * lambda
  let lnhalf = @math.ln(half)
  let jmax = _noncentral_f_jmax(lambda)
  let mut lnw = -half
  let mut acc = 0.0
  let mut j = 0
  while j <= jmax {
    let df1 = d1 + 2.0 * j.to_double()
    let c = df1 / d1
    acc = acc + @math.exp(lnw) * f_pdf(x / c, df1, d2) / c
    j = j + 1
    lnw = lnw + lnhalf - @math.ln(j.to_double())
  }
  acc
}

///|
/// 非中心 F 分布的分布函数；`x ≤ 0` 时为 0。
pub fn noncentral_f_cdf(
  x : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_f_check(d1, d2, lambda, "noncentral_f_cdf")
  if x <= 0.0 {
    return 0.0
  }
  if lambda <= 0.0 {
    return f_cdf(x, d1, d2)
  }
  _noncentral_f_cdf_mix(x, d1, d2, lambda).max(0.0).min(1.0)
}

///|
/// 非中心 F 分布的对数分布函数；`x ≤ 0` 时为 `-inf`。
pub fn noncentral_f_logcdf(
  x : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  @math.ln(noncentral_f_cdf(x, d1, d2, lambda))
}

///|
/// 非中心 F 分布的生存函数；`x ≤ 0` 时为 1。
pub fn noncentral_f_sf(
  x : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_f_check(d1, d2, lambda, "noncentral_f_sf")
  if x <= 0.0 {
    return 1.0
  }
  if lambda <= 0.0 {
    return f_sf(x, d1, d2)
  }
  _noncentral_f_sf_mix(x, d1, d2, lambda).max(0.0).min(1.0)
}

///|
/// 非中心 F 分布的对数上尾概率；`x ≤ 0` 时为 0。
pub fn noncentral_f_logsf(
  x : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  @math.ln(noncentral_f_sf(x, d1, d2, lambda))
}

///|
/// 非中心 F 分布的密度函数；`x ≤ 0` 时为 0。
pub fn noncentral_f_pdf(
  x : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_f_check(d1, d2, lambda, "noncentral_f_pdf")
  if x <= 0.0 {
    return 0.0
  }
  if lambda <= 0.0 {
    return f_pdf(x, d1, d2)
  }
  _noncentral_f_pdf_mix(x, d1, d2, lambda).max(0.0)
}

///|
/// 非中心 F 分布的对数密度函数；`x ≤ 0` 时为 `-inf`。
pub fn noncentral_f_logpdf(
  x : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  @math.ln(noncentral_f_pdf(x, d1, d2, lambda))
}

///|
/// 非中心 F 分布的分位函数；`p` 必须落在 `[0, 1]`，端点返回 `0` / `+inf`。
/// 无闭式：倍增找上界后在 `[0, hi]` 上定长二分（80 次）。
pub fn noncentral_f_ppf(
  p : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_f_check(d1, d2, lambda, "noncentral_f_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "noncentral_f_ppf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 0.0
  }
  if p >= 1.0 {
    return 1.0 / 0.0
  }
  let mut hi = f_ppf(p, d1, d2) + 1.0
  while noncentral_f_cdf(hi, d1, d2, lambda) < p {
    hi = 2.0 * hi
  }
  let mut lo = 0.0
  let mut i = 0
  while i < 80 {
    let mid = 0.5 * (lo + hi)
    if noncentral_f_cdf(mid, d1, d2, lambda) < p {
      lo = mid
    } else {
      hi = mid
    }
    i = i + 1
  }
  0.5 * (lo + hi)
}

///|
/// 非中心 F 分布的生存函数反函数；端点返回 `+inf` / `0`。
/// 在 `[0, hi]` 上对 `sf(x) = p` 定长二分（80 次）。
pub fn noncentral_f_isf(
  p : Double,
  d1 : Double,
  d2 : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_f_check(d1, d2, lambda, "noncentral_f_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "noncentral_f_isf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 1.0 / 0.0
  }
  if p >= 1.0 {
    return 0.0
  }
  let mut hi = f_ppf(1.0 - p, d1, d2) + 1.0
  while noncentral_f_sf(hi, d1, d2, lambda) > p {
    hi = 2.0 * hi
  }
  let mut lo = 0.0
  let mut i = 0
  while i < 80 {
    let mid = 0.5 * (lo + hi)
    if noncentral_f_sf(mid, d1, d2, lambda) > p {
      lo = mid
    } else {
      hi = mid
    }
    i = i + 1
  }
  0.5 * (lo + hi)
}
