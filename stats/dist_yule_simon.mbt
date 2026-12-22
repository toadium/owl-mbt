///|
/// Yule–Simon 分布 YS(α) 的离散概率与分布函数（α > 0，支撑 `{1, 2, 3, …}`）。
/// 覆盖 pmf / logpmf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 关键恒等式：`α B(j, α+1) = B(j, α) - B(j+1, α)`，于是质量函数是望远镜差的通项，
/// 部分和与上尾都有闭式，不需要求和：
/// - `pmf(k) = α B(k, α + 1)`，`logpmf = ln α + ln Γ(k) + ln Γ(α + 1) - ln Γ(k + α + 1)`；
/// - `sf(x) = α B(k + 1, α)`（`k = floor(x)`），`logsf` 直接在对数域成型；
/// - `cdf(x) = 1 - sf(x)` 走 `-expm1(logsf)`，`logcdf = log1mexp(logsf)`，
///   两端都不做 `1 - exp(...)` 的相消；
/// - `ppf(q)` / `isf(q)` 判据全部在对数域比较（`logsf(k) <= ln(q)`），
///   故 `q` 极小时不因下溢而丢精度；`ppf(1) = isf(0) = +inf`，`ppf(0) = isf(1) = 1`。

///|
/// 参数校验：`alpha > 0`。
fn _yule_simon_check(alpha : Double, name : String) -> Unit raise {
  if !(alpha > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: alpha must be positive")
  }
}

///|
/// `ln sf(k) = ln α + ln Γ(k + 1) + ln Γ(α) - ln Γ(k + α + 1)`。
fn _yule_simon_log_sf(k : Double, alpha : Double) -> Double {
  @math.ln(alpha) +
  @maths.log_gamma(k + 1.0) +
  @maths.log_gamma(alpha) -
  @maths.log_gamma(k + alpha + 1.0)
}

///|
/// Yule–Simon 分布的对数概率质量函数；支撑外或非整数点为 `-inf`。
pub fn yule_simon_logpmf(k : Double, alpha : Double) -> Double raise {
  _yule_simon_check(alpha, "yule_simon_logpmf")
  if k < 1.0 || k != k.floor() {
    return -1.0 / 0.0
  }
  @math.ln(alpha) +
  @maths.log_gamma(k) +
  @maths.log_gamma(alpha + 1.0) -
  @maths.log_gamma(k + alpha + 1.0)
}

///|
/// Yule–Simon 分布的概率质量函数 `α B(k, α + 1)`。
pub fn yule_simon_pmf(k : Double, alpha : Double) -> Double raise {
  _yule_simon_check(alpha, "yule_simon_pmf")
  if k < 1.0 || k != k.floor() {
    return 0.0
  }
  @math.exp(yule_simon_logpmf(k, alpha))
}

///|
/// Yule–Simon 分布的分布函数 `1 - α B(k + 1, α)`。
pub fn yule_simon_cdf(x : Double, alpha : Double) -> Double raise {
  _yule_simon_check(alpha, "yule_simon_cdf")
  if x < 1.0 {
    return 0.0
  }
  -@maths.expm1(_yule_simon_log_sf(x.floor(), alpha))
}

///|
/// Yule–Simon 分布的对数分布函数；`x < 1` 时为 `-inf`。
pub fn yule_simon_logcdf(x : Double, alpha : Double) -> Double raise {
  _yule_simon_check(alpha, "yule_simon_logcdf")
  if x < 1.0 {
    return -1.0 / 0.0
  }
  @maths.log1mexp(_yule_simon_log_sf(x.floor(), alpha))
}

///|
/// Yule–Simon 分布的上尾概率 `α B(k + 1, α)`，闭式直算，不与 `cdf` 相减。
pub fn yule_simon_sf(x : Double, alpha : Double) -> Double raise {
  _yule_simon_check(alpha, "yule_simon_sf")
  if x < 1.0 {
    return 1.0
  }
  @math.exp(_yule_simon_log_sf(x.floor(), alpha))
}

///|
/// Yule–Simon 分布的对数上尾概率；`x < 1` 时为 0。
pub fn yule_simon_logsf(x : Double, alpha : Double) -> Double raise {
  _yule_simon_check(alpha, "yule_simon_logsf")
  if x < 1.0 {
    return 0.0
  }
  _yule_simon_log_sf(x.floor(), alpha)
}

///|
/// Yule–Simon 分布的分位数函数：最小的整数 `k` 使 `cdf(k) ≥ q`。
/// 判据在 `sf` 的对数域比较，`q ≤ 0` 返回 1，`q ≥ 1` 返回 `+inf`。
pub fn yule_simon_ppf(q : Double, alpha : Double) -> Double raise {
  _yule_simon_check(alpha, "yule_simon_ppf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "yule_simon_ppf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0
  }
  if q >= 1.0 {
    return 1.0 / 0.0
  }
  let target = @math.ln(1.0 - q)
  _yule_simon_first_k(alpha, target)
}

///|
/// Yule–Simon 分布的生存函数反函数：最小的整数 `k` 使 `sf(k) ≤ q`。
/// `q ≤ 0` 返回 `+inf`，`q ≥ 1` 返回 1。
pub fn yule_simon_isf(q : Double, alpha : Double) -> Double raise {
  _yule_simon_check(alpha, "yule_simon_isf")
  if q < 0.0 || q > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "yule_simon_isf: q must be inside [0, 1]",
    )
  }
  if q <= 0.0 {
    return 1.0 / 0.0
  }
  if q >= 1.0 {
    return 1.0
  }
  _yule_simon_first_k(alpha, @math.ln(q))
}

///|
/// 最小的整数 `k ≥ 1` 使 `ln sf(k) ≤ target`：先倍增上界，再在整数上二分。
fn _yule_simon_first_k(alpha : Double, target : Double) -> Double {
  let mut hi = 1.0
  let mut grow = 0
  while _yule_simon_log_sf(hi, alpha) > target && grow < 200 {
    hi *= 2.0
    grow += 1
  }
  let mut lo = 1.0
  let mut cnt = 0
  while lo < hi && cnt < 200 {
    let mid = ((lo + hi) * 0.5).floor()
    if _yule_simon_log_sf(mid, alpha) <= target {
      hi = mid
    } else {
      lo = mid + 1.0
    }
    cnt += 1
  }
  lo
}
