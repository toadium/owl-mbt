///|
/// 泊松分布 Poisson(λ) 的离散概率与分布函数（率参数 λ > 0）。
/// - `cdf(k) = Q(k+1, λ)`、`sf(k) = P(k+1, λ)`，直接落在不完全 Gamma 上，两条尾各自直算；
/// - `pmf` / `logpmf` 走对数形式，`k!` 用 `log_gamma(k+1)`，大 k 不溢出；
/// - `ppf` / `isf` 是"最小整数 k 满足 cdf(k) ≥ p（或 sf(k) ≤ p）"，倍增定界后整数二分。
///
/// 取值口径：分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零，非整数点返回 0。

///|
/// 参数校验：`lambda > 0`。
fn _poisson_check(lambda_ : Double, name : String) -> Unit raise {
  if !(lambda_ > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: lambda must be positive")
  }
}

///|
/// 泊松分布 Poisson(λ) 的对数概率质量函数；非整数点或 `k < 0` 时为 `-inf`。
pub fn poisson_logpmf(k : Double, lambda_ : Double) -> Double raise {
  _poisson_check(lambda_, "poisson_logpmf")
  if k < 0.0 || k != k.floor() {
    return -1.0 / 0.0
  }
  -lambda_ + k * @math.ln(lambda_) - @maths.log_gamma(k + 1.0)
}

///|
/// 泊松分布 Poisson(λ) 的概率质量函数。
pub fn poisson_pmf(k : Double, lambda_ : Double) -> Double raise {
  _poisson_check(lambda_, "poisson_pmf")
  @math.exp(poisson_logpmf(k, lambda_))
}

///|
/// 泊松分布的分布函数 `P(X ≤ k) = Q(k+1, λ)`，按 `floor(x)` 取整。
pub fn poisson_cdf(x : Double, lambda_ : Double) -> Double raise {
  _poisson_check(lambda_, "poisson_cdf")
  if x < 0.0 {
    return 0.0
  }
  @maths.gamma_q(x.floor() + 1.0, lambda_)
}

///|
/// 泊松分布的对数分布函数；`x < 0` 时返回 `-inf`。
pub fn poisson_logcdf(x : Double, lambda_ : Double) -> Double raise {
  _poisson_check(lambda_, "poisson_logcdf")
  if x < 0.0 {
    return -1.0 / 0.0
  }
  @math.ln(poisson_cdf(x, lambda_))
}

///|
/// 泊松分布的上尾概率 `P(X > k) = P(k+1, λ)`，不与 `cdf` 相减。
pub fn poisson_sf(x : Double, lambda_ : Double) -> Double raise {
  _poisson_check(lambda_, "poisson_sf")
  if x < 0.0 {
    return 1.0
  }
  @maths.gamma_p(x.floor() + 1.0, lambda_)
}

///|
/// 泊松分布的对数上尾概率；`x < 0` 时返回 0。
pub fn poisson_logsf(x : Double, lambda_ : Double) -> Double raise {
  _poisson_check(lambda_, "poisson_logsf")
  if x < 0.0 {
    return 0.0
  }
  @math.ln(poisson_sf(x, lambda_))
}

///|
/// 上尾 `sf` 上的整数求根：返回最小的 k 使 `sf(k) ≤ p`。
/// `ppf` 与 `isf` 共用这一段，`ppf(p)` 等价于在 `1 - p` 上求上尾。
fn _poisson_isf_search(p : Double, lambda_ : Double) -> Double raise {
  let mut hi = (lambda_ + 10.0 * lambda_.sqrt() + 10.0).ceil()
  let mut grow = 0
  while poisson_sf(hi, lambda_) > p && grow < 200 {
    hi *= 2.0
    grow += 1
  }
  let mut lo = 0.0
  let mut n = 0
  while lo < hi && n < 200 {
    let k = ((lo + hi) * 0.5).floor()
    if poisson_sf(k, lambda_) <= p {
      hi = k
    } else {
      lo = k + 1.0
    }
    n += 1
  }
  lo
}

///|
/// 泊松分布的分位数函数：返回最小的整数 k 使 `cdf(k) ≥ p`。
/// `p = 0` 返回 0，`p = 1` 返回 `inf`。
pub fn poisson_ppf(p : Double, lambda_ : Double) -> Double raise {
  _poisson_check(lambda_, "poisson_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "poisson_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 0.0
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  _poisson_isf_search(1.0 - p, lambda_)
}

///|
/// 泊松分布的生存函数反函数：返回最小的整数 k 使 `sf(k) ≤ p`。
/// `p = 0` 返回 `inf`，`p = 1` 返回 0。
pub fn poisson_isf(p : Double, lambda_ : Double) -> Double raise {
  _poisson_check(lambda_, "poisson_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "poisson_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  if p == 1.0 {
    return 0.0
  }
  _poisson_isf_search(p, lambda_)
}
