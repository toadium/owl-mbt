///|
/// 二项分布 Binomial(n, p) 的离散概率与分布函数（试验次数 n ≥ 0 的整数、成功概率 p ∈ [0, 1]）。
/// - `cdf(k) = I_{1-p}(n-k, k+1)`、`sf(k) = I_p(k+1, n-k)`，直接落在不完全 Beta 上，两条尾各自直算；
/// - `pmf` / `logpmf` 走对数形式，组合数用 `log_gamma` 组装；
/// - `ppf` / `isf` 在整数 `[0, n]` 上二分：ppf 取最小 k 使 `cdf(k) ≥ p`，isf 取最小 k 使 `sf(k) ≤ p`。
///
/// 取值口径：分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零。
/// `p = 0` 时质量全部落在 0，`p = 1` 时全部落在 n。

///|
/// 参数校验：`n ≥ 0` 的整数、`0 ≤ p ≤ 1`。
fn _binomial_check(n : Double, p : Double, name : String) -> Unit raise {
  if n < 0.0 || n != n.floor() || p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "\{name}: requires integer n >= 0 and p in [0, 1]",
    )
  }
}

///|
/// 二项分布 Binomial(n, p) 的对数概率质量函数。
pub fn binomial_logpmf(k : Double, n : Double, p : Double) -> Double raise {
  _binomial_check(n, p, "binomial_logpmf")
  if k < 0.0 || k > n || k != k.floor() {
    return -1.0 / 0.0
  }
  if p == 0.0 {
    if k == 0.0 {
      return 0.0
    }
    return -1.0 / 0.0
  }
  if p == 1.0 {
    if k == n {
      return 0.0
    }
    return -1.0 / 0.0
  }
  @maths.log_gamma(n + 1.0) -
  @maths.log_gamma(k + 1.0) -
  @maths.log_gamma(n - k + 1.0) +
  k * @math.ln(p) +
  (n - k) * @math.ln(1.0 - p)
}

///|
/// 二项分布 Binomial(n, p) 的概率质量函数。
pub fn binomial_pmf(k : Double, n : Double, p : Double) -> Double raise {
  _binomial_check(n, p, "binomial_pmf")
  @math.exp(binomial_logpmf(k, n, p))
}

///|
/// 二项分布的分布函数 `I_{1-p}(n-k, k+1)`，按 `floor(x)` 取整。
pub fn binomial_cdf(x : Double, n : Double, p : Double) -> Double raise {
  _binomial_check(n, p, "binomial_cdf")
  if x < 0.0 {
    return 0.0
  }
  let k = x.floor()
  if k >= n {
    return 1.0
  }
  @maths.beta_inc(n - k, k + 1.0, 1.0 - p)
}

///|
/// 二项分布的对数分布函数；`x < 0` 时返回 `-inf`。
pub fn binomial_logcdf(x : Double, n : Double, p : Double) -> Double raise {
  _binomial_check(n, p, "binomial_logcdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(binomial_cdf(x, n, p))
}

///|
/// 二项分布的上尾概率 `I_p(k+1, n-k)`，不与 `cdf` 相减。
pub fn binomial_sf(x : Double, n : Double, p : Double) -> Double raise {
  _binomial_check(n, p, "binomial_sf")
  if x < 0.0 {
    return 1.0
  }
  let k = x.floor()
  if k >= n {
    return 0.0
  }
  @maths.beta_inc(k + 1.0, n - k, p)
}

///|
/// 二项分布的对数上尾概率；`x < 0` 时返回 0。
pub fn binomial_logsf(x : Double, n : Double, p : Double) -> Double raise {
  _binomial_check(n, p, "binomial_logsf")
  if x < 0.0 {
    return 0.0
  }
  @math.ln(binomial_sf(x, n, p))
}

///|
/// 二项分布的分位数函数：返回最小的整数 k 使 `cdf(k) ≥ p`；`p = 1` 返回 n。
pub fn binomial_ppf(p : Double, n : Double, p_param : Double) -> Double raise {
  _binomial_check(n, p_param, "binomial_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "binomial_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return n
  }
  let mut lo = 0.0
  let mut hi = n
  let mut cnt = 0
  while lo < hi && cnt < 200 {
    let k = ((lo + hi) * 0.5).floor()
    if binomial_cdf(k, n, p_param) >= p {
      hi = k
    } else {
      lo = k + 1.0
    }
    cnt += 1
  }
  lo
}

///|
/// 二项分布的生存函数反函数：返回最小的整数 k 使 `sf(k) ≤ p`；`p = 0` 返回 n。
pub fn binomial_isf(p : Double, n : Double, p_param : Double) -> Double raise {
  _binomial_check(n, p_param, "binomial_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "binomial_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return n
  }
  if p == 1.0 {
    return 0.0
  }
  let mut lo = 0.0
  let mut hi = n
  let mut cnt = 0
  while lo < hi && cnt < 200 {
    let k = ((lo + hi) * 0.5).floor()
    if binomial_sf(k, n, p_param) <= p {
      hi = k
    } else {
      lo = k + 1.0
    }
    cnt += 1
  }
  lo
}
