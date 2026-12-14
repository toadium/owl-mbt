///|
/// Zipf–Mandelbrot 分布 ZM(N, s, θ) 的离散概率与分布函数。
/// 参数：类别数 N ≥ 1 的整数、幂指数 s > 0、移位参数 θ ≥ 0。
///
/// 取值口径：支撑集 `{1, …, N}`，`pmf(k) = (k+θ)^{-s} / H_{N,s,θ}`，
/// 归一化常数 `H = Σ_{j=1..N} (j+θ)^{-s}` 由截断和直接计算。
/// `θ = 0` 时退化为 `zipf(N, s)`（测试中互校）。
/// - `logpmf(k) = -s·ln(k+θ) - ln H`，`pmf = exp(logpmf)`；
/// - `cdf(x) = H_{floor(x)} / H`，`sf(x)` 从 `floor(x) + 1` 起算，两条尾各自求和；
/// - `ppf` / `isf` 在整数 `[1, N]` 上二分。
///
/// 分布函数按 `floor(x)` 取整；`pmf` 只在整数点非零。

///|
/// 参数校验：`N ≥ 1` 的整数、`s > 0`、`θ ≥ 0`。
fn _zipf_mandelbrot_check(
  n : Double,
  s : Double,
  theta : Double,
  name : String,
) -> Unit raise {
  if n < 1.0 || n != n.floor() || !(s > 0.0) || theta < 0.0 {
    raise @core.OwlError::InvalidArgument(
      "\{name}: requires integer N >= 1, s > 0 and theta >= 0",
    )
  }
}

///|
/// 归一化常数 `Σ_{j=1..N} (j+θ)^{-s}`。
fn _zm_norm(n : Double, s : Double, theta : Double) -> Double {
  let mut acc = 0.0
  let mut j = 1.0
  while j <= n {
    acc += @maths.pow(j + theta, -s)
    j += 1.0
  }
  acc
}

///|
/// Zipf–Mandelbrot 分布的对数概率质量函数；支撑集外或非整数点为 `-inf`。
pub fn zipf_mandelbrot_logpmf(
  k : Double,
  n : Double,
  s : Double,
  theta : Double,
) -> Double raise {
  _zipf_mandelbrot_check(n, s, theta, "zipf_mandelbrot_logpmf")
  if k < 1.0 || k > n || k != k.floor() {
    return -1.0 / 0.0
  }
  -s * @math.ln(k + theta) - @math.ln(_zm_norm(n, s, theta))
}

///|
/// Zipf–Mandelbrot 分布的概率质量函数。
pub fn zipf_mandelbrot_pmf(
  k : Double,
  n : Double,
  s : Double,
  theta : Double,
) -> Double raise {
  _zipf_mandelbrot_check(n, s, theta, "zipf_mandelbrot_pmf")
  @math.exp(zipf_mandelbrot_logpmf(k, n, s, theta))
}

///|
/// Zipf–Mandelbrot 分布的分布函数：`H_{floor(x)} / H`。
pub fn zipf_mandelbrot_cdf(
  x : Double,
  n : Double,
  s : Double,
  theta : Double,
) -> Double raise {
  _zipf_mandelbrot_check(n, s, theta, "zipf_mandelbrot_cdf")
  if x < 1.0 {
    return 0.0
  }
  let k = x.floor()
  if k >= n {
    return 1.0
  }
  let mut acc = 0.0
  let mut j = 1.0
  while j <= k {
    acc += @maths.pow(j + theta, -s)
    j += 1.0
  }
  acc / _zm_norm(n, s, theta)
}

///|
/// Zipf–Mandelbrot 分布的对数分布函数；`x < 1` 时返回 `-inf`。
pub fn zipf_mandelbrot_logcdf(
  x : Double,
  n : Double,
  s : Double,
  theta : Double,
) -> Double raise {
  _zipf_mandelbrot_check(n, s, theta, "zipf_mandelbrot_logcdf")
  if x < 1.0 {
    return -1.0 / 0.0
  }
  @math.ln(zipf_mandelbrot_cdf(x, n, s, theta))
}

///|
/// Zipf–Mandelbrot 分布的上尾概率：从 `floor(x) + 1` 起加到 N。
pub fn zipf_mandelbrot_sf(
  x : Double,
  n : Double,
  s : Double,
  theta : Double,
) -> Double raise {
  _zipf_mandelbrot_check(n, s, theta, "zipf_mandelbrot_sf")
  if x < 1.0 {
    return 1.0
  }
  let k = x.floor()
  if k >= n {
    return 0.0
  }
  let mut acc = 0.0
  let mut j = k + 1.0
  while j <= n {
    acc += @maths.pow(j + theta, -s)
    j += 1.0
  }
  acc / _zm_norm(n, s, theta)
}

///|
/// Zipf–Mandelbrot 分布的对数上尾概率；`x < 1` 时返回 0。
pub fn zipf_mandelbrot_logsf(
  x : Double,
  n : Double,
  s : Double,
  theta : Double,
) -> Double raise {
  _zipf_mandelbrot_check(n, s, theta, "zipf_mandelbrot_logsf")
  if x < 1.0 {
    return 0.0
  }
  @math.ln(zipf_mandelbrot_sf(x, n, s, theta))
}

///|
/// Zipf–Mandelbrot 分布的分位数函数：返回最小的整数 k 使 `cdf(k) ≥ p`。
pub fn zipf_mandelbrot_ppf(
  p : Double,
  n : Double,
  s : Double,
  theta : Double,
) -> Double raise {
  _zipf_mandelbrot_check(n, s, theta, "zipf_mandelbrot_ppf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "zipf_mandelbrot_ppf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return 1.0
  }
  if p == 1.0 {
    return n
  }
  let mut left = 1.0
  let mut right = n
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if zipf_mandelbrot_cdf(k, n, s, theta) >= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}

///|
/// Zipf–Mandelbrot 分布的生存函数反函数：返回最小的整数 k 使 `sf(k) ≤ p`。
pub fn zipf_mandelbrot_isf(
  p : Double,
  n : Double,
  s : Double,
  theta : Double,
) -> Double raise {
  _zipf_mandelbrot_check(n, s, theta, "zipf_mandelbrot_isf")
  if p < 0.0 || p > 1.0 {
    raise @core.OwlError::InvalidArgument(
      "zipf_mandelbrot_isf: p must be inside [0, 1]",
    )
  }
  if p == 0.0 {
    return n
  }
  if p == 1.0 {
    return 1.0
  }
  let mut left = 1.0
  let mut right = n
  let mut cnt = 0
  while left < right && cnt < 200 {
    let k = ((left + right) * 0.5).floor()
    if zipf_mandelbrot_sf(k, n, s, theta) <= p {
      right = k
    } else {
      left = k + 1.0
    }
    cnt += 1
  }
  left
}
