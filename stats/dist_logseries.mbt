///|
/// 对数级数分布 LogSeries(p) 的离散概率与分布函数（Fisher 的对数级数，生态学与
/// 物种丰度模型的经典分布）：参数 `0 < p < 1`、支撑集 `{1, 2, 3, …}`（无穷）。
/// 覆盖 pmf / logpmf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 口径：
/// - `pmf(k) = -p^k / (k ln(1 - p))`，`logpmf(k) = k ln p - ln k - ln(-ln(1 - p))`；
///   `ln(1 - p)` 一律走 `log1p(-p)`，`p → 0` 时归一化常数不失精度；
/// - `cdf(x) = Σ_{j=1..floor(x)} p^j / j / (-ln(1 - p))`，部分和按 `p^j / j` 的
///   递推比 `p·j/(j+1)` 累加，逐项不做幂运算；
/// - `sf(x)` 从 `floor(x) + 1` 起直接累加上尾（相对精度 1e-17 截断），
///   不写 `1 - cdf`：右尾接近 1 时不与 1 相消；
/// - 部分和在累计到归一化常数（不足 1 ulp）后提前收束，故 `cdf` / `sf` 的代价是
///   `O(min(k, 收敛长度))` 而非 `O(k)`；
/// - `ppf(q)` 是最小的整数 `k` 使 `cdf(k) ≥ q`，`isf(q)` 是最小的整数 `k` 使
///   `sf(k) ≤ q`；端点 `ppf(0) = 1`、`ppf(1) = +inf`、`isf(0) = +inf`、`isf(1) = 1`；
///   支撑无穷，`isf` 先倍增上界再在整数上二分，每次评估用同一份上尾函数。

///|
/// 参数校验：`0 < p < 1`。
fn _logseries_check(p : Double, name : String) -> Unit raise {
  if !(p > 0.0) || !(p < 1.0) {
    raise @core.OwlError::InvalidArgument("\{name}: p must be inside (0, 1)")
  }
}

///|
/// 归一化常数 `-ln(1 - p)`（即 `Σ_{j>=1} p^j / j`）。
fn _logseries_norm(p : Double) -> Double {
  -@maths.log1p(-p)
}

///|
/// 部分和 `Σ_{j=1..k} p^j / j`；累计到归一化常数后提前收束。
fn _logseries_partial(p : Double, k : Double) -> Double {
  let cap = _logseries_norm(p) * 0.9999999999999999
  let mut acc = 0.0
  let mut term = p
  let mut j = 1.0
  while j <= k && acc < cap {
    acc += term
    j += 1.0
    term = term * p * (j - 1.0) / j
  }
  acc
}

///|
/// 上尾和 `Σ_{j>k} p^j / j`：先推进到 `k + 1`，再按相对精度 1e-17 累加到收敛。
fn _logseries_tail(p : Double, k : Double) -> Double {
  let mut j = 1.0
  let mut term = p
  while j <= k {
    j += 1.0
    term = term * p * (j - 1.0) / j
  }
  let mut acc = 0.0
  let mut more = true
  while more {
    acc += term
    j += 1.0
    term = term * p * (j - 1.0) / j
    more = term > acc * 1.0e-17
  }
  acc
}

///|
/// 对数级数分布的对数概率质量函数；支撑外或非整数点为 `-inf`。
pub fn logseries_logpmf(k : Double, p : Double) -> Double raise {
  _logseries_check(p, "logseries_logpmf")
  if k < 1.0 || k != k.floor() {
    return -1.0 / 0.0
  }
  k * @math.ln(p) - @math.ln(k) - @math.ln(_logseries_norm(p))
}

///|
/// 对数级数分布的概率质量函数 `-p^k / (k ln(1 - p))`。
pub fn logseries_pmf(k : Double, p : Double) -> Double raise {
  _logseries_check(p, "logseries_pmf")
  if k < 1.0 || k != k.floor() {
    return 0.0
  }
  @math.exp(logseries_logpmf(k, p))
}

///|
/// 对数级数分布的分布函数，按 `floor(x)` 取整；部分和除以归一化常数。
pub fn logseries_cdf(x : Double, p : Double) -> Double raise {
  _logseries_check(p, "logseries_cdf")
  if x < 1.0 {
    return 0.0
  }
  (_logseries_partial(p, x.floor()) / _logseries_norm(p)).min(1.0)
}

///|
/// 对数级数分布的对数分布函数；`x < 1` 时为 `-inf`。
pub fn logseries_logcdf(x : Double, p : Double) -> Double raise {
  _logseries_check(p, "logseries_logcdf")
  if x < 1.0 {
    return -1.0 / 0.0
  }
  @math.ln(logseries_cdf(x, p))
}

///|
/// 对数级数分布的上尾概率：从 `floor(x) + 1` 起直接累加，不与 `cdf` 相减。
pub fn logseries_sf(x : Double, p : Double) -> Double raise {
  _logseries_check(p, "logseries_sf")
  if x < 1.0 {
    return 1.0
  }
  _logseries_tail(p, x.floor()) / _logseries_norm(p)
}

///|
/// 对数级数分布的对数上尾概率；`x < 1` 时为 0。
pub fn logseries_logsf(x : Double, p : Double) -> Double raise {
  _logseries_check(p, "logseries_logsf")
  if x < 1.0 {
    return 0.0
  }
  @math.ln(logseries_sf(x, p))
}

///|
/// 对数级数分布的分位数函数：最小的整数 `k` 使 `cdf(k) ≥ q`，单次前向扫描。
/// `q` 必须落在 `[0, 1]`；`q = 1` 时支撑无上界，返回 `+inf`。
pub fn logseries_ppf(q : Double, p : Double) -> Double raise {
  _logseries_check(p, "logseries_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "logseries_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  let norm = _logseries_norm(p)
  let mut acc = 0.0
  let mut term = p / norm
  let mut j = 1.0
  while acc + term < q && j < 1.0e7 {
    acc += term
    j += 1.0
    term = term * p * (j - 1.0) / j
  }
  j
}

///|
/// 对数级数分布的生存函数反函数：最小的整数 `k` 使 `sf(k) ≤ q`。
/// `q` 必须落在 `[0, 1]`；`q = 0` 时支撑无上界，返回 `+inf`。
pub fn logseries_isf(q : Double, p : Double) -> Double raise {
  _logseries_check(p, "logseries_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "logseries_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return 1.0
  }
  let norm = _logseries_norm(p)
  let mut hi = 1.0
  let mut grow = 0
  while _logseries_tail(p, hi) / norm > q && grow < 200 {
    hi *= 2.0
    grow += 1
  }
  let mut lo = 1.0
  let mut cnt = 0
  while lo < hi && cnt < 200 {
    let mid = ((lo + hi) * 0.5).floor()
    if _logseries_tail(p, mid) / norm <= q {
      hi = mid
    } else {
      lo = mid + 1.0
    }
    cnt += 1
  }
  lo
}
