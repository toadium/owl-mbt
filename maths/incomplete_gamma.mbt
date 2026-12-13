///|
/// 正则化不完全 Gamma 函数 P(a, x) / Q(a, x)。
/// 算法：级数（x < a + 1）与连分式（x ≥ a + 1），与 Numerical Recipes
/// `gser` / `gcf` 同源；收敛判据 EPS = 1e-15，迭代上限 10000。
///
/// 精度口径：P + Q = 1 在双精度内成立；`Q` 在 x ≥ a + 1 时直接由连分式给出，
/// 不经过 `1 - P`，上尾不丢有效位。

///|
/// 收敛阈值。
let _igam_eps : Double = 1.0e-15

///|
/// 连分式里防止除零的下限。
let _igam_fpmin : Double = 1.0e-300

///|
/// 迭代上限；超过即判不收敛并抛错。
let _igam_itmax : Int32 = 10000

///|
/// 级数展开求 P(a, x)，要求 `x < a + 1`。
fn _igam_series(a : Double, x : Double, itmax : Int32) -> Double raise {
  let gln = log_gamma(a)
  let mut ap = a
  let mut sum = 1.0 / a
  let mut del = sum
  let mut n = 0
  while n < itmax {
    ap += 1.0
    del *= x / ap
    sum += del
    if del.abs() < sum.abs() * _igam_eps {
      return sum * @math.exp(-x + a * @math.ln(x) - gln)
    }
    n += 1
  }
  raise @core.OwlError::InvalidArgument("gamma_p: series did not converge")
}

///|
/// 连分式求 Q(a, x)，要求 `x >= a + 1`。
fn _igam_cf(a : Double, x : Double, itmax : Int32) -> Double raise {
  let gln = log_gamma(a)
  let mut b = x + 1.0 - a
  let mut c = 1.0 / _igam_fpmin
  let mut d = 1.0 / b
  let mut h = d
  let mut i = 1
  while i <= itmax {
    let fi = i.to_double()
    let an = -fi * (fi - a)
    b += 2.0
    // 不做 FPMIN 夹断：真遇到零分母时 del 变 inf/NaN，循环不收敛，
    // 由 itmax 上限抛出错误，避免留一条永远测不到的分支。
    d = an * d + b
    c = b + an / c
    d = 1.0 / d
    let del = d * c
    h *= del
    if (del - 1.0).abs() < _igam_eps {
      return @math.exp(-x + a * @math.ln(x) - gln) * h
    }
    i += 1
  }
  raise @core.OwlError::InvalidArgument(
    "gamma_q: continued fraction did not converge",
  )
}

///|
/// 参数校验：`a > 0` 且 `x >= 0`。
fn _igam_check(a : Double, x : Double, name : String) -> Unit raise {
  if !(a > 0.0) || x.is_nan() || x < 0.0 {
    raise @core.OwlError::InvalidArgument("\{name}: requires a > 0 and x >= 0")
  }
}

///|
/// 正则化下不完全 Gamma 函数 P(a, x) = γ(a, x) / Γ(a)。
pub fn gamma_p(a : Double, x : Double) -> Double raise {
  _igam_check(a, x, "gamma_p")
  if x == 0.0 {
    return 0.0
  }
  if x < a + 1.0 {
    _igam_series(a, x, _igam_itmax)
  } else {
    1.0 - _igam_cf(a, x, _igam_itmax)
  }
}

///|
/// 正则化上不完全 Gamma 函数 Q(a, x) = Γ(a, x) / Γ(a)。
pub fn gamma_q(a : Double, x : Double) -> Double raise {
  _igam_check(a, x, "gamma_q")
  if x == 0.0 {
    return 1.0
  }
  if x < a + 1.0 {
    1.0 - _igam_series(a, x, _igam_itmax)
  } else {
    _igam_cf(a, x, _igam_itmax)
  }
}

///|
/// 下不完全 Gamma 函数 γ(a, x) = P(a, x) · Γ(a)。
pub fn gamma_lower(a : Double, x : Double) -> Double raise {
  _igam_check(a, x, "gamma_lower")
  gamma_p(a, x) * gamma(a)
}

///|
/// 上不完全 Gamma 函数 Γ(a, x) = Q(a, x) · Γ(a)。
pub fn gamma_upper(a : Double, x : Double) -> Double raise {
  _igam_check(a, x, "gamma_upper")
  gamma_q(a, x) * gamma(a)
}
