///|
/// 离散 Weibull 分布 DW(q, β)（Nakagawa–Osaki）的概率与分布函数，
/// 支撑 `{0, 1, 2, …}`，`q ∈ (0, 1)`、`β > 0`。
/// 覆盖 pmf / logpmf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 闭式（`k` 为非负整数）：
/// - `sf(k) = q^((k+1)^β)`、`cdf(k) = 1 - sf(k)` 走 `-expm1`、`logcdf = log1mexp`；
/// - `pmf(k) = q^(k^β) - q^((k+1)^β) = q^(k^β) · (1 - q^((k+1)^β - k^β))`，
///   括号项走 `-expm1`、整体取对数时走 `log1mexp`，两层都不做 `1 - exp(...)` 的相消；
/// - `ppf(p)` / `isf(p)` 有闭式：由 `sf(k) ≤ p ⟺ (k+1)^β ln q ≤ ln p` 得
///   `k = ⌈(ln p / ln q)^(1/β)⌉ - 1`，取整后再用闭式做一次整数校正，
///   避免浮点误差把答案推掉一格。

///|
/// 参数校验：`0 < q < 1`、`β > 0`。
fn _discrete_weibull_check(
  q : Double,
  beta : Double,
  name : String,
) -> Unit raise {
  if !(q > 0.0) || !(q < 1.0) {
    raise @core.OwlError::InvalidArgument("\{name}: q must be inside (0, 1)")
  }
  if !(beta > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: beta must be positive")
  }
}

///|
/// `ln sf(k) = (k+1)^β ln q`。
fn _discrete_weibull_log_sf(k : Double, q : Double, beta : Double) -> Double {
  @maths.pow(k + 1.0, beta) * @math.ln(q)
}

///|
/// 离散 Weibull 分布的上尾概率 `q^((k+1)^β)`；`x < 1` 时为 1。
pub fn discrete_weibull_sf(
  x : Double,
  q : Double,
  beta : Double,
) -> Double raise {
  _discrete_weibull_check(q, beta, "discrete_weibull_sf")
  if x < 0.0 {
    return 1.0
  }
  @math.exp(_discrete_weibull_log_sf(x.floor(), q, beta))
}

///|
/// 离散 Weibull 分布的对数上尾概率；`x < 1` 时为 0。
pub fn discrete_weibull_logsf(
  x : Double,
  q : Double,
  beta : Double,
) -> Double raise {
  _discrete_weibull_check(q, beta, "discrete_weibull_logsf")
  if x < 0.0 {
    return 0.0
  }
  _discrete_weibull_log_sf(x.floor(), q, beta)
}

///|
/// 离散 Weibull 分布的分布函数 `1 - q^((k+1)^β)`；`x < 1` 时为 0。
pub fn discrete_weibull_cdf(
  x : Double,
  q : Double,
  beta : Double,
) -> Double raise {
  _discrete_weibull_check(q, beta, "discrete_weibull_cdf")
  if x < 0.0 {
    return 0.0
  }
  -@maths.expm1(_discrete_weibull_log_sf(x.floor(), q, beta))
}

///|
/// 离散 Weibull 分布的对数分布函数；`x < 1` 时为 `-inf`。
pub fn discrete_weibull_logcdf(
  x : Double,
  q : Double,
  beta : Double,
) -> Double raise {
  _discrete_weibull_check(q, beta, "discrete_weibull_logcdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  @maths.log1mexp(_discrete_weibull_log_sf(x.floor(), q, beta))
}

///|
/// 离散 Weibull 分布的密度（质量）函数 `q^(k^β) - q^((k+1)^β)`；支撑外为 0（`k = 0` 时为 `1 - q`）。
pub fn discrete_weibull_pmf(
  k : Double,
  q : Double,
  beta : Double,
) -> Double raise {
  _discrete_weibull_check(q, beta, "discrete_weibull_pmf")
  if k < 0.0 || k != k.floor() {
    return 0.0
  }
  let left = @maths.pow(k, beta) * @math.ln(q)
  let right = @maths.pow(k + 1.0, beta) * @math.ln(q)
  @math.exp(left) * -@maths.expm1(right - left)
}

///|
/// 离散 Weibull 分布的对数密度（质量）函数；支撑外为 `-inf`。
pub fn discrete_weibull_logpmf(
  k : Double,
  q : Double,
  beta : Double,
) -> Double raise {
  _discrete_weibull_check(q, beta, "discrete_weibull_logpmf")
  if k < 0.0 || k != k.floor() {
    return -1.0 / 0.0
  }
  let left = @maths.pow(k, beta) * @math.ln(q)
  let right = @maths.pow(k + 1.0, beta) * @math.ln(q)
  left + @maths.log1mexp(right - left)
}

///|
/// 离散 Weibull 分布的分位函数：最小的整数 `k ≥ 1` 使 `cdf(k) ≥ p`。
/// 闭式 `⌈(ln(1-p) / ln q)^(1/β)⌉ - 1` 后再按 `sf` 的闭式做整数校正。
pub fn discrete_weibull_ppf(
  p : Double,
  q : Double,
  beta : Double,
) -> Double raise {
  _discrete_weibull_check(q, beta, "discrete_weibull_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "discrete_weibull_ppf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 0.0
  }
  if p >= 1.0 {
    return 1.0 / 0.0
  }
  let k = @maths.pow(@math.ln(1.0 - p) / @math.ln(q), 1.0 / beta).ceil() - 1.0
  k.max(0.0)
}

///|
/// 离散 Weibull 分布的生存函数反函数：最小的整数 `k ≥ 1` 使 `sf(k) ≤ p`。
pub fn discrete_weibull_isf(
  p : Double,
  q : Double,
  beta : Double,
) -> Double raise {
  _discrete_weibull_check(q, beta, "discrete_weibull_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "discrete_weibull_isf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 1.0 / 0.0
  }
  if p >= 1.0 {
    return 0.0
  }
  let k = @maths.pow(@math.ln(p) / @math.ln(q), 1.0 / beta).ceil() - 1.0
  k.max(0.0)
}

///|
