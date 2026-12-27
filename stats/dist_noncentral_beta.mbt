///|
/// 非中心 Beta 分布 Beta'(a, b, λ) 的密度与分布函数
/// （形状参数 `a > 0`、`b > 0`，非中心参数 `λ ≥ 0`），支撑 `(0, 1)`。
/// 覆盖 pdf / logpdf / cdf / logcdf / sf / logsf / ppf / isf 八个入口。
///
/// 结构：`X = U / (U + V)`，其中 `U ~ χ²(2a, λ)`、`V ~ χ²(2b)` 独立。
/// 取 `J ~ Poisson(λ/2)`，则 `U = χ²(2(a + J))`，条件于 `J = j` 有 `X | j ~ Beta(a + j, b)`。
/// 于是（`w_j = exp(-λ/2) (λ/2)^j / j!`）：
/// - `cdf(x) = Σ_j w_j · I_x(a + j, b)`
/// - `sf(x)  = Σ_j w_j · I_{1-x}(b, a + j)`（上尾直接加权，不做 `1 - cdf`）
/// - `pdf(x) = Σ_j w_j · f(x; a + j, b)`
///
/// 数值口径：
/// - 权重在对数域递推（`ln w_{j+1} = ln w_j + ln(λ/2) - ln(j + 1)`）后单项取 exp；
/// - 截断 `j ≤ ⌈λ/2 + 10√(λ/2 + 1) + 40⌉`（Poisson 尾低于 1e-30）；
/// - `λ = 0` 退化为 Beta(a, b)，三处混合求和各自单支返回 `beta_*`；
/// - 支撑外 `x ≤ 0`：`cdf = 0`、`sf = 1`、`pdf = 0`；`x ≥ 1`：`cdf = 1`、`sf = 0`；
/// - `ppf` / `isf` 无闭式：在固定区间 `[0, 1]` 上定长二分（80 次）。

///|
/// 参数校验：`a > 0`、`b > 0`、`λ ≥ 0`。
fn _noncentral_beta_check(
  a : Double,
  b : Double,
  lambda : Double,
  name : String,
) -> Unit raise {
  if !(a > 0.0) || !(b > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: a and b must be positive")
  }
  if !(lambda >= 0.0) {
    raise @core.OwlError::InvalidArgument(
      "\{name}: lambda must be non-negative",
    )
  }
}

///|
/// 混合权重的截断下标 `⌈λ/2 + 10√(λ/2 + 1) + 40⌉`。
fn _noncentral_beta_jmax(lambda : Double) -> Int32 {
  let half = 0.5 * lambda
  (half + 10.0 * @maths.sqrt(half + 1.0) + 40.0).ceil().to_int()
}

///|
/// `cdf` 的 Poisson 混合求和。
fn _noncentral_beta_cdf_mix(
  x : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  let half = 0.5 * lambda
  let lnhalf = @math.ln(half)
  let jmax = _noncentral_beta_jmax(lambda)
  let mut lnw = -half
  let mut acc = 0.0
  let mut j = 0
  while j <= jmax {
    let aj = a + j.to_double()
    acc = acc + @math.exp(lnw) * @maths.beta_inc(aj, b, x)
    j = j + 1
    lnw = lnw + lnhalf - @math.ln(j.to_double())
  }
  acc
}

///|
/// `sf` 的 Poisson 混合求和（上尾直接累加）。
fn _noncentral_beta_sf_mix(
  x : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  let half = 0.5 * lambda
  let lnhalf = @math.ln(half)
  let jmax = _noncentral_beta_jmax(lambda)
  let mut lnw = -half
  let mut acc = 0.0
  let mut j = 0
  while j <= jmax {
    let aj = a + j.to_double()
    acc = acc + @math.exp(lnw) * @maths.beta_inc(b, aj, 1.0 - x)
    j = j + 1
    lnw = lnw + lnhalf - @math.ln(j.to_double())
  }
  acc
}

///|
/// `pdf` 的 Poisson 混合求和。
fn _noncentral_beta_pdf_mix(
  x : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  let half = 0.5 * lambda
  let lnhalf = @math.ln(half)
  let jmax = _noncentral_beta_jmax(lambda)
  let mut lnw = -half
  let mut acc = 0.0
  let mut j = 0
  while j <= jmax {
    let aj = a + j.to_double()
    acc = acc + @math.exp(lnw) * beta_pdf(x, aj, b)
    j = j + 1
    lnw = lnw + lnhalf - @math.ln(j.to_double())
  }
  acc
}

