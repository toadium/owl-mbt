///|
/// Irwin–Hall 分布 IH(n)（`n` 个独立 U(0,1) 之和）的密度与分布函数。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 闭式（`n` 为正整数、支撑 `[0, n]`）：
/// - `cdf(x) = 1/n! Σ_{k=0}^{⌊x⌋} (-1)^k C(n,k) (x-k)^n`
/// - `pdf(x) = 1/(n-1)! Σ_{k=0}^{⌊x⌋} (-1)^k C(n,k) (x-k)^(n-1)`
/// 两项的系数与幂都取对数域再逐项取 exp（`n!` 不进浮点），符号按 `k` 交替。
///
/// 口径：
/// - `F` 关于 `n/2` 对称，故 `sf(x) = cdf(n - x)`、`isf(q) = n - ppf(q)`，
///   两条尾部互为镜像、不做 `1 - cdf` 的相减；
/// - `cdf` 有闭式而 `ppf` 无闭式，分位在 `[0, n]` 上定长二分（100 次）；
/// - `n` 必须是 ≥ 1 的整数，八个入口都做这条校验（`raise`）。

///|
/// 参数校验：`n` 为 ≥ 1 的整数。
fn _irwin_hall_check(n : Double, name : String) -> Unit raise {
  if !(n >= 1.0) || n != n.floor() {
    raise @core.OwlError::InvalidArgument(
      "\{name}: n must be a positive integer",
    )
  }
}

///|
/// 组合数的对数 `ln C(n, k)`。
fn _irwin_hall_log_binom(n : Double, k : Double) -> Double {
  @maths.log_gamma(n + 1.0) -
  @maths.log_gamma(k + 1.0) -
  @maths.log_gamma(n - k + 1.0)
}

///|
/// `Σ_{k=0}^{⌊x⌋} (-1)^k C(n,k) (x-k)^power`（`power` 为 `n` 或 `n-1`）。
fn _irwin_hall_sum(x : Double, n : Double, power : Double) -> Double {
  let top = x.floor()
  let mut acc = 0.0
  let mut k = 0.0
  while k <= top {
    let term = @math.exp(_irwin_hall_log_binom(n, k) + power * @math.ln(x - k))
    if k / 2.0 == (k / 2.0).floor() {
      acc = acc + term
    } else {
      acc = acc - term
    }
    k = k + 1.0
  }
  acc
}

///|
/// Irwin–Hall 分布的分布函数；支撑外取 0 / 1。
pub fn irwin_hall_cdf(x : Double, n : Double) -> Double raise {
  _irwin_hall_check(n, "irwin_hall_cdf")
  if x <= 0.0 {
    return 0.0
  }
  if x >= n {
    return 1.0
  }
  let s = _irwin_hall_sum(x, n, n)
  let value = s / @math.exp(@maths.log_gamma(n + 1.0))
  value.max(0.0).min(1.0)
}

///|
/// Irwin–Hall 分布的对数分布函数；支撑左端外为 `-inf`。
pub fn irwin_hall_logcdf(x : Double, n : Double) -> Double raise {
  @math.ln(irwin_hall_cdf(x, n))
}

///|
/// Irwin–Hall 分布的生存函数：由对称性 `sf(x) = cdf(n - x)`。
pub fn irwin_hall_sf(x : Double, n : Double) -> Double raise {
  irwin_hall_cdf(n - x, n)
}

///|
/// Irwin–Hall 分布的对数上尾概率；支撑右端外为 `-inf`。
pub fn irwin_hall_logsf(x : Double, n : Double) -> Double raise {
  @math.ln(irwin_hall_sf(x, n))
}

///|
/// Irwin–Hall 分布的密度函数；支撑外为 0。
pub fn irwin_hall_pdf(x : Double, n : Double) -> Double raise {
  _irwin_hall_check(n, "irwin_hall_pdf")
  if x <= 0.0 || x >= n {
    return 0.0
  }
  let s = _irwin_hall_sum(x, n, n - 1.0)
  (s / @math.exp(@maths.log_gamma(n))).max(0.0)
}

///|
/// Irwin–Hall 分布的对数密度函数；支撑外为 `-inf`。
pub fn irwin_hall_logpdf(x : Double, n : Double) -> Double raise {
  @math.ln(irwin_hall_pdf(x, n))
}

///|
/// Irwin–Hall 分布的分位函数：在 `[0, n]` 上对 `F(x) = q` 定长二分。
/// `q` 必须落在 `[0, 1]`；`q ≤ 0` 返回 0，`q ≥ 1` 返回 `n`。
pub fn irwin_hall_ppf(q : Double, n : Double) -> Double raise {
  _irwin_hall_check(n, "irwin_hall_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "irwin_hall_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 0.0
  }
  if q >= 1.0 {
    return n
  }
  let mut lo = 0.0
  let mut hi = n
  let mut i = 0
  while i < 100 {
    let mid = 0.5 * (lo + hi)
    if irwin_hall_cdf(mid, n) < q {
      lo = mid
    } else {
      hi = mid
    }
    i = i + 1
  }
  0.5 * (lo + hi)
}

///|
/// Irwin–Hall 分布的生存函数反函数：由对称性 `isf(q) = n - ppf(q)`。
pub fn irwin_hall_isf(q : Double, n : Double) -> Double raise {
  n - irwin_hall_ppf(q, n)
}
