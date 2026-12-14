///|
/// Student t 分布 t(ν) 的密度与分布函数（自由度 ν）。
/// - `cdf` 用 `0.5 · I_{ν/(ν+t²)}(ν/2, 1/2)` 与对称性拼出，两条尾都不经过 `1 - cdf` 相减；
/// - `pdf` 走对数形式再 `exp`，自由度很大时与正态密度的差保持在双精度内；
/// - `ppf` / `isf` 用区间倍增定界后二分 200 次，绝对误差约 1 ulp。

///|
/// 参数校验：`df > 0`。
fn _student_check(df : Double, name : String) -> Unit raise {
  if !(df > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: df must be positive")
  }
}

///|
/// Student t 分布 t(ν) 的对数密度函数。
pub fn student_logpdf(t : Double, df : Double) -> Double raise {
  _student_check(df, "student_logpdf")
  @maths.log_gamma(0.5 * (df + 1.0)) -
  @maths.log_gamma(0.5 * df) -
  0.5 * @math.ln(df * 3.141592653589793) -
  0.5 * (df + 1.0) * @math.ln(1.0 + t * t / df)
}

///|
/// Student t 分布 t(ν) 的密度函数。
pub fn student_pdf(t : Double, df : Double) -> Double raise {
  _student_check(df, "student_pdf")
  @math.exp(student_logpdf(t, df))
}

///|
/// Student t 分布 t(ν) 的分布函数；`t = 0` 时精确为 `0.5`。
pub fn student_cdf(t : Double, df : Double) -> Double raise {
  _student_check(df, "student_cdf")
  if t == 0.0 {
    return 0.5
  }
  let x = df / (df + t * t)
  let tail = 0.5 * @maths.beta_inc(0.5 * df, 0.5, x)
  if t > 0.0 {
    1.0 - tail
  } else {
    tail
  }
}

///|
/// Student t 分布的对数分布函数；极端尾返回 `-inf`。
pub fn student_logcdf(t : Double, df : Double) -> Double raise {
  _student_check(df, "student_logcdf")
  @math.ln(student_cdf(t, df))
}

///|
/// Student t 分布的上尾概率，不与 `cdf` 相减。
pub fn student_sf(t : Double, df : Double) -> Double raise {
  _student_check(df, "student_sf")
  if t == 0.0 {
    return 0.5
  }
  let x = df / (df + t * t)
  let tail = 0.5 * @maths.beta_inc(0.5 * df, 0.5, x)
  if t > 0.0 {
    tail
  } else {
    1.0 - tail
  }
}

///|
/// Student t 分布的对数上尾概率；极端尾返回 `-inf`。
pub fn student_logsf(t : Double, df : Double) -> Double raise {
  _student_check(df, "student_logsf")
  @math.ln(student_sf(t, df))
}

///|
/// Student t 分布的分位数函数。`p` 必须落在 `[0, 1]`；端点返回 `±inf`。
pub fn student_ppf(p : Double, df : Double) -> Double raise {
  _student_check(df, "student_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "student_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return -1.0 / 0.0
  }
  if p == 1.0 {
    return 1.0 / 0.0
  }
  if p == 0.5 {
    return 0.0
  }
  // 先解右尾再按对称性取号：p < 0.5 时求 1 - p 的分位数并取负。
  let upper = if p < 0.5 { 1.0 - p } else { p }
  let mut hi = 1.0
  let mut grow = 0
  while student_cdf(hi, df) < upper && grow < 200 {
    hi *= 2.0
    grow += 1
  }
  let mut lo = 0.0
  let mut n = 0
  while n < 200 {
    let mid = 0.5 * (lo + hi)
    if student_cdf(mid, df) < upper {
      lo = mid
    } else {
      hi = mid
    }
    n += 1
  }
  let q = 0.5 * (lo + hi)
  if p < 0.5 {
    -q
  } else {
    q
  }
}

///|
/// Student t 分布的生存函数反函数 `isf(p) = ppf(1 - p)`；在上尾 `sf` 上直接求根。
pub fn student_isf(p : Double, df : Double) -> Double raise {
  _student_check(df, "student_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "student_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 1.0 / 0.0
  }
  if p == 1.0 {
    return -1.0 / 0.0
  }
  if p == 0.5 {
    return 0.0
  }
  let mut lo = 0.0
  let mut hi = 1.0
  let mut grow = 0
  while student_sf(hi, df) > p && grow < 200 {
    hi *= 2.0
    grow += 1
  }
  let mut n = 0
  while n < 200 {
    let mid = 0.5 * (lo + hi)
    if student_sf(mid, df) > p {
      lo = mid
    } else {
      hi = mid
    }
    n += 1
  }
  0.5 * (lo + hi)
}
