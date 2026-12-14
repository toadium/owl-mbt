///|
/// 超几何分布 Hypergeom(N, K, n) 的离散概率与分布函数。
/// 参数：总体量 N、总体中的成功数 K ∈ [0, N]、抽样数 n ∈ [0, N]，三者为整数。
///
/// 取值口径：k 取"n 次抽样中的成功数"，支撑集 `[lo, hi]`，
/// `lo = max(0, n - (N - K))`、`hi = min(n, K)`。
/// - `pmf(k) = C(K,k)·C(N-K,n-k)/C(N,n)`，用 `log_gamma` 求组合数，大 N 不溢出；
/// - 该分布没有初等闭式的分布函数，`cdf` / `sf` 在支撑集上直接求和，两条尾各自起算；
/// - `ppf` / `isf` 在整数支撑集上二分，`ppf(0) = lo`、`ppf(1) = hi`、`isf(0) = hi`、`isf(1) = lo`。
///
/// 分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零。

///|
/// 参数校验：`N ≥ 0`、`0 ≤ K ≤ N`、`0 ≤ n ≤ N`，三者均为整数。
fn _hypergeometric_check(
  n_pop : Double,
  k_succ : Double,
  n_draw : Double,
  name : String,
) -> Unit raise {
  if n_pop < 0.0 ||
    n_pop != n_pop.floor() ||
    k_succ < 0.0 ||
    k_succ > n_pop ||
    k_succ != k_succ.floor() ||
    n_draw < 0.0 ||
    n_draw > n_pop ||
    n_draw != n_draw.floor() {
    raise @core.OwlError::InvalidArgument(
      "\{name}: requires integer N >= 0, 0 <= K <= N and 0 <= n <= N",
    )
  }
}

///|
/// 超几何分布支撑集下界 `max(0, n - (N - K))`。
fn _hyper_lo(n_pop : Double, k_succ : Double, n_draw : Double) -> Double {
  let v = n_draw - (n_pop - k_succ)
  if v > 0.0 {
    v
  } else {
    0.0
  }
}

///|
/// 超几何分布支撑集上界 `min(n, K)`。
fn _hyper_hi(k_succ : Double, n_draw : Double) -> Double {
  if n_draw < k_succ {
    n_draw
  } else {
    k_succ
  }
}

///|
/// 超几何分布 Hypergeom(N, K, n) 的对数概率质量函数；支撑集外或非整数点为 `-inf`。
pub fn hypergeometric_logpmf(
  k : Double,
  n_pop : Double,
  k_succ : Double,
  n_draw : Double,
) -> Double raise {
  _hypergeometric_check(n_pop, k_succ, n_draw, "hypergeometric_logpmf")
  let lo = _hyper_lo(n_pop, k_succ, n_draw)
  let hi = _hyper_hi(k_succ, n_draw)
  if k < lo || k > hi || k != k.floor() {
    return -1.0 / 0.0
  }
  @maths.log_gamma(k_succ + 1.0) -
  @maths.log_gamma(k + 1.0) -
  @maths.log_gamma(k_succ - k + 1.0) +
  @maths.log_gamma(n_pop - k_succ + 1.0) -
  @maths.log_gamma(n_draw - k + 1.0) -
  @maths.log_gamma(n_pop - k_succ - n_draw + k + 1.0) -
  (
    @maths.log_gamma(n_pop + 1.0) -
    @maths.log_gamma(n_draw + 1.0) -
    @maths.log_gamma(n_pop - n_draw + 1.0)
  )
}

///|
/// 超几何分布的概率质量函数。
pub fn hypergeometric_pmf(
  k : Double,
  n_pop : Double,
  k_succ : Double,
  n_draw : Double,
) -> Double raise {
  _hypergeometric_check(n_pop, k_succ, n_draw, "hypergeometric_pmf")
  @math.exp(hypergeometric_logpmf(k, n_pop, k_succ, n_draw))
}

