///|
/// Kumaraswamy 分布 Kumaraswamy(a, b) 的密度与分布函数。移植自 owl 的 ox_kumaraswamy 一节，
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口；
/// 采样仍是 `dist.mbt` 里的 `kumaraswamy_rvs`。
///
/// 精度口径：
/// - 两个形状参数 `a > 0`、`b > 0`；支撑为开区间 `(0, 1)`，越界输入先由 `_kumaraswamy_clamp`
///   夹到 `[0, 1]`，因此支撑外自然取到 0 / 1 的极限值，不写第二组判定；
/// - 记 `q = log1p(-x^a)`：`sf = exp(b q)`、`logsf = b q`，右尾不经过 `1 - cdf`；
/// - `cdf = -expm1(b q)`、`logcdf = log1p(-exp(b q))`，两端都用 `expm1` / `log1p` 保有效位；
/// - `ppf(p) = (-expm1(log1p(-p) / b))^(1/a)`、`isf(p) = (-expm1(ln p / b))^(1/a)`，端点 `0` / `1`。

///|
/// 把 `x` 夹到 `[0, 1]`：支撑外用端点极限值代替 `NaN`。
fn _kumaraswamy_clamp(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else if x > 1.0 {
    1.0
  } else {
    x
  }
}

///|
/// 参数校验：`a > 0`、`b > 0`。
fn _kumaraswamy_check(a : Double, b : Double, name : String) -> Unit raise {
  if !(a > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: a must be positive")
  }
  if !(b > 0.0) {
    raise @core.OwlError::InvalidArgument("\{name}: b must be positive")
  }
}

///|
/// Kumaraswamy 分布 Kumaraswamy(a, b) 的密度函数。
pub fn kumaraswamy_pdf(x : Double, a : Double, b : Double) -> Double raise {
  _kumaraswamy_check(a, b, "kumaraswamy_pdf")
  let t = _kumaraswamy_clamp(x)
  let xa = @maths.pow(t, a)
  a * b * @maths.pow(t, a - 1.0) * @maths.pow(1.0 - xa, b - 1.0)
}

///|
/// Kumaraswamy 分布的对数密度函数：`ln(a b) + (a - 1) ln x + (b - 1) ln(1 - x^a)`。
pub fn kumaraswamy_logpdf(x : Double, a : Double, b : Double) -> Double raise {
  _kumaraswamy_check(a, b, "kumaraswamy_logpdf")
  let t = _kumaraswamy_clamp(x)
  @math.ln(a * b) +
  (a - 1.0) * @math.ln(t) +
  (b - 1.0) * @maths.log1p(-@maths.pow(t, a))
}

///|
/// Kumaraswamy 分布的分布函数：`1 - (1 - x^a)^b`，左端用 `expm1` 保精度。
pub fn kumaraswamy_cdf(x : Double, a : Double, b : Double) -> Double raise {
  _kumaraswamy_check(a, b, "kumaraswamy_cdf")
  let t = _kumaraswamy_clamp(x)
  -@maths.expm1(b * @maths.log1p(-@maths.pow(t, a)))
}

///|
/// Kumaraswamy 分布的对数分布函数：`log1p(-exp(b q))`，右尾退化为 `-exp(b q)`。
pub fn kumaraswamy_logcdf(x : Double, a : Double, b : Double) -> Double raise {
  _kumaraswamy_check(a, b, "kumaraswamy_logcdf")
  let t = _kumaraswamy_clamp(x)
  @maths.log1p(-@math.exp(b * @maths.log1p(-@maths.pow(t, a))))
}

///|
/// Kumaraswamy 分布的上尾概率 `1 - cdf`：`(1 - x^a)^b`，不做相减。
pub fn kumaraswamy_sf(x : Double, a : Double, b : Double) -> Double raise {
  _kumaraswamy_check(a, b, "kumaraswamy_sf")
  let t = _kumaraswamy_clamp(x)
  @math.exp(b * @maths.log1p(-@maths.pow(t, a)))
}

///|
/// Kumaraswamy 分布的对数上尾概率：`b ln(1 - x^a)`，远右尾不丢有效位。
pub fn kumaraswamy_logsf(x : Double, a : Double, b : Double) -> Double raise {
  _kumaraswamy_check(a, b, "kumaraswamy_logsf")
  let t = _kumaraswamy_clamp(x)
  b * @maths.log1p(-@maths.pow(t, a))
}

///|
/// Kumaraswamy 分布的分位数函数：`(-expm1(log1p(-p) / b))^(1 / a)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `0` 与 `1`。
pub fn kumaraswamy_ppf(p : Double, a : Double, b : Double) -> Double raise {
  _kumaraswamy_check(a, b, "kumaraswamy_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "kumaraswamy_ppf: p must be inside [0, 1]",
    )
  }
  @maths.pow(-@maths.expm1(@maths.log1p(-p) / b), 1.0 / a)
}

///|
/// Kumaraswamy 分布的生存函数反函数 `isf(p) = ppf(1 - p)`：`(-expm1(ln p / b))^(1 / a)`。
/// `p` 必须落在 `[0, 1]`，端点分别取到 `1` 与 `0`。
pub fn kumaraswamy_isf(p : Double, a : Double, b : Double) -> Double raise {
  _kumaraswamy_check(a, b, "kumaraswamy_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "kumaraswamy_isf: p must be inside [0, 1]",
    )
  }
  @maths.pow(-@maths.expm1(@math.ln(p) / b), 1.0 / a)
}
