///|
/// Beta-二项分布 BetaBin(n, a, b) 的离散概率与分布函数。
/// 参数：试验次数 n ≥ 0 的整数、形状参数 a > 0 与 b > 0。
///
/// 取值口径：支撑集 `{0, …, n}`，等价于成功概率 p ~ Beta(a, b) 的二项混合，
/// `pmf(k) = C(n,k)·B(k+a, n-k+b) / B(a, b)`。
/// - `logpmf` 用 `log_gamma` 组装组合数与 Beta 函数，大 n 不溢出；
/// - `cdf` / `sf` 在支撑集上直接求和，上尾从 n 往下加，不与 `cdf` 相减；
/// - `ppf` / `isf` 在整数 `[0, n]` 上二分；`ppf(0) = 0`、`ppf(1) = n`、`isf(0) = n`、`isf(1) = 0`。
///
/// 分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零。
/// `a = b = 1` 退化为离散均匀 `Binom(0, 1)` 的均值形式（测试中与离散均匀互校）。

///|
/// 参数校验：`n ≥ 0` 的整数、`a > 0`、`b > 0`。
fn _beta_binomial_check(
  n : Double,
  a : Double,
  b : Double,
  name : String,
) -> Unit raise {
  if n < 0.0 || n != n.floor() || !(a > 0.0) || !(b > 0.0) {
    raise @core.OwlError::InvalidArgument(
      "\{name}: requires integer n >= 0, a > 0 and b > 0",
    )
  }
}

///|
/// Beta-二项分布 BetaBin(n, a, b) 的对数概率质量函数；支撑集外或非整数点为 `-inf`。
pub fn beta_binomial_logpmf(
  k : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _beta_binomial_check(n, a, b, "beta_binomial_logpmf")
  if k < 0.0 || k > n || k != k.floor() {
    return -1.0 / 0.0
  }
  @maths.log_gamma(n + 1.0) -
  @maths.log_gamma(k + 1.0) -
  @maths.log_gamma(n - k + 1.0) +
  @maths.log_gamma(k + a) +
  @maths.log_gamma(n - k + b) -
  @maths.log_gamma(n + a + b) -
  (@maths.log_gamma(a) + @maths.log_gamma(b) - @maths.log_gamma(a + b))
}

///|
/// Beta-二项分布的概率质量函数。
pub fn beta_binomial_pmf(
  k : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _beta_binomial_check(n, a, b, "beta_binomial_pmf")
  @math.exp(beta_binomial_logpmf(k, n, a, b))
}

///|
/// Beta-二项分布的分布函数：从 0 求到 `floor(x)`。
pub fn beta_binomial_cdf(
  x : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _beta_binomial_check(n, a, b, "beta_binomial_cdf")
  if x < 0.0 {
    return 0.0
  }
  let k = x.floor()
  if k >= n {
    return 1.0
  }
  let mut acc = 0.0
  let mut j = 0.0
  while j <= k {
    acc += @math.exp(beta_binomial_logpmf(j, n, a, b))
    j += 1.0
  }
  acc
}

///|
/// Beta-二项分布的对数分布函数；`x < 0` 时返回 `-inf`。
pub fn beta_binomial_logcdf(
  x : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _beta_binomial_check(n, a, b, "beta_binomial_logcdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(beta_binomial_cdf(x, n, a, b))
}

///|
/// Beta-二项分布的上尾概率：从 n 往回求和到 `floor(x) + 1`，不与 `cdf` 相减。
pub fn beta_binomial_sf(
  x : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _beta_binomial_check(n, a, b, "beta_binomial_sf")
  if x < 0.0 {
    return 1.0
  }
  let k = x.floor()
  if k >= n {
    return 0.0
  }
  let mut acc = 0.0
  let mut j = n
  while j > k {
    acc += @math.exp(beta_binomial_logpmf(j, n, a, b))
    j -= 1.0
  }
  acc
}

///|
/// Beta-二项分布的对数上尾概率；`x < 0` 时返回 0，`x ≥ n` 时返回 `-inf`。
pub fn beta_binomial_logsf(
  x : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _beta_binomial_check(n, a, b, "beta_binomial_logsf")
  if x < 0.0 {
    return 0.0
  }
  @math.ln(beta_binomial_sf(x, n, a, b))
}

///|
/// Beta-二项分布的分位数函数：返回支撑集内最小的整数 k 使 `cdf(k) ≥ p`。
pub fn beta_binomial_ppf(
  p : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _beta_binomial_check(n, a, b, "beta_binomial_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "beta_binomial_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return n
  }
  let mut left = 0.0
  let mut right = n
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if beta_binomial_cdf(k, n, a, b) >= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}

///|
/// Beta-二项分布的生存函数反函数：返回支撑集内最小的整数 k 使 `sf(k) ≤ p`。
pub fn beta_binomial_isf(
  p : Double,
  n : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _beta_binomial_check(n, a, b, "beta_binomial_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "beta_binomial_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return n
  }
  if p == 1.0 {
    return 0.0
  }
  let mut left = 0.0
  let mut right = n
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if beta_binomial_sf(k, n, a, b) <= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}
