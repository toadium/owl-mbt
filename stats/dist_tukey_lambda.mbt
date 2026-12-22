///|
/// Tukey lambda 分布 Tukey(λ) 的密度与分布函数（λ 为任意实数），
/// 分位函数有闭式：`Q(q) = (q^λ - (1-q)^λ) / λ`（`λ ≠ 0`）、`Q(q) = ln(q / (1-q))`（`λ = 0`，即逻辑分布）。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 口径：
/// - `Q` 关于 `q = 1/2` 反对称，故 `isf(q) = -ppf(q)`、`sf(x) = cdf(-x)`，
///   两条尾部互为镜像、不做 `1 - cdf` 的相减；
/// - 支撑随 `λ` 变化：`λ > 0` 时支撑为 `[-1/λ, 1/λ]`（`|x|` 超出即密度 0、`cdf` 取端点值），
///   `λ ≤ 0` 时支撑为全体实数、两端按 `±inf` 处理；
/// - `cdf` 没有闭式，在 `q ∈ [0, 1]` 上对 `Q(q) = x` 定长二分（100 次，`q` 的绝对误差 ≈ 1e-30）；
/// - `pdf(x) = 1 / Q'(q)`（`q = cdf(x)`），`Q'(q) = q^(λ-1) + (1-q)^(λ-1)`（`λ ≠ 0`）、
///   `Q'(q) = 1/q + 1/(1-q)`（`λ = 0`）；支撑外的 `q` 取 0 或 1，密度按钳位取 0。
///
/// 六个不校验入参的入口（λ 无约束）不声明 `raise`，`ppf` / `isf` 保留 `q` 的范围校验。

///|
/// 分位函数 `Q(q)`（闭式）。
fn _tukey_quantile(q : Double, lambda : Double) -> Double {
  if lambda == 0.0 {
    return @math.ln(q / (1.0 - q))
  }
  (@maths.pow(q, lambda) - @maths.pow(1.0 - q, lambda)) / lambda
}

///|
/// `λ > 0` 时的支撑上界 `1 / λ`（`λ ≤ 0` 时返回 `+inf`）。
fn _tukey_upper(lambda : Double) -> Double {
  if lambda > 0.0 {
    1.0 / lambda
  } else {
    1.0 / 0.0
  }
}

///|
/// Tukey lambda 分布的分位函数（闭式）。`q` 必须落在 `[0, 1]`。
pub fn tukey_lambda_ppf(q : Double, lambda : Double) -> Double raise {
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "tukey_lambda_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return -_tukey_upper(lambda)
  }
  if q >= 1.0 {
    return _tukey_upper(lambda)
  }
  _tukey_quantile(q, lambda)
}

///|
/// Tukey lambda 分布的生存函数反函数：由反对称性 `isf(q) = -ppf(q)`。
pub fn tukey_lambda_isf(q : Double, lambda : Double) -> Double raise {
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "tukey_lambda_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return _tukey_upper(lambda)
  }
  if q >= 1.0 {
    return -_tukey_upper(lambda)
  }
  -_tukey_quantile(q, lambda)
}

///|
/// Tukey lambda 分布的分布函数：在 `q ∈ [0, 1]` 上对 `Q(q) = x` 定长二分。
pub fn tukey_lambda_cdf(x : Double, lambda : Double) -> Double {
  let bound = _tukey_upper(lambda)
  if x <= -bound {
    return 0.0
  }
  if x >= bound {
    return 1.0
  }
  let mut lo = 0.0
  let mut hi = 1.0
  let mut j = 0
  while j < 100 {
    let mid = 0.5 * (lo + hi)
    if _tukey_quantile(mid, lambda) < x {
      lo = mid
    } else {
      hi = mid
    }
    j = j + 1
  }
  0.5 * (lo + hi)
}

///|
/// Tukey lambda 分布的生存函数：由对称性 `sf(x) = cdf(-x)`。
pub fn tukey_lambda_sf(x : Double, lambda : Double) -> Double {
  tukey_lambda_cdf(-x, lambda)
}

///|
/// Tukey lambda 分布的密度函数 `1 / Q'(q)`；支撑外与端点按钳位取 0。
pub fn tukey_lambda_pdf(x : Double, lambda : Double) -> Double {
  let q = tukey_lambda_cdf(x, lambda)
  if q <= 0.0 || q >= 1.0 {
    return 0.0
  }
  if lambda == 0.0 {
    return 1.0 / (1.0 / q + 1.0 / (1.0 - q))
  }
  let slope = @maths.pow(q, lambda - 1.0) + @maths.pow(1.0 - q, lambda - 1.0)
  1.0 / slope
}

///|
/// Tukey lambda 分布的对数密度函数；支撑外为 `-inf`。
pub fn tukey_lambda_logpdf(x : Double, lambda : Double) -> Double {
  @math.ln(tukey_lambda_pdf(x, lambda))
}

///|
/// Tukey lambda 分布的对数分布函数；支撑左端外为 `-inf`。
pub fn tukey_lambda_logcdf(x : Double, lambda : Double) -> Double {
  @math.ln(tukey_lambda_cdf(x, lambda))
}

///|
/// Tukey lambda 分布的对数上尾概率；支撑右端外为 `-inf`。
pub fn tukey_lambda_logsf(x : Double, lambda : Double) -> Double {
  @math.ln(tukey_lambda_sf(x, lambda))
}
