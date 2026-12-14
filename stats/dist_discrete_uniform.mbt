///|
/// 离散均匀分布 Dunif(a, b) 的离散概率与分布函数（整数端点 a ≤ b）。
///
/// 取值口径：支撑集 `{a, a+1, ..., b}`，共 `n = b - a + 1` 点。
/// - `pmf(k) = 1/n`；`cdf(k) = (k - a + 1)/n`、`sf(k) = (b - k)/n`，两条尾各自直算；
/// - `ppf` / `isf` 是闭式解：`ppf(p) = a + ⌈p·n⌉ - 1`、`isf(p) = ⌈b - p·n⌉`，
///   端点 `p = 0` / `p = 1` 单独给出，闭式在开区间内必落在支撑集里。
///
/// 分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零。

///|
/// 参数校验：`a`、`b` 为整数且 `a ≤ b`。
fn _discrete_uniform_check(a : Double, b : Double, name : String) -> Unit raise {
  if a != a.floor() || b != b.floor() || a > b {
    raise @core.OwlError::InvalidArgument("\{name}: requires integer a <= b")
  }
}

///|
/// 离散均匀分布的对数概率质量函数；支撑集外或非整数点为 `-inf`。
pub fn discrete_uniform_logpmf(
  k : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _discrete_uniform_check(a, b, "discrete_uniform_logpmf")
  if k < a || k > b || k != k.floor() {
    return -1.0 / 0.0
  }
  -@math.ln(b - a + 1.0)
}

///|
/// 离散均匀分布的概率质量函数。
pub fn discrete_uniform_pmf(k : Double, a : Double, b : Double) -> Double raise {
  _discrete_uniform_check(a, b, "discrete_uniform_pmf")
  @math.exp(discrete_uniform_logpmf(k, a, b))
}

///|
/// 离散均匀分布的分布函数 `(k - a + 1)/n`，按 `floor(x)` 取整。
pub fn discrete_uniform_cdf(x : Double, a : Double, b : Double) -> Double raise {
  _discrete_uniform_check(a, b, "discrete_uniform_cdf")
  if x < a {
    return 0.0
  }
  let k = x.floor()
  if k >= b {
    return 1.0
  }
  (k - a + 1.0) / (b - a + 1.0)
}

///|
/// 离散均匀分布的对数分布函数；`x < a` 时返回 `-inf`。
pub fn discrete_uniform_logcdf(
  x : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _discrete_uniform_check(a, b, "discrete_uniform_logcdf")
  if x < a {
    return -1.0 / 0.0
  }
  @math.ln(discrete_uniform_cdf(x, a, b))
}

///|
/// 离散均匀分布的上尾概率 `(b - k)/n`，不与 `cdf` 相减。
pub fn discrete_uniform_sf(x : Double, a : Double, b : Double) -> Double raise {
  _discrete_uniform_check(a, b, "discrete_uniform_sf")
  if x < a {
    return 1.0
  }
  let k = x.floor()
  if k >= b {
    return 0.0
  }
  (b - k) / (b - a + 1.0)
}

///|
/// 离散均匀分布的对数上尾概率；`x < a` 时返回 0。
pub fn discrete_uniform_logsf(
  x : Double,
  a : Double,
  b : Double,
) -> Double raise {
  _discrete_uniform_check(a, b, "discrete_uniform_logsf")
  if x < a {
    return 0.0
  }
  @math.ln(discrete_uniform_sf(x, a, b))
}

///|
/// 离散均匀分布的分位数函数：返回最小的整数 k 使 `cdf(k) ≥ p`。
pub fn discrete_uniform_ppf(p : Double, a : Double, b : Double) -> Double raise {
  _discrete_uniform_check(a, b, "discrete_uniform_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "discrete_uniform_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return a
  }
  if p == 1.0 {
    return b
  }
  a + (p * (b - a + 1.0)).ceil() - 1.0
}

///|
/// 离散均匀分布的生存函数反函数：返回最小的整数 k 使 `sf(k) ≤ p`。
pub fn discrete_uniform_isf(p : Double, a : Double, b : Double) -> Double raise {
  _discrete_uniform_check(a, b, "discrete_uniform_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "discrete_uniform_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return b
  }
  if p == 1.0 {
    return a
  }
  (b - p * (b - a + 1.0)).ceil()
}
