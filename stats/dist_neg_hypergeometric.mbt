///|
/// 负超几何分布 NHGeom(N, K, r) 的离散概率与分布函数。
/// 参数：总体量 N ≥ 1 的整数、总体中的成功数 K ∈ [1, N]、停止所需的成功数 r ∈ [1, K]，三者为整数。
///
/// 取值口径：不放回抽样直到出现第 r 个成功，`X` 记此前观察到的失败数，
/// 支撑集 `{0, …, N − K}`（失败总数）。
/// - `pmf(k) = C(k+r−1, k)·C(N−r−k, K−r) / C(N, K)`，组合数用 `log_gamma` 求，大 N 不溢出；
/// - 没有初等闭式的分布函数，`cdf` / `sf` 在支撑集上直接求和，两条尾各自起算；
/// - `ppf` / `isf` 在整数 `[0, N − K]` 上二分。
///
/// 分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零。
/// 与 0.5.8 的 Beta-二项是同一族的两侧：负超几何是有限总体、不放回的版本。

///|
/// 参数校验：`N ≥ 1` 的整数、`1 ≤ r ≤ K ≤ N` 且三者均为整数。
fn _neg_hyper_check(
  n_pop : Double,
  k_succ : Double,
  r_stop : Double,
  name : String,
) -> Unit raise {
  if n_pop < 1.0 ||
    n_pop != n_pop.floor() ||
    k_succ < 1.0 ||
    k_succ > n_pop ||
    k_succ != k_succ.floor() ||
    r_stop < 1.0 ||
    r_stop > k_succ ||
    r_stop != r_stop.floor() {
    raise @core.OwlError::InvalidArgument(
      "\{name}: requires integer N >= 1 and 1 <= r <= K <= N",
    )
  }
}

///|
/// 负超几何分布 NHGeom(N, K, r) 的对数概率质量函数；支撑集外或非整数点为 `-inf`。
pub fn neg_hypergeometric_logpmf(
  k : Double,
  n_pop : Double,
  k_succ : Double,
  r_stop : Double,
) -> Double raise {
  _neg_hyper_check(n_pop, k_succ, r_stop, "neg_hypergeometric_logpmf")
  let hi = n_pop - k_succ
  if k < 0.0 || k > hi || k != k.floor() {
    return -1.0 / 0.0
  }
  @maths.log_gamma(k + r_stop) -
  @maths.log_gamma(k + 1.0) -
  @maths.log_gamma(r_stop) +
  @maths.log_gamma(n_pop - r_stop - k + 1.0) -
  @maths.log_gamma(k_succ - r_stop + 1.0) -
  @maths.log_gamma(n_pop - k_succ - k + 1.0) -
  (
    @maths.log_gamma(n_pop + 1.0) -
    @maths.log_gamma(k_succ + 1.0) -
    @maths.log_gamma(n_pop - k_succ + 1.0)
  )
}

///|
/// 负超几何分布的概率质量函数。
pub fn neg_hypergeometric_pmf(
  k : Double,
  n_pop : Double,
  k_succ : Double,
  r_stop : Double,
) -> Double raise {
  _neg_hyper_check(n_pop, k_succ, r_stop, "neg_hypergeometric_pmf")
  @math.exp(neg_hypergeometric_logpmf(k, n_pop, k_succ, r_stop))
}

///|
/// 负超几何分布的分布函数：从 0 求到 `floor(x)`。
pub fn neg_hypergeometric_cdf(
  x : Double,
  n_pop : Double,
  k_succ : Double,
  r_stop : Double,
) -> Double raise {
  _neg_hyper_check(n_pop, k_succ, r_stop, "neg_hypergeometric_cdf")
  if x < 0.0 {
    return 0.0
  }
  let hi = n_pop - k_succ
  let k = x.floor()
  if k >= hi {
    return 1.0
  }
  let mut acc = 0.0
  let mut j = 0.0
  while j <= k {
    acc += @math.exp(neg_hypergeometric_logpmf(j, n_pop, k_succ, r_stop))
    j += 1.0
  }
  acc
}

///|
/// 负超几何分布的对数分布函数；`x < 0` 时返回 `-inf`。
pub fn neg_hypergeometric_logcdf(
  x : Double,
  n_pop : Double,
  k_succ : Double,
  r_stop : Double,
) -> Double raise {
  _neg_hyper_check(n_pop, k_succ, r_stop, "neg_hypergeometric_logcdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(neg_hypergeometric_cdf(x, n_pop, k_succ, r_stop))
}

///|
/// 负超几何分布的上尾概率：从 `N − K` 往回求和到 `floor(x) + 1`。
pub fn neg_hypergeometric_sf(
  x : Double,
  n_pop : Double,
  k_succ : Double,
  r_stop : Double,
) -> Double raise {
  _neg_hyper_check(n_pop, k_succ, r_stop, "neg_hypergeometric_sf")
  if x < 0.0 {
    return 1.0
  }
  let hi = n_pop - k_succ
  let k = x.floor()
  if k >= hi {
    return 0.0
  }
  let mut acc = 0.0
  let mut j = hi
  while j > k {
    acc += @math.exp(neg_hypergeometric_logpmf(j, n_pop, k_succ, r_stop))
    j -= 1.0
  }
  acc
}

///|
/// 负超几何分布的对数上尾概率；`x < 0` 时返回 0。
pub fn neg_hypergeometric_logsf(
  x : Double,
  n_pop : Double,
  k_succ : Double,
  r_stop : Double,
) -> Double raise {
  _neg_hyper_check(n_pop, k_succ, r_stop, "neg_hypergeometric_logsf")
  if x < 0.0 {
    return 0.0
  }
  @math.ln(neg_hypergeometric_sf(x, n_pop, k_succ, r_stop))
}

///|
/// 负超几何分布的分位数函数：返回最小的整数 k 使 `cdf(k) ≥ p`。
pub fn neg_hypergeometric_ppf(
  p : Double,
  n_pop : Double,
  k_succ : Double,
  r_stop : Double,
) -> Double raise {
  _neg_hyper_check(n_pop, k_succ, r_stop, "neg_hypergeometric_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "neg_hypergeometric_ppf: p must be inside [0, 1]",
    )
  }
  let hi = n_pop - k_succ
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return hi
  }
  let mut left = 0.0
  let mut right = hi
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if neg_hypergeometric_cdf(k, n_pop, k_succ, r_stop) >= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}

///|
/// 负超几何分布的生存函数反函数：返回最小的整数 k 使 `sf(k) ≤ p`。
pub fn neg_hypergeometric_isf(
  p : Double,
  n_pop : Double,
  k_succ : Double,
  r_stop : Double,
) -> Double raise {
  _neg_hyper_check(n_pop, k_succ, r_stop, "neg_hypergeometric_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "neg_hypergeometric_isf: p must be inside [0, 1]",
    )
  }
  let hi = n_pop - k_succ
  if p == 0.0 {
    return hi
  }
  if p == 1.0 {
    return 0.0
  }
  let mut left = 0.0
  let mut right = hi
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if neg_hypergeometric_sf(k, n_pop, k_succ, r_stop) <= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}
