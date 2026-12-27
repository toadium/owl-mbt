///|
/// Balding–Nichols 分布 BN(p, Fst)：Wright 的 `Fst` 下的等位基因频率分布，
/// 即 `Beta(a, b)`，其中 `a = p (1 - Fst) / Fst`、`b = (1 - p) (1 - Fst) / Fst`。
/// 参数 `0 < p < 1`（祖先频率）、`0 < Fst < 1`（分化指数），支撑 `[0, 1]`，
/// 均值 `p`、方差 `p (1 - p) Fst`。覆盖 pdf / logpdf / cdf / logcdf / sf / logsf /
/// ppf / isf 八个入口，全部经形状参数映射后委托 `beta_*`。
///
/// 数值口径：
/// - `Fst → 0` 时 `a, b → ∞`，分布退化为 `p` 处的点质量，本实现只接受 `Fst > 0`；
/// - 端点与支撑外取值继承 `beta_*`：`x ≤ 0` 时 `cdf = 0`、`sf = 1`，`x ≥ 1` 时相反；
/// - `ppf` / `isf` 继承 `beta_inc_inv` 与上尾二分，端点返回 `0` / `1`。

///|
/// 参数校验：`0 < p < 1`。`Fst` 的校验单独给出以便错误信息指向具体参数。
fn _balding_nichols_check(
  p : Double,
  fst : Double,
  name : String,
) -> Unit raise {
  if !(p > 0.0) || !(p < 1.0) {
    raise @core.OwlError::InvalidArgument("\{name}: p must be inside (0, 1)")
  }
  if !(fst > 0.0) || !(fst < 1.0) {
    raise @core.OwlError::InvalidArgument("\{name}: fst must be inside (0, 1)")
  }
}

///|
/// 由 `(p, Fst)` 映射到 Beta 形状参数：`a = p (1 - Fst) / Fst`、
/// `b = (1 - p) (1 - Fst) / Fst`，二者共用同一个 `(1 - Fst) / Fst` 因子。
fn _balding_nichols_params(p : Double, fst : Double) -> (Double, Double) {
  let ratio = (1.0 - fst) / fst
  (p * ratio, (1.0 - p) * ratio)
}

///|
/// Balding–Nichols 分布的对数密度函数。
pub fn balding_nichols_logpdf(
  x : Double,
  p : Double,
  fst : Double,
) -> Double raise {
  _balding_nichols_check(p, fst, "balding_nichols_logpdf")
  let (a, b) = _balding_nichols_params(p, fst)
  beta_logpdf(x, a, b)
}

///|
/// Balding–Nichols 分布的密度函数。
pub fn balding_nichols_pdf(
  x : Double,
  p : Double,
  fst : Double,
) -> Double raise {
  _balding_nichols_check(p, fst, "balding_nichols_pdf")
  let (a, b) = _balding_nichols_params(p, fst)
  beta_pdf(x, a, b)
}

///|
/// Balding–Nichols 分布的分布函数 `I_x(a, b)`。
pub fn balding_nichols_cdf(
  x : Double,
  p : Double,
  fst : Double,
) -> Double raise {
  _balding_nichols_check(p, fst, "balding_nichols_cdf")
  let (a, b) = _balding_nichols_params(p, fst)
  beta_cdf(x, a, b)
}

///|
/// Balding–Nichols 分布的对数分布函数。
pub fn balding_nichols_logcdf(
  x : Double,
  p : Double,
  fst : Double,
) -> Double raise {
  _balding_nichols_check(p, fst, "balding_nichols_logcdf")
  let (a, b) = _balding_nichols_params(p, fst)
  beta_logcdf(x, a, b)
}

///|
/// Balding–Nichols 分布的上尾概率 `I_{1-x}(b, a)`，不与 `cdf` 相减。
pub fn balding_nichols_sf(x : Double, p : Double, fst : Double) -> Double raise {
  _balding_nichols_check(p, fst, "balding_nichols_sf")
  let (a, b) = _balding_nichols_params(p, fst)
  beta_sf(x, a, b)
}

///|
/// Balding–Nichols 分布的对数上尾概率。
pub fn balding_nichols_logsf(
  x : Double,
  p : Double,
  fst : Double,
) -> Double raise {
  _balding_nichols_check(p, fst, "balding_nichols_logsf")
  let (a, b) = _balding_nichols_params(p, fst)
  beta_logsf(x, a, b)
}

///|
/// Balding–Nichols 分布的分位数函数。`q` 必须落在 `[0, 1]`，端点返回 `0` / `1`。
pub fn balding_nichols_ppf(
  q : Double,
  p : Double,
  fst : Double,
) -> Double raise {
  _balding_nichols_check(p, fst, "balding_nichols_ppf")
  let (a, b) = _balding_nichols_params(p, fst)
  beta_ppf(q, a, b)
}

///|
/// Balding–Nichols 分布的生存函数反函数。端点返回 `1` / `0`。
pub fn balding_nichols_isf(
  q : Double,
  p : Double,
  fst : Double,
) -> Double raise {
  _balding_nichols_check(p, fst, "balding_nichols_isf")
  let (a, b) = _balding_nichols_params(p, fst)
  beta_isf(q, a, b)
}
