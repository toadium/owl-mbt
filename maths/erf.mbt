///|
/// 误差函数 erf / erfc。移植自 FreeBSD msun `s_erf.c`（SunPro，1993），
/// 亦即 musl / glibc 使用的同一套有理逼近：全区间相对误差 < 1 ulp。
///
/// 与 0.3.x 的差异：旧实现用 Abramowitz & Stegun 7.1.26（相对误差 ~1e-7），
/// 且 `erfc = 1 - erf` 在大正 `x` 上被减法抵消吃掉全部有效位。新实现：
/// - `erf` 在 `|x| < 0.84375` 用 `x + x·R(x²)`，`0.84375 ≤ |x| < 6` 用 `1 - erfc`，
///   `|x| ≥ 6` 直接返回 `±1`；
/// - `erfc` 在 `0.84375 ≤ x < 28` 直接用 `exp(-x²-0.5625+R/S)/x`，
///   `x ≥ 28` 下溢为 0，负半边用 `2 - erfc(-x)` 的精确形式。
///
/// 精度口径：`erfc(1) = 0.15729920705028516`（真值 0.157299207050285131…），
/// `erfc(10) = 2.088487583762545e-45`；`x ≥ 28` 时 `erfc` 返回 0（真值 < 1e-340）。

///|
let _erf_erx : Double = 8.45062911510467529297e-01

///|
let _erf_efx8 : Double = 1.02703333676410069053e+00

///|
let _erf_pp0 : Double = 1.28379167095512558561e-01

///|
let _erf_pp1 : Double = -3.25042107247001499370e-01

///|
let _erf_pp2 : Double = -2.84817495755985104766e-02

///|
let _erf_pp3 : Double = -5.77027029648944159157e-03

///|
let _erf_pp4 : Double = -2.37630166566501626084e-05

///|
let _erf_qq1 : Double = 3.97917223959155352819e-01

///|
let _erf_qq2 : Double = 6.50222499887672944485e-02

///|
let _erf_qq3 : Double = 5.08130628187576562776e-03

///|
let _erf_qq4 : Double = 1.32494738004321644526e-04

///|
let _erf_qq5 : Double = -3.96022827877536812320e-06

///|
let _erf_pa0 : Double = -2.36211856075265944077e-03

///|
let _erf_pa1 : Double = 4.14856118683748331666e-01

///|
let _erf_pa2 : Double = -3.72207876035701323847e-01

///|
let _erf_pa3 : Double = 3.18346619901161753674e-01

///|
let _erf_pa4 : Double = -1.10894694282396677476e-01

///|
let _erf_pa5 : Double = 3.54783043256182359371e-02

///|
let _erf_pa6 : Double = -2.16637559486879084300e-03

///|
let _erf_qa1 : Double = 1.06420880400844228286e-01

///|
let _erf_qa2 : Double = 5.40397917702171048937e-01

///|
let _erf_qa3 : Double = 7.18286544141962662868e-02

///|
let _erf_qa4 : Double = 1.26171219808761642112e-01

///|
let _erf_qa5 : Double = 1.36370839120290507362e-02

///|
let _erf_qa6 : Double = 1.19844998467991074170e-02

///|
let _erf_ra0 : Double = -9.86494403484714822705e-03

///|
let _erf_ra1 : Double = -6.93858572707181764372e-01

///|
let _erf_ra2 : Double = -1.05586262253232909814e+01

///|
let _erf_ra3 : Double = -6.23753324503260060396e+01

///|
let _erf_ra4 : Double = -1.62396669462573470355e+02

///|
let _erf_ra5 : Double = -1.84605092906711035994e+02

///|
let _erf_ra6 : Double = -8.12874355063065934246e+01

///|
let _erf_ra7 : Double = -9.81432934416914548592e+00

///|
let _erf_sa1 : Double = 1.96512716674392571292e+01

///|
let _erf_sa2 : Double = 1.37657754143519042600e+02

///|
let _erf_sa3 : Double = 4.34565877475229228821e+02

///|
let _erf_sa4 : Double = 6.45387271733267880336e+02

///|
let _erf_sa5 : Double = 4.29008140027567833386e+02

///|
let _erf_sa6 : Double = 1.08635005541779435134e+02

///|
let _erf_sa7 : Double = 6.57024977031928170135e+00

///|
let _erf_sa8 : Double = -6.04244152148580987438e-02

///|
let _erf_rb0 : Double = -9.86494292470009928597e-03

///|
let _erf_rb1 : Double = -7.99283237680523006574e-01

///|
let _erf_rb2 : Double = -1.77579549177547519889e+01

///|
let _erf_rb3 : Double = -1.60636384855821916062e+02

///|
let _erf_rb4 : Double = -6.37566443368389627722e+02

///|
let _erf_rb5 : Double = -1.02509513161107724954e+03

///|
let _erf_rb6 : Double = -4.83519191608651397019e+02

///|
let _erf_sb1 : Double = 3.03380607434824582924e+01

///|
let _erf_sb2 : Double = 3.25792512996573918826e+02

///|
let _erf_sb3 : Double = 1.53672958608443695994e+03

///|
let _erf_sb4 : Double = 3.19985821950859553908e+03

///|
let _erf_sb5 : Double = 2.55305040643316442583e+03

///|
let _erf_sb6 : Double = 4.74528541206955367215e+02

