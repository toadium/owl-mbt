///|
/// Erlang 分布 Erlang(k, θ) 的密度与分布函数：Gamma(k, θ) 在整数形状上的特例，
/// 也就是 `k` 个独立的 Exp(θ) 之和（形状 `k ≥ 1` 的整数、尺度 `θ > 0`）。
/// 覆盖 pdf / logpdf / cdf / logcdf / ppf / sf / logsf / isf 八个入口。
///
/// 口径：
/// - 八个入口全部委托 `gamma_*`，本文件只承担形状的整数契约；
///   数值细节（`cdf = P(k, x/θ)`、`sf = Q(k, x/θ)`、分位倍增 + 二分）与
///   `dist_gamma.mbt` 逐位同源，不复制第二套算式；
/// - `k = 1` 退化为 Exp(θ)（`lambda = 1/θ`），测试中与 `exponential_*` 互校；
/// - `k ≥ 2` 时密度在 `x = 0` 处为 0（`gamma_logpdf` 在 `shape > 1` 的同一口径）。

///|
/// 参数校验：`k ≥ 1` 的整数、`scale > 0`。
fn _erlang_check(k : Double, scale : Double, name : String) -> Unit raise {
  if k < 1.0 || k != k.floor() || !(scale > 0.0) {
    raise @core.OwlError::InvalidArgument(
      "\{name}: requires an integer shape >= 1 and a positive scale",
    )
  }
}

///|
/// Erlang 分布的对数密度函数；`x < 0` 时为 `-inf`。
pub fn erlang_logpdf(x : Double, k : Double, scale : Double) -> Double raise {
  _erlang_check(k, scale, "erlang_logpdf")
  gamma_logpdf(x, k, scale)
}

///|
/// Erlang 分布的密度函数。
pub fn erlang_pdf(x : Double, k : Double, scale : Double) -> Double raise {
  _erlang_check(k, scale, "erlang_pdf")
  gamma_pdf(x, k, scale)
}

///|
/// Erlang 分布的分布函数 `P(k, x/θ)`。
pub fn erlang_cdf(x : Double, k : Double, scale : Double) -> Double raise {
  _erlang_check(k, scale, "erlang_cdf")
  gamma_cdf(x, k, scale)
}

///|
/// Erlang 分布的对数分布函数；下溢时返回 `-inf`。
pub fn erlang_logcdf(x : Double, k : Double, scale : Double) -> Double raise {
  _erlang_check(k, scale, "erlang_logcdf")
  gamma_logcdf(x, k, scale)
}

///|
/// Erlang 分布的上尾概率 `Q(k, x/θ)`，不与 `cdf` 相减。
pub fn erlang_sf(x : Double, k : Double, scale : Double) -> Double raise {
  _erlang_check(k, scale, "erlang_sf")
  gamma_sf(x, k, scale)
}

///|
/// Erlang 分布的对数上尾概率；下溢时返回 `-inf`。
pub fn erlang_logsf(x : Double, k : Double, scale : Double) -> Double raise {
  _erlang_check(k, scale, "erlang_logsf")
  gamma_logsf(x, k, scale)
}

///|
/// Erlang 分布的分位数函数。`p` 必须落在 `[0, 1]`；端点返回 `0` / `inf`。
pub fn erlang_ppf(p : Double, k : Double, scale : Double) -> Double raise {
  _erlang_check(k, scale, "erlang_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("erlang_ppf: p must be inside [0, 1]")
  }
  gamma_ppf(p, k, scale)
}

///|
/// Erlang 分布的生存函数反函数；上尾直接用 `Q` 求根。
pub fn erlang_isf(p : Double, k : Double, scale : Double) -> Double raise {
  _erlang_check(k, scale, "erlang_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument("erlang_isf: p must be inside [0, 1]")
  }
  gamma_isf(p, k, scale)
}