///|
/// 非中心 Beta 分布的分布函数；`x ≤ 0` 时为 0、`x ≥ 1` 时为 1。
pub fn noncentral_beta_cdf(
  x : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_beta_check(a, b, lambda, "noncentral_beta_cdf")
  if x <= 0.0 {
    return 0.0
  }
  if x >= 1.0 {
    return 1.0
  }
  if lambda <= 0.0 {
    return beta_cdf(x, a, b)
  }
  _noncentral_beta_cdf_mix(x, a, b, lambda).max(0.0).min(1.0)
}

///|
/// 非中心 Beta 分布的对数分布函数；`x ≤ 0` 时为 `-inf`、`x ≥ 1` 时为 0。
pub fn noncentral_beta_logcdf(
  x : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  @math.ln(noncentral_beta_cdf(x, a, b, lambda))
}

///|
/// 非中心 Beta 分布的生存函数；`x ≤ 0` 时为 1、`x ≥ 1` 时为 0。
pub fn noncentral_beta_sf(
  x : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_beta_check(a, b, lambda, "noncentral_beta_sf")
  if x <= 0.0 {
    return 1.0
  }
  if x >= 1.0 {
    return 0.0
  }
  if lambda <= 0.0 {
    return beta_sf(x, a, b)
  }
  _noncentral_beta_sf_mix(x, a, b, lambda).max(0.0).min(1.0)
}

///|
/// 非中心 Beta 分布的对数上尾概率；`x ≤ 0` 时为 0、`x ≥ 1` 时为 `-inf`。
pub fn noncentral_beta_logsf(
  x : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  @math.ln(noncentral_beta_sf(x, a, b, lambda))
}

///|
/// 非中心 Beta 分布的密度函数；`x < 0` 或 `x > 1` 时为 0。
pub fn noncentral_beta_pdf(
  x : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_beta_check(a, b, lambda, "noncentral_beta_pdf")
  if x < 0.0 || x > 1.0 {
    return 0.0
  }
  if lambda <= 0.0 {
    return beta_pdf(x, a, b)
  }
  _noncentral_beta_pdf_mix(x, a, b, lambda).max(0.0)
}

///|
/// 非中心 Beta 分布的对数密度函数；区间外为 `-inf`。
pub fn noncentral_beta_logpdf(
  x : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  @math.ln(noncentral_beta_pdf(x, a, b, lambda))
}

///|
/// 非中心 Beta 分布的分位函数；`p` 必须落在 `[0, 1]`，端点返回 `0` / `1`。
/// 无闭式：在固定区间 `[0, 1]` 上对 `cdf(x) = p` 定长二分（80 次）。
pub fn noncentral_beta_ppf(
  p : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_beta_check(a, b, lambda, "noncentral_beta_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "noncentral_beta_ppf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 0.0
  }
  if p >= 1.0 {
    return 1.0
  }
  let mut lo = 0.0
  let mut hi = 1.0
  let mut i = 0
  while i < 80 {
    let mid = 0.5 * (lo + hi)
    if noncentral_beta_cdf(mid, a, b, lambda) < p {
      lo = mid
    } else {
      hi = mid
    }
    i = i + 1
  }
  0.5 * (lo + hi)
}

///|
/// 非中心 Beta 分布的生存函数反函数；端点返回 `1` / `0`。
/// 在固定区间 `[0, 1]` 上对 `sf(x) = p` 定长二分（80 次）。
pub fn noncentral_beta_isf(
  p : Double,
  a : Double,
  b : Double,
  lambda : Double,
) -> Double raise {
  _noncentral_beta_check(a, b, lambda, "noncentral_beta_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "noncentral_beta_isf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 1.0
  }
  if p >= 1.0 {
    return 0.0
  }
  let mut lo = 0.0
  let mut hi = 1.0
  let mut i = 0
  while i < 80 {
    let mid = 0.5 * (lo + hi)
    if noncentral_beta_sf(mid, a, b, lambda) > p {
      lo = mid
    } else {
      hi = mid
    }
    i = i + 1
  }
  0.5 * (lo + hi)
}