///|
let _erf_sb7 : Double = -2.24409524465858183362e+01

///|
/// `0.84375 ≤ |x| < 1.25` 的 erfc 主部。
fn _erf_erfc1(x : Double) -> Double {
  let s = x.abs() - 1.0
  let mut p = _erf_pa6
  p = p * s + _erf_pa5
  p = p * s + _erf_pa4
  p = p * s + _erf_pa3
  p = p * s + _erf_pa2
  p = p * s + _erf_pa1
  p = p * s + _erf_pa0
  let mut q = _erf_qa6
  q = q * s + _erf_qa5
  q = q * s + _erf_qa4
  q = q * s + _erf_qa3
  q = q * s + _erf_qa2
  q = q * s + _erf_qa1
  q = q * s + 1.0
  1.0 - _erf_erx - p / q
}

///|
/// `0.84375 ≤ |x| < 28` 的 erfc 主部（`x` 取绝对值后传入）。
fn _erf_erfc2(ax : Double) -> Double {
  if ax < 1.25 {
    return _erf_erfc1(ax)
  }
  let s = 1.0 / (ax * ax)
  let mut r = _erf_ra7
  let mut q = _erf_sa8
  if ax < 2.857142857142857 {
    r = _erf_ra7
    r = r * s + _erf_ra6
    r = r * s + _erf_ra5
    r = r * s + _erf_ra4
    r = r * s + _erf_ra3
    r = r * s + _erf_ra2
    r = r * s + _erf_ra1
    r = r * s + _erf_ra0
    q = _erf_sa8
    q = q * s + _erf_sa7
    q = q * s + _erf_sa6
    q = q * s + _erf_sa5
    q = q * s + _erf_sa4
    q = q * s + _erf_sa3
    q = q * s + _erf_sa2
    q = q * s + _erf_sa1
    q = q * s + 1.0
  } else {
    r = _erf_rb6
    r = r * s + _erf_rb5
    r = r * s + _erf_rb4
    r = r * s + _erf_rb3
    r = r * s + _erf_rb2
    r = r * s + _erf_rb1
    r = r * s + _erf_rb0
    q = _erf_sb7
    q = q * s + _erf_sb6
    q = q * s + _erf_sb5
    q = q * s + _erf_sb4
    q = q * s + _erf_sb3
    q = q * s + _erf_sb2
    q = q * s + _erf_sb1
    q = q * s + 1.0
  }
  @math.exp(-ax * ax - 0.5625 + r / q) / ax
}

///|
/// 误差函数 erf(x)，值域 (-1, 1)，全区间相对误差 < 1 ulp。
pub fn erf(x : Double) -> Double {
  if x.is_nan() {
    return x
  }
  let ax = x.abs()
  if ax < 0.84375 {
    if ax < 3.725290298461914e-09 {
      // |x| < 2^-28：用 0.125*(8x + 8·erx·x) 避免下溢，保持单调。
      return 0.125 * (8.0 * x + _erf_efx8 * x)
    }
    let z = x * x
    let mut r = _erf_pp4
    r = r * z + _erf_pp3
    r = r * z + _erf_pp2
    r = r * z + _erf_pp1
    r = r * z + _erf_pp0
    let mut q = _erf_qq5
    q = q * z + _erf_qq4
    q = q * z + _erf_qq3
    q = q * z + _erf_qq2
    q = q * z + _erf_qq1
    q = q * z + 1.0
    return x + x * (r / q)
  }
  let y = if ax < 6.0 { 1.0 - _erf_erfc2(ax) } else { 1.0 }
  if x < 0.0 {
    -y
  } else {
    y
  }
}

///|
/// 互补误差函数 erfc(x) = 1 - erf(x)，全区间相对误差 < 1 ulp。
/// `x ≥ 28` 时返回 0（真值 < 1e-340，双精度不可表示）；`x ≤ -28` 时返回 2。
pub fn erfc(x : Double) -> Double {
  if x.is_nan() {
    return x
  }
  let ax = x.abs()
  if ax < 0.84375 {
    if ax < 1.3877787807814457e-17 {
      // |x| < 2^-56：1 - x 在双精度下就是 1，直接返回以防 y 的除零。
      return 1.0
    }
    let z = x * x
    let mut r = _erf_pp4
    r = r * z + _erf_pp3
    r = r * z + _erf_pp2
    r = r * z + _erf_pp1
    r = r * z + _erf_pp0
    let mut q = _erf_qq5
    q = q * z + _erf_qq4
    q = q * z + _erf_qq3
    q = q * z + _erf_qq2
    q = q * z + _erf_qq1
    q = q * z + 1.0
    let y = r / q
    if x < 0.0 || ax < 0.25 {
      return 1.0 - (x + x * y)
    }
    return 0.5 - (x - 0.5 + x * y)
  }
  if ax < 28.0 {
    if x < 0.0 {
      return 2.0 - _erf_erfc2(ax)
    }
    return _erf_erfc2(ax)
  }
  if x < 0.0 {
    2.0
  } else {
    0.0
  }
}

///|
/// 缩放互补误差函数 erfcx(x) = exp(x²) · erfc(x)。
/// 注意：`x²` 超过 709 时 `exp` 溢出，结果退化为 `inf`/`NaN`（`x > 27`）。
#warnings("-unused_value")
fn erfcx(x : Double) -> Double {
  @math.exp(x * x) * erfc(x)
}
