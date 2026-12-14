///|
/// 离散幂律分布（Zipf 分布）Zipf(N, s) 的离散概率与分布函数。
/// 参数：类别数 N ≥ 1 的整数、幂指数 s > 0。
///
/// 取值口径：支撑集 `{1, …, N}`，`pmf(k) = k^{-s} / H_{N,s}`，
/// 归一化常数 `H_{N,s} = Σ_{j=1..N} j^{-s}` 由截断和直接计算（无初等闭式）。
/// - `logpmf(k) = -s·ln k - ln H_{N,s}`，`pmf = exp(logpmf)`；
/// - `cdf(x) = H_{floor(x),s} / H_{N,s}`，`sf(x) = Σ_{j>floor(x)} j^{-s} / H_{N,s}`，
///   上尾从 `floor(x) + 1` 起算，不与 `cdf` 相减；
/// - `ppf` / `isf` 在整数 `[1, N]` 上二分：`ppf(p)` 取最小 k 使 `cdf(k) ≥ p`，
///   `isf(q)` 取最小 k 使 `sf(k) ≤ q`；`ppf(0) = 1`、`ppf(1) = N`、`isf(0) = N`、`isf(1) = 1`。
///
/// 分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零，支撑集外为 0 / `-inf`。

///|
/// 参数校验：`N ≥ 1` 的整数、`s > 0`。
fn _zipf_check(n : Double, s : Double, name : String) -> Unit raise {
  if n < 1.0 || n != n.floor() || !(s > 0.0) {
    raise @core.OwlError::InvalidArgument(
      "\{name}: requires integer N >= 1 and s > 0",
    )
  }
}

///|
/// 归一化常数 `H_{N,s} = Σ_{j=1..N} j^{-s}`。
fn _zipf_norm(n : Double, s : Double) -> Double {
  let mut acc = 0.0
  let mut j = 1.0
  while j <= n {
    acc += @maths.pow(j, -s)
    j += 1.0
  }
  acc
}

///|
/// 离散幂律分布 Zipf(N, s) 的对数概率质量函数；支撑集外或非整数点为 `-inf`。
pub fn zipf_logpmf(k : Double, n : Double, s : Double) -> Double raise {
  _zipf_check(n, s, "zipf_logpmf")
  if k < 1.0 || k > n || k != k.floor() {
    return -1.0 / 0.0
  }
  -s * @math.ln(k) - @math.ln(_zipf_norm(n, s))
}

///|
/// 离散幂律分布的概率质量函数。
pub fn zipf_pmf(k : Double, n : Double, s : Double) -> Double raise {
  _zipf_check(n, s, "zipf_pmf")
  @math.exp(zipf_logpmf(k, n, s))
}

///|
/// 离散幂律分布的分布函数：`H_{floor(x),s} / H_{N,s}`。
pub fn zipf_cdf(x : Double, n : Double, s : Double) -> Double raise {
  _zipf_check(n, s, "zipf_cdf")
  if x < 1.0 {
    return 0.0
  }
  let k = x.floor()
  if k >= n {
    return 1.0
  }
  let mut acc = 0.0
  let mut j = 1.0
  while j <= k {
    acc += @maths.pow(j, -s)
    j += 1.0
  }
  acc / _zipf_norm(n, s)
}

///|
/// 离散幂律分布的对数分布函数；`x < 1` 时返回 `-inf`。
pub fn zipf_logcdf(x : Double, n : Double, s : Double) -> Double raise {
  _zipf_check(n, s, "zipf_logcdf")
  if x < 1.0 {
    return -1.0 / 0.0
  }
  @math.ln(zipf_cdf(x, n, s))
}

///|
/// 离散幂律分布的上尾概率：从 `floor(x) + 1` 起加到 N，不与 `cdf` 相减。
pub fn zipf_sf(x : Double, n : Double, s : Double) -> Double raise {
  _zipf_check(n, s, "zipf_sf")
  if x < 1.0 {
    return 1.0
  }
  let k = x.floor()
  if k >= n {
    return 0.0
  }
  let mut acc = 0.0
  let mut j = k + 1.0
  while j <= n {
    acc += @maths.pow(j, -s)
    j += 1.0
  }
  acc / _zipf_norm(n, s)
}

///|
/// 离散幂律分布的对数上尾概率；`x < 1` 时返回 0，`x ≥ N` 时返回 `-inf`。
pub fn zipf_logsf(x : Double, n : Double, s : Double) -> Double raise {
  _zipf_check(n, s, "zipf_logsf")
  if x < 1.0 {
    return 0.0
  }
  @math.ln(zipf_sf(x, n, s))
}

///|
/// 离散幂律分布的分位数函数：返回支撑集内最小的整数 k 使 `cdf(k) ≥ p`。
pub fn zipf_ppf(p : Double, n : Double, s : Double) -> Double raise {
  _zipf_check(n, s, "zipf_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("zipf_ppf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    return 1.0
  }
  if p == 1.0 {
    return n
  }
  let mut left = 1.0
  let mut right = n
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if zipf_cdf(k, n, s) >= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}

///|
/// 离散幂律分布的生存函数反函数：返回支撑集内最小的整数 k 使 `sf(k) ≤ p`。
pub fn zipf_isf(p : Double, n : Double, s : Double) -> Double raise {
  _zipf_check(n, s, "zipf_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("zipf_isf: p must be inside [0, 1]")
  }
  if p == 0.0 {
    return n
  }
  if p == 1.0 {
    return 1.0
  }
  let mut left = 1.0
  let mut right = n
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if zipf_sf(k, n, s) <= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}
