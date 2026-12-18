///|
/// Benford（首位数字）分布的概率质量与分布函数：取值集 `{1, 2, ..., 9}`。
/// 覆盖 pmf / logpmf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 取值口径（与 `dist_discrete_uniform.mbt` 一致）：
/// - `pmf(k) = log10(1 + 1/k) = ln(1 + 1/k) / ln 10`，只在整数点非零；
/// - `cdf(x) = log10(k + 1)`、`sf(x) = log10(10 / (k + 1))`，其中 `k = floor(x)`：
///   两条尾各自直算，`sf` 不写 `1 - cdf`，右端不相消；
/// - `logcdf = ln(cdf)`、`logsf = ln(sf)`；
/// - `ppf(p) = ceil(10^p - 1)`、`isf(p) = ceil(10 / 10^p - 1)`，闭式取整后钳到 `[1, 9]`：
///   `isf` 用 `10 / 10^p` 而非 `10^(1 - p)`，`p -> 0` 时不经过 `1 - p` 的相消。

///|
/// `ln 10`。
let _benford_ln10 : Double = 2.302585092994046

///|
/// `ln(ln 10)`，用于把 `ln(1 + 1/k)` 归一化成对数密度。
let _benford_ln_ln10 : Double = 0.834032445247956

///|
/// Benford 分布的对数概率质量函数；支撑外或非整数点为 `-inf`。
pub fn benford_logpmf(k : Double) -> Double {
  if k < 1.0 || k > 9.0 || k != k.floor() {
    return -1.0 / 0.0
  }
  @math.ln(@math.ln(1.0 + 1.0 / k)) - _benford_ln_ln10
}

///|
/// Benford 分布的概率质量函数 `log10(1 + 1/k)`。
pub fn benford_pmf(k : Double) -> Double {
  @math.exp(benford_logpmf(k))
}

///|
/// Benford 分布的分布函数 `log10(k + 1)`，按 `floor(x)` 取整。
pub fn benford_cdf(x : Double) -> Double {
  if x < 1.0 {
    return 0.0
  }
  let k = x.floor()
  if k >= 9.0 {
    return 1.0
  }
  @math.ln(k + 1.0) / _benford_ln10
}

///|
/// Benford 分布的对数分布函数；`x < 1` 时为 `-inf`。
pub fn benford_logcdf(x : Double) -> Double {
  if x < 1.0 {
    return -1.0 / 0.0
  }
  @math.ln(benford_cdf(x))
}

///|
/// Benford 分布的上尾概率 `log10(10 / (k + 1))`，不与 `cdf` 相减。
pub fn benford_sf(x : Double) -> Double {
  if x < 1.0 {
    return 1.0
  }
  let k = x.floor()
  if k >= 9.0 {
    return 0.0
  }
  @math.ln(10.0 / (k + 1.0)) / _benford_ln10
}

///|
/// Benford 分布的对数上尾概率；`x < 1` 时为 0。
pub fn benford_logsf(x : Double) -> Double {
  if x < 1.0 {
    return 0.0
  }
  @math.ln(benford_sf(x))
}

///|
/// Benford 分布的分位数函数 `ceil(10^p - 1)`，钳到 `[1, 9]`。
/// `p` 必须落在 `[0, 1]`。
pub fn benford_ppf(p : Double) -> Double raise {
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "benford_ppf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 1.0
  }
  if p >= 1.0 {
    return 9.0
  }
  (@maths.pow(10.0, p) - 1.0).ceil().max(1.0).min(9.0)
}

///|
/// Benford 分布的生存函数反函数 `ceil(10 / 10^p - 1)`，钳到 `[1, 9]`。
/// `p` 必须落在 `[0, 1]`。
pub fn benford_isf(p : Double) -> Double raise {
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "benford_isf: p must be inside [0, 1]",
    )
  }
  if p <= 0.0 {
    return 9.0
  }
  if p >= 1.0 {
    return 1.0
  }
  (10.0 / @maths.pow(10.0, p) - 1.0).ceil().max(1.0).min(9.0)
}