///|
/// 超几何分布的分布函数：在支撑集上从下界求到 `floor(x)`。
pub fn hypergeometric_cdf(
  x : Double,
  n_pop : Double,
  k_succ : Double,
  n_draw : Double,
) -> Double raise {
  _hypergeometric_check(n_pop, k_succ, n_draw, "hypergeometric_cdf")
  let lo = _hyper_lo(n_pop, k_succ, n_draw)
  let hi = _hyper_hi(k_succ, n_draw)
  if x < lo {
    return 0.0
  }
  let k = x.floor()
  if k >= hi {
    return 1.0
  }
  let mut acc = 0.0
  let mut j = lo
  while j <= k {
    acc += @math.exp(hypergeometric_logpmf(j, n_pop, k_succ, n_draw))
    j += 1.0
  }
  acc
}

///|
/// 超几何分布的对数分布函数；`x < lo` 时返回 `-inf`。
pub fn hypergeometric_logcdf(
  x : Double,
  n_pop : Double,
  k_succ : Double,
  n_draw : Double,
) -> Double raise {
  _hypergeometric_check(n_pop, k_succ, n_draw, "hypergeometric_logcdf")
  if x < _hyper_lo(n_pop, k_succ, n_draw) {
    return -1.0 / 0.0
  }
  @math.ln(hypergeometric_cdf(x, n_pop, k_succ, n_draw))
}

///|
/// 超几何分布的上尾概率：在支撑集上从上界往回求和，不与 `cdf` 相减。
pub fn hypergeometric_sf(
  x : Double,
  n_pop : Double,
  k_succ : Double,
  n_draw : Double,
) -> Double raise {
  _hypergeometric_check(n_pop, k_succ, n_draw, "hypergeometric_sf")
  let lo = _hyper_lo(n_pop, k_succ, n_draw)
  let hi = _hyper_hi(k_succ, n_draw)
  if x < lo {
    return 1.0
  }
  let k = x.floor()
  if k >= hi {
    return 0.0
  }
  let mut acc = 0.0
  let mut j = hi
  while j > k {
    acc += @math.exp(hypergeometric_logpmf(j, n_pop, k_succ, n_draw))
    j -= 1.0
  }
  acc
}

///|
/// 超几何分布的对数上尾概率；`x < lo` 时返回 0。
pub fn hypergeometric_logsf(
  x : Double,
  n_pop : Double,
  k_succ : Double,
  n_draw : Double,
) -> Double raise {
  _hypergeometric_check(n_pop, k_succ, n_draw, "hypergeometric_logsf")
  if x < _hyper_lo(n_pop, k_succ, n_draw) {
    return 0.0
  }
  @math.ln(hypergeometric_sf(x, n_pop, k_succ, n_draw))
}

///|
/// 超几何分布的分位数函数：返回支撑集内最小的整数 k 使 `cdf(k) ≥ p`。
pub fn hypergeometric_ppf(
  p : Double,
  n_pop : Double,
  k_succ : Double,
  n_draw : Double,
) -> Double raise {
  _hypergeometric_check(n_pop, k_succ, n_draw, "hypergeometric_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "hypergeometric_ppf: p must be inside [0, 1]",
    )
  }
  let lo = _hyper_lo(n_pop, k_succ, n_draw)
  let hi = _hyper_hi(k_succ, n_draw)
  if p == 0.0 {
    return lo
  }
  if p == 1.0 {
    return hi
  }
  let mut left = lo
  let mut right = hi
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if hypergeometric_cdf(k, n_pop, k_succ, n_draw) >= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}

///|
/// 超几何分布的生存函数反函数：返回支撑集内最小的整数 k 使 `sf(k) ≤ p`。
pub fn hypergeometric_isf(
  p : Double,
  n_pop : Double,
  k_succ : Double,
  n_draw : Double,
) -> Double raise {
  _hypergeometric_check(n_pop, k_succ, n_draw, "hypergeometric_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "hypergeometric_isf: p must be inside [0, 1]",
    )
  }
  let lo = _hyper_lo(n_pop, k_succ, n_draw)
  let hi = _hyper_hi(k_succ, n_draw)
  if p == 0.0 {
    return hi
  }
  if p == 1.0 {
    return lo
  }
  let mut left = lo
  let mut right = hi
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if hypergeometric_sf(k, n_pop, k_succ, n_draw) <= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}
