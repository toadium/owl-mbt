///|
/// 第二类贝塞尔函数（诺伊曼函数）Y0 / Y1，定义域 x > 0。
///
/// 0 < x <= 12：诺伊曼级数（DLMF 10.8.1）。利用 ψ(k+1) = H_k - γ 把双伽马函数
/// 化成调和数，系数全部现场递推，无查表：
///   Y0 = (2/π)[ln(x/2)·J0(x) - Σ_{k≥1} (-1)^k (H_k - γ)(x/2)^{2k}/(k!)²]
///   Y1 = (2/π)ln(x/2)·J1(x) - 2/(πx)
///        - (x/2π) Σ_{k≥0} (-1)^k (H_k + H_{k+1} - 2γ)(x/2)^{2k}/(k!(k+1)!)
/// x = 12 处级数内部项约 4.3e3、结果量级 1e-1，抵消损失约 3.6 位，仍余 12 位有效数字。
///
/// x > 12：Hankel 渐近展开（DLMF 10.17.3），与 J 共用 P/Q 级数，
///   Y_ν ≈ sqrt(2/(πx))·[sin χ·P_ν + cos χ·Q_ν]，χ = x - (ν/2 + 1/4)π。
///
/// 边界：NaN → NaN；x < 0 → NaN（实轴上为复值）；x = 0 → -inf；x = +inf → 0。

///|
/// 级数 / 渐近的分界点。
let _bessel_y_series_switch : Double = 12.0

///|
/// 渐近展开的 P（cos 分量）与 Q（sin 分量）级数。
/// a_0 = 1，a_k = a_{k-1}·(4ν² - (2k-1)²)/(8k)，P = Σ(-1)^k a_{2k}/x^{2k}，
/// Q = Σ(-1)^k a_{2k+1}/x^{2k+1}。累积到最小项（再往后级数发散）。
fn _bessel_pq(x : Double, four_nu2 : Double) -> (Double, Double) {
  let mut p = 1.0
  let mut q = 0.0
  let mut term = 1.0
  let mut prev = 1.0
  for k in 1..<40 {
    let kd = k.to_double()
    let odd = 2.0 * kd - 1.0
    let ratio = (four_nu2 - odd * odd) / (8.0 * kd)
    term = term * ratio / x
    let mag = term.abs()
    if mag >= prev {
      // 已过最小项，渐近级数开始发散，停止累积
      break
    }
    prev = mag
    // 符号按 a 的下标 j = k/2 的奇偶定：P、Q 两个和式各自是 Σ(-1)^j a_{2j}/x^{2j}
    // 与 Σ(-1)^j a_{2j+1}/x^{2j+1}，不能直接用 (-1)^k
    let signed = if (k >> 1) % 2 == 0 { term } else { -term }
    if k % 2 == 0 {
      p += signed
    } else {
      q += signed
    }
  }
  (p, q)
}

///|
/// 第二类零阶贝塞尔函数 Y0(x)，x > 0。
pub fn y0(x : Double) -> Double {
  if x.is_nan() {
    return x
  }
  if x < 0.0 {
    // Y0 在负实轴上为复值
    return 0.0 / 0.0
  }
  if x == 0.0 {
    return -1.0 / 0.0
  }
  if x.is_inf() {
    return 0.0
  }
  if x > _bessel_y_series_switch {
    let (p, q) = _bessel_pq(x, 0.0)
    let chi = x - @core.pi_4
    let amp = (2.0 / (@core.pi * x)).sqrt()
    return amp * (@math.sin(chi) * p + @math.cos(chi) * q)
  }
  let hx = 0.5 * x
  let z = hx * hx
  let mut t = 1.0
  let mut hk = 0.0
  // k = 0 项：(H_0 - γ)·1 = -γ
  let mut s = -@core.euler
  for k in 1..<80 {
    let kd = k.to_double()
    hk += 1.0 / kd
    t = t * -z / (kd * kd)
    s += t * (hk - @core.euler)
    if t.abs() < 1.0e-17 * s.abs() {
      break
    }
  }
  2.0 / @core.pi * (@math.ln(hx) * j0(x) - s)
}

///|
/// 第二类一阶贝塞尔函数 Y1(x)，x > 0。
pub fn y1(x : Double) -> Double {
  if x.is_nan() {
    return x
  }
  if x < 0.0 {
    return 0.0 / 0.0
  }
  if x == 0.0 {
    return -1.0 / 0.0
  }
  if x.is_inf() {
    return 0.0
  }
  if x > _bessel_y_series_switch {
    let (p, q) = _bessel_pq(x, 4.0)
    let chi = x - 3.0 * @core.pi_4
    let amp = (2.0 / (@core.pi * x)).sqrt()
    return amp * (@math.sin(chi) * p + @math.cos(chi) * q)
  }
  let hx = 0.5 * x
  let z = hx * hx
  let mut t = 1.0
  let mut hk = 0.0
  let mut hk1 = 1.0
  let mut s = 1.0 - 2.0 * @core.euler
  for k in 1..<80 {
    let kd = k.to_double()
    hk += 1.0 / kd
    hk1 += 1.0 / (kd + 1.0)
    t = t * -z / (kd * (kd + 1.0))
    s += t * (hk + hk1 - 2.0 * @core.euler)
    if t.abs() < 1.0e-17 * s.abs() {
      break
    }
  }
  2.0 / @core.pi * @math.ln(hx) * j1(x) -
  2.0 / (@core.pi * x) -
  hx / @core.pi * s
}
