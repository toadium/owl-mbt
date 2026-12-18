///|
/// Burr XII（Singh–Maddala）分布 Burr(c, k) 的密度与分布函数。覆盖 pdf / logpdf /
/// cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 精度口径：
/// - `c > 0`、`k > 0`；支撑 `x > 0`，`x <= 0` 处按 `x -> 0+` 的左极限取端点值；
/// - 记 `w = log1p(x^c)`：`logsf = -k w`、`logcdf = log1mexp(logsf)`，
///   两端都不写 `1 - cdf` 或 `1 - sf`，尾部小量不丢有效位；
/// - `logpdf = ln k + ln c + (c - 1) ln x - (k + 1) w`，`pdf` 由该式取指数；
/// - `ppf(p) = (expm1(-log1p(-p) / k))^(1/c)`、`isf(p) = (expm1(-ln p / k))^(1/c)`，
///   两侧的 `expm1` 保住 `p -> 0`（下尾）与 `p -> 1`（上尾）的精度。

///|
/// 把 `x` 夹到 `(0, +inf)` 的右极限：支撑外取 0。
fn _burr_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else {
    x
  }
}

///|
/// 参数校验：`c > 0` 且 `k > 0`。
fn _burr_check(c : Double, k : Double, name : String) -> Unit raise {
  if !(c > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: c must be positive")
  }
  if !(k > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: k must be positive")
  }
}

///|
/// Burr XII 分布的对数上尾概率 `-k log1p(x^c)`，四个尾量共用。
fn _burr_logsf(x : Double, c : Double, k : Double) -> Double {
  -k * @maths.log1p(@maths.pow(x, c))
}

///|
/// Burr XII 分布的对数密度函数。
pub fn burr_logpdf(x : Double, c : Double, k : Double) -> Double raise {
  _burr_check(c, k, "burr_logpdf")
  let xs = _burr_clamp(x)
  if xs == 0.0 {
    // c > 1 时 x^(c-1) -> 0；c = 1 时密度有限；c < 1 时按右极限记为 +inf。
    if c > 1.0 {
      -1.0 / 0.0
    } else if c == 1.0 {
      @math.ln(k)
    } else {
      1.0 / 0.0
    }
  } else {
    @math.ln(k) +
    @math.ln(c) +
    (c - 1.0) * @math.ln(xs) -
    (k + 1.0) * @maths.log1p(@maths.pow(xs, c))
  }
}

///|
/// Burr XII 分布的密度函数：由 `burr_logpdf` 取指数。
pub fn burr_pdf(x : Double, c : Double, k : Double) -> Double raise {
  @math.exp(burr_logpdf(x, c, k))
}

///|
/// Burr XII 分布的分布函数 `1 - (1 + x^c)^(-k)`：按 `-expm1(logsf)` 求，避免相消。
pub fn burr_cdf(x : Double, c : Double, k : Double) -> Double raise {
  _burr_check(c, k, "burr_cdf")
  let xs = _burr_clamp(x)
  -@math.expm1(_burr_logsf(xs, c, k))
}

///|
/// Burr XII 分布的对数分布函数：`log1mexp(logsf)`，下尾的小概率不丢精度。
pub fn burr_logcdf(x : Double, c : Double, k : Double) -> Double raise {
  _burr_check(c, k, "burr_logcdf")
  let xs = _burr_clamp(x)
  @maths.log1mexp(_burr_logsf(xs, c, k))
}

///|
/// Burr XII 分布的上尾概率 `(1 + x^c)^(-k)`。
pub fn burr_sf(x : Double, c : Double, k : Double) -> Double raise {
  _burr_check(c, k, "burr_sf")
  let xs = _burr_clamp(x)
  @math.exp(_burr_logsf(xs, c, k))
}

///|
/// Burr XII 分布的对数上尾概率：`-k log1p(x^c)`。
pub fn burr_logsf(x : Double, c : Double, k : Double) -> Double raise {
  _burr_check(c, k, "burr_logsf")
  let xs = _burr_clamp(x)
  _burr_logsf(xs, c, k)
}

///|
/// Burr XII 分布的分位数函数：`(expm1(-log1p(-p) / k))^(1/c)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `+inf`。
pub fn burr_ppf(p : Double, c : Double, k : Double) -> Double raise {
  _burr_check(c, k, "burr_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("burr_ppf: p must be inside [0, 1]")
  }
  @maths.pow(@maths.expm1(-@maths.log1p(-p) / k), 1.0 / c)
}

///|
/// Burr XII 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：
/// `(expm1(-ln p / k))^(1/c)`，`p -> 0` 一侧取到 `+inf`。
pub fn burr_isf(p : Double, c : Double, k : Double) -> Double raise {
  _burr_check(c, k, "burr_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("burr_isf: p must be inside [0, 1]")
  }
  @maths.pow(@maths.expm1(-@math.ln(p) / k), 1.0 / c)
}
