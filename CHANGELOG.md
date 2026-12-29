# Changelog

## [0.5.39] - 2026-12-29

分布函数线的第四十步：广义 Gamma 分布（Stacy）与指数修正高斯分布（exGaussian）。

### Added

- **`stats.dist_generalized_gamma`**：`generalized_gamma_pdf` / `generalized_gamma_logpdf` /
  `generalized_gamma_cdf` / `generalized_gamma_logcdf` / `generalized_gamma_sf` /
  `generalized_gamma_logsf` / `generalized_gamma_ppf` / `generalized_gamma_isf`
  （`a > 0`、`d > 0`、`p > 0`，尺度 `d`，支撑 `[0, +inf)`）。
  - `r = x / d`、`t = (x / d)^p`；`logpdf = ln p - ln d - ln Gamma(a) + (a p - 1) ln r - t`，
    `pdf = exp(logpdf)`；`x < 0` 时 `logpdf = -inf`、`pdf = 0`；
    `x = 0` 按 `a p` 三支：`a p < 1` 为 `+inf`，`a p > 1` 为 `-inf`，`a p = 1` 取有限极限
    `ln p - ln d - ln Gamma(a)`；
  - `cdf = gamma_p(a, (x/d)^p)`、`logcdf = ln cdf`、`sf = gamma_q(a, (x/d)^p)`、`logsf = ln sf`，
    上尾不做 `1 - cdf` 相减；
  - `ppf(q) = d * gamma_ppf(q, a, 1)^{1/p}`、`isf(q) = d * gamma_isf(q, a, 1)^{1/p}`；
  - 端点：`ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`；
  - 特例：`a = 1` 退化为 Weibull(shape = p, scale = d)，`p = 1` 退化为 Gamma(a, d)；
  - 用例含 (a, d, p) = (2.5, 1.2, 1.5)、(0.7, 0.5, 2.0) 两组黄金值、分位黄金值、日志一致性、
    两个特例与 `weibull_*` / `gamma_*` 八入口逐点互校、往返与单调、x = 0 三支、支撑外与拒收
    （黄金值来自 mpmath dps = 60）。
- **`stats.dist_exgaussian`**：`exgaussian_pdf` / `exgaussian_logpdf` / `exgaussian_cdf` /
  `exgaussian_logcdf` / `exgaussian_sf` / `exgaussian_logsf` / `exgaussian_ppf` /
  `exgaussian_isf`（`sigma > 0`、`lambda > 0`，支撑为整条实轴）。
  - `z = (x - mu) / sigma`、`k = lambda sigma`、`logA = k^2 / 2 - k z`；
    `logpdf = ln lambda + logA + ln Phi(z - k)`，`pdf = exp(logpdf)`；
  - `ln Phi` 在 `z < -25` 走 Mills 级数渐近（避免 `erfc` 下溢），其余走 `gaussian_logcdf`；
  - `logcdf = ln Phi(z) + log1mexp(d)`，其中 `d = logA + ln Phi(z - k) - ln Phi(z) < 0`；
    `logsf = logaddexp(gaussian_logsf(z), logA + ln Phi(z - k))`，上尾不相减；
  - `ppf` / `isf` 在 `mu` 两侧倍增找括号（左起 `mu - sigma`，右起 `mu + sigma + 1/lambda`），
    再做 100 次二分；端点：`ppf(0) = isf(1) = -inf`、`ppf(1) = isf(0) = +inf`；
  - 用例含 (mu, sigma, lambda) = (0, 1, 2)、(1.5, 0.5, 0.8) 两组黄金值、分位黄金值、
    日志一致性与 `cdf + sf = 1`、远尾（`x = -40` 的渐近有限性与 `x = 40` 的 `logsf`）、
    往返与单调、端点与拒收（黄金值来自 mpmath dps = 60）。

### Numbers

- 测试 **1388 × 4 后端**（`stats` 554）；四后端逐文件覆盖率均为 **9616/9616 = 100%**；
  变异 **1316/1316 KILLED**（新增 M1247–M1317 共 71 条）；文档断言 0 失败；展示页 63 项；
  打包 **444 条目 / 927.7 KB**。

## [0.5.38] - 2026-12-29

分布函数线的第三十九步：Moyal 分布与广义指数分布（Generalized Exponential，Gupta–Kundu）。

### Added

- **`stats.dist_moyal`**：`moyal_pdf` / `moyal_logpdf` / `moyal_cdf` / `moyal_logcdf` /
  `moyal_sf` / `moyal_logsf` / `moyal_ppf` / `moyal_isf`
  （`sigma > 0`，位置 `mu`，支撑为整条实轴）。
  - `z = (x - mu) / sigma`；`logpdf = -ln(sqrt(2 pi)) - ln(sigma) - z/2 - exp(-z)/2`，`pdf = exp(logpdf)`；
  - `cdf = erfc(exp(-z/2) / sqrt(2))`；`logcdf = ln 2 + gaussian_logsf(exp(-z/2))`；
    `sf = erf(exp(-z/2) / sqrt(2))`；`logsf = ln(sf)`——四个尾量共用 `t = exp(-z/2)`，
    `cdf`/`sf` 成对走 erfc/erf，上尾不相减；
  - `ppf(q)`：`t = Phi^{-1}(1 - q/2) = gaussian_isf(q/2)`，`x = mu - 2 sigma ln t`；
    `isf(q)`：`t = Phi^{-1}(1/2 + q/2) = gaussian_ppf((1 + q)/2)`，同一条 `x` 公式；
  - 端点：`ppf(0) = isf(1) = -inf`、`ppf(1) = isf(0) = +inf`；
  - 用例含 (mu, sigma) = (0, 1)、(1.5, 2) 两组黄金值、分位黄金值、日志一致性（含右尾 `x = 100`
    的 `logsf` 与 `cdf = 1`）、对称与往返、边界与拒收（黄金值来自 mpmath dps = 60）。
- **`stats.dist_generalized_exponential`**：`generalized_exponential_pdf` /
  `generalized_exponential_logpdf` / `generalized_exponential_cdf` /
  `generalized_exponential_logcdf` / `generalized_exponential_sf` /
  `generalized_exponential_logsf` / `generalized_exponential_ppf` /
  `generalized_exponential_isf`（`beta > 0`、`lambda > 0`，支撑 `[0, +inf)`）。
  - `w(x) = -expm1(-lambda x)`；`logpdf = ln beta + ln lambda - lambda x + (beta - 1) ln w`，`pdf = exp(logpdf)`；
  - `cdf = w^beta`、`logcdf = beta ln w`、`sf = -expm1(beta ln w)`、`logsf = log1mexp(beta ln w)`，
    上尾不做 `1 - cdf` 相减；
  - `ppf(q) = -log1p(-q^{1/beta}) / lambda`、`isf(q) = -log1p(-(1-q)^{1/beta}) / lambda`；
  - 支撑外 `x <= 0`：`cdf = 0`、`sf = 1`、`logcdf = -inf`、`logsf = 0`、`pdf = 0`、`logpdf = -inf`；
  - 端点：`ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`；
  - 用例含 (beta, lambda) = (2.5, 1.2)、(0.7, 0.5) 两组黄金值、分位黄金值、日志一致性、
    `beta = 1` 与 `exponential_*` 八入口逐点互校、`cdf = F_exp^beta` 互校、往返、边界与拒收
    （黄金值来自 mpmath dps = 60）。

### Numbers

- 测试 **1371 × 4 后端**（`stats` 537）；四后端逐文件覆盖率均为 **9506/9506 = 100%**；
  变异 **1245/1245 KILLED**（新增 M1185–M1246 共 62 条）；文档断言 0 失败；展示页 63 项；
  打包 **440 条目 / 917.2 KB**。

## [0.5.37] - 2026-12-28

分布函数线的第三十八步：Birnbaum–Saunders 分布（fatigue-life）与双曲正割分布（Hyperbolic Secant）。

### Added

- **`stats.dist_birnbaum_saunders`**：`birnbaum_saunders_pdf` / `birnbaum_saunders_logpdf` /
  `birnbaum_saunders_cdf` / `birnbaum_saunders_logcdf` / `birnbaum_saunders_sf` /
  `birnbaum_saunders_logsf` / `birnbaum_saunders_ppf` / `birnbaum_saunders_isf`
  （`alpha > 0`、`beta > 0`，支撑 `(0, +inf)`，`beta` 为中位数）。
  - 取标准正态 `Z`，`z(x) = (1 / alpha)(sqrt(x / beta) - sqrt(beta / x)) = (x - beta) / (alpha sqrt(beta x))`；
    `cdf = Phi(z)`、`logcdf = gaussian_logcdf(z)`、`sf = gaussian_sf(z)`、`logsf = gaussian_logsf(z)`
    直接委托 `gaussian_*`（上尾走 `erfc`，不相减）；
  - `logpdf = -0.5 ln(2 pi) - z^2 / 2 + ln(x + beta) - ln(2 alpha) - ln x - 0.5 ln(beta x)`，`pdf = exp(logpdf)`；
  - `ppf(q)`：`z = Phi^{-1}(q)`，解 `u - 1 / u = alpha z`（`u = sqrt(x / beta)`）得
    `u = (alpha z + sqrt(alpha^2 z^2 + 4)) / 2`，`alpha z < 0` 一侧改用等价的
    `u = 2 / (sqrt(alpha^2 z^2 + 4) - alpha z)` 避开相消，`x = beta u^2`；
  - `isf(q)`：由 `z = -Phi^{-1}(q)` 走同一条 `u` 路径，不做 `1 - q` 的换尾；
  - 支撑外 `x <= 0`：`cdf = 0`、`sf = 1`、`logcdf = -inf`、`logsf = 0`、`pdf = 0`、`logpdf = -inf`；
  - 端点：`ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`；
  - 用例含 (alpha, beta) = (0.5, 2)、(1, 1)、(1.5, 0.5) 三组黄金值、分位黄金值、日志一致性、
    中位数 `F(beta) = 1/2`、`cdf + sf = 1` 往返、边界与拒收（黄金值来自 mpmath dps = 60）。
- **`stats.dist_hypsecant`**：`hypsecant_pdf` / `hypsecant_logpdf` / `hypsecant_cdf` /
  `hypsecant_logcdf` / `hypsecant_sf` / `hypsecant_logsf` / `hypsecant_ppf` / `hypsecant_isf`
  （标准型，位置 0、尺度 1，支撑为整条实轴）。
  - `pdf(x) = 1 / (2 cosh(pi x / 2))` 收成 `exp(-u) / (1 + exp(-2 u))`（`u = |x| pi / 2`），
    `logpdf = -u - log1p(exp(-2 u))`，大 `|x|` 不溢出；
  - `cdf(x) = (2 / pi) atan(exp(u))`：`x < 0` 取该式，`x >= 0` 取 `1 - (2 / pi) atan(exp(-u))`；
    `sf(x) = (2 / pi) atan(exp(-u))`（`x >= 0`）与 `1 - (2 / pi) atan(exp(u))`（`x < 0`），尾部不相减；
  - `logcdf` / `logsf`：小量一侧用 `ln(2 / pi) + ln(atan(exp(·)))`，其中 `atan(y)` 的小参数段
    取 `u - y^2 / 3`（阈值 `y < 1e-8`），`x = -100` 仍保持有限；近 1 一侧走 `log1p`；
  - `ppf(q) = (2 / pi) ln tan(pi q / 2)`、`isf(q) = -ppf(q)`，端点取到 `-inf` / `+inf`；
  - 用例含 9 点黄金值、日志一致性与远端尾 +-100、分位黄金值、对称与镜像恒等式、
    `cdf + sf = 1` 往返、边界与分位单调、闭式互校与拒收（黄金值来自 mpmath dps = 60）。

### Numbers

- 测试 **1354 × 4 后端**（`stats` 520）；四后端逐文件覆盖率均为 **9425/9425 = 100%**；
  变异 **1183/1183 KILLED**（新增 M1124–M1184 共 61 条）；文档断言 0 失败；展示页 63 项；
  打包 **436 条目 / 907.6 KB**。

## [0.5.36] - 2026-12-28

分布函数线的第三十七步：非对称拉普拉斯分布（two-piece Laplace）与对数拉普拉斯分布。

### Added

- **`stats.dist_laplace_asymmetric`**：`laplace_asymmetric_pdf` / `laplace_asymmetric_logpdf` /
  `laplace_asymmetric_cdf` / `laplace_asymmetric_logcdf` / `laplace_asymmetric_sf` /
  `laplace_asymmetric_logsf` / `laplace_asymmetric_ppf` / `laplace_asymmetric_isf`
  （`kappa > 0`，支撑为整条实轴）。
  - `Z = kappa + 1 / kappa`，`f(x) = exp(-kappa x) / Z`（`x >= 0`）、`exp(x / kappa) / Z`（`x < 0`）；
    `kappa = 1` 退化为 `Laplace(0, 1)`，`kappa < 1` 右偏、`kappa > 1` 左偏；
  - 均值 `1 / kappa - kappa`、方差 `kappa^2 + 1 / kappa^2`，满足镜像
    `F_kappa(x) = 1 - F_{1/kappa}(-x)`；
  - `sf` 左半支收成 `(1 - kappa^2 · expm1(x / kappa)) / (1 + kappa^2)`；
    `logcdf` / `logsf` 的接近零点一侧走 `log1p`；`logpdf` 直接成型；
  - `ppf` / `isf` 为 `ln` / `log1p` 的显式反解（分界点 `kappa^2 / (1 + kappa^2)` 与
    `1 / (1 + kappa^2)`），端点取到 `-inf` / `+inf`；
  - 用例含 `kappa = 2`、`kappa = 0.5` 黄金值、`kappa = 1` 与 `laplace_*` 逐点互校、
    日志一致性、镜像对称与 round-trip、边界与拒收（黄金值来自 mpmath dps = 60）。
- **`stats.dist_log_laplace`**：`log_laplace_pdf` / `log_laplace_logpdf` / `log_laplace_cdf` /
  `log_laplace_logcdf` / `log_laplace_sf` / `log_laplace_logsf` / `log_laplace_ppf` /
  `log_laplace_isf`（`b > 0`，`X = exp(Y)`、`Y ~ Laplace(mu, b)`，支撑 `(0, +inf)`；
  `mu = 0`、`b = 1 / c` 对应单参数 Log-Laplace(c)）。
  - 四个尾量在 `y = ln x` 上直接委托 `laplace_* (y, mu, b)`，不做 `1 - cdf`；
    `logpdf = laplace_logpdf(ln x, mu, b) - ln x`，`pdf = exp(logpdf)`；
  - `ppf = exp(laplace_ppf(q, mu, b))`、`isf = exp(laplace_isf(q, mu, b))`，端点 `0` / `+inf`；
  - 支撑外 `x <= 0`：`cdf = 0`、`sf = 1`、`logcdf = -inf`、`logsf = 0`、`pdf = 0`、`logpdf = -inf`；
  - 用例含 (0, 1)、(0.3, 1.5)、(-0.4, 0.5) 三组黄金值、与 `laplace_*` 对数坐标互校、
    日志一致性、`cdf + sf = 1` 往返、单参数 Log-Laplace(c) 闭式互校、边界与拒收
    （黄金值来自 mpmath dps = 60）。

### Numbers

- 测试 **1338 × 4 后端**（`stats` 504）；四后端逐文件覆盖率均为 **9330/9330 = 100%**；
  变异 **1122/1122 KILLED**（新增 M1084–M1123 共 40 条）；文档断言 0 失败；展示页 63 项；
  打包 **432 条目 / 897.7 KB**。

## [0.5.35] - 2026-12-27

分布函数线的第三十六步：非中心 Beta 分布与 Balding–Nichols 分布。

### Added

- **`stats.dist_noncentral_beta`**：`noncentral_beta_pdf` / `noncentral_beta_logpdf` /
  `noncentral_beta_cdf` / `noncentral_beta_logcdf` / `noncentral_beta_sf` /
  `noncentral_beta_logsf` / `noncentral_beta_ppf` / `noncentral_beta_isf`
  （`a > 0`、`b > 0`、`λ ≥ 0`，支撑 `[0, 1]`）。
  - `X = U / (U + V)`，`U ~ χ²(2a, λ)`、`V ~ χ²(2b)` 独立，取 `J ~ Poisson(λ/2)` 得条件
    `X | j ~ Beta(a + j, b)`：`cdf = Σ w_j I_x(a + j, b)`、`sf = Σ w_j I_{1−x}(b, a + j)`
    上尾直接加权不相减、`pdf = Σ w_j f(x; a + j, b)`；
  - 权重在对数域递推后单项取 exp，截断 `⌈λ/2 + 10√(λ/2 + 1) + 40⌉`；`λ = 0` 单支退化为 `beta_*`；
  - 支撑外 `x ≤ 0`：`cdf = 0`、`sf = 1`、`pdf = 0`；`x ≥ 1`：`cdf = 1`、`sf = 0`；
  - `ppf` / `isf` 无闭式，在固定区间 `[0, 1]` 上定长二分 80 次，端点返回 `0` / `1`；
  - 用例含 (2, 5, 3) 与 (0.8, 1.5, 10) 的黄金值、λ = 0 退化 Beta 互校、日志一致性、
    `cdf + sf = 1` 往返、边界与拒收、单调性与 λ 随机递增（黄金值来自 mpmath dps = 60）。
- **`stats.dist_balding_nichols`**：`balding_nichols_pdf` / `balding_nichols_logpdf` /
  `balding_nichols_cdf` / `balding_nichols_logcdf` / `balding_nichols_sf` /
  `balding_nichols_logsf` / `balding_nichols_ppf` / `balding_nichols_isf`
  （`0 < p < 1`、`0 < Fst < 1`，支撑 `[0, 1]`，均值 `p`、方差 `p (1 − p) Fst`）。
  - 形状映射 `a = p (1 − Fst) / Fst`、`b = (1 − p) (1 − Fst) / Fst`，八入口校验后全部委托
    `beta_*`，支撑端点与上尾不相减口径继承 Beta；
  - `p` / `Fst` 的边界（0、1 与区间外）在映射前即抛错；
  - 用例含 (0.2, 0.1)、(0.6, 0.25)、(0.05, 0.05) 三组黄金值、与 Beta 映射逐点互校、
    日志一致性、`cdf + sf = 1` 往返、边界与拒收（黄金值来自 mpmath dps = 60）。

### Numbers

- 测试 **1322 × 4 后端**（`stats` 488）；四后端逐文件覆盖率均为 **9239/9239 = 100%**；
  变异 **1082/1082 KILLED**（新增 M1053–M1083 共 31 条）；文档断言 0 失败；展示页 63 项；
  打包 **428 条目 / 888.9 KB**。

## [0.5.34] - 2026-12-27

分布函数线的第三十五步：广义逻辑分布（Type I）与对数 Student-t 分布。

### Added

- **`stats.dist_generalized_logistic`**：`generalized_logistic_pdf` / `generalized_logistic_logpdf` /
  `generalized_logistic_cdf` / `generalized_logistic_logcdf` / `generalized_logistic_sf` /
  `generalized_logistic_logsf` / `generalized_logistic_ppf` / `generalized_logistic_isf`
  （`s > 0`、`alpha > 0`，支撑为整条实轴，`alpha = 1` 退化为标准逻辑分布）。
  - `F(x) = (1 + exp(−z))^(−alpha)`、`z = (x − mu) / s`；四个尾量共用
    `logcdf = −alpha · log1pexp(−z)`，`cdf = exp(logcdf)`、`logsf = log1mexp(logcdf)`、
    `sf = −expm1(logcdf)`，上尾不经 `1 − cdf` 的相消；
  - `logpdf = ln alpha − ln s − z − (alpha + 1) · log1pexp(−z)`，密度在对数域成型；
  - `ppf = mu − s · ln(expm1(−ln q / alpha))`，`isf` 把 `−ln q` 换成 `−log1p(−q)`，
    两条路径都只做一次 `expm1` 与一次 `ln`，不做 `1 − q` 的代换；
  - 端点 `ppf(0) = isf(1) = −inf`、`ppf(1) = isf(0) = +inf`；
  - 用例含 `alpha = 1` 与 `logistic_*` 逐点互校、`alpha = 3`、`alpha = 0.5`（左偏）的黄金值、
    `cdf + sf = 1`、`cdf(ppf(q)) = q` 往返与远端对数域不丢尾（黄金值来自 mpmath dps = 60）。
- **`stats.dist_log_t`**：`log_t_pdf` / `log_t_logpdf` / `log_t_cdf` / `log_t_logcdf` /
  `log_t_sf` / `log_t_logsf` / `log_t_ppf` / `log_t_isf`
  （`df > 0`、`sigma > 0`，`X = exp(mu + sigma · T)`、`T ~ StudentT(df)`，支撑 `(0, +inf)`）。
  - 四个尾量与 `ppf` 在 `y = (ln x − mu) / sigma` 上直接委托 `student_* (y, df)`，
    `logpdf = student_logpdf(y, df) − ln sigma − ln x`，密度在对数域成型；
  - `isf` 由对称性取 `exp(mu − sigma · student_ppf(q, df))`，与 `ppf` 互为镜像，
    两侧都不做 `1 − q` 的代换；支撑外 `cdf = 0`、`sf = 1`、`logcdf = −inf`、`logsf = 0`、`pdf = 0`；
  - 端点 `ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`；
  - 用例含 `df = 1` 与 `log_cauchy_*` 逐点互校、`df = 3` 带位置尺度、`df = 5` 的黄金值，
    以及 `cdf + sf = 1`、`cdf(ppf(q)) = q` 往返（黄金值来自 mpmath dps = 60）。
- **`stats.dist_student`**：修正 `student_isf` 在 `p > 0.5` 的求根区间缺陷——两侧改走
  `isf(p) = −ppf(p)` 的对称式（原实现只在 `[0, ∞)` 上对 `sf` 求根，`p > 0.5` 的负根总收敛到 0）；
  `student_test.mbt` 补上尾黄金值与 `isf(p) = −ppf(p)` 断言，变异点 M196 锚点同步改为新符号。

### Numbers

- 测试 **1306 × 4 后端**（`stats` 472）；四后端逐文件覆盖率均为 **9133/9133 = 100%**；
  变异 **1051/1051 KILLED**（新增 M1008–M1052，M196 锚点重判）；文档断言 0 失败；展示页 63 项；
  打包 **424 条目 / 880.3 KB**。

## [0.5.33] - 2026-12-27

分布函数线的第三十四步：截断正态分布与广义正态分布。

### Added

- **`stats.dist_truncated_normal`**：`truncated_normal_pdf` / `truncated_normal_logpdf` /
  `truncated_normal_cdf` / `truncated_normal_logcdf` / `truncated_normal_sf` /
  `truncated_normal_logsf` / `truncated_normal_ppf` / `truncated_normal_isf`
  （`sigma > 0`、`a < b`，支撑闭区间 `[a, b]`，有限）。
  - 归一化常数 `Z = Phi(B) − Phi(A)` 走 `_tn_interval`：上下界同处一侧尾部时用
    `erfc(A/√2) − erfc(B/√2)` 相减，跨零点时用负半轴的 `erfc` 形式，避开 `Phi` 在 1 附近的相消；
  - `cdf(x) = (Phi(z) − Phi(A)) / Z`、`sf(x) = (Phi(B) − Phi(z)) / Z` 各自算段内概率差，
    **上尾不与 `cdf` 相减**；`logcdf` / `logsf` 取 `ln(cdf)` / `ln(sf)`；
  - `logpdf = −z²/2 − ln(2π)/2 − ln(sigma) − ln(Z)`，支撑 `[a, b]` 之外取 `−inf`（`pdf` 取 0）；
  - `ppf` / `isf` 走标准正态分位：区间在均值右侧（`(a − mu)/sigma > 0`）时改用上尾形式
    `sf(z) = sf(A) − q Z`（`isf` 为 `sf(z) = sf(B) + q Z`），其余用下尾形式
    `Phi(A) + q Z`（`isf` 为 `Phi(B) − q Z`），端点精确落到 `a` / `b`；
  - 用例含标准区间 `[−1, 2]`、右尾区间 `[1, 3]`、左尾区间 `[−3, −1]` 与平移缩放
    `mu = 2, sigma = 0.5, [1, 3.5]` 的黄金值，以及 `cdf + sf = 1`、`cdf(ppf(q)) = q`、
    `isf = ppf(1 − q)` 往返（黄金值来自 mpmath dps = 60）。
- **`stats.dist_generalized_normal`**：`generalized_normal_pdf` / `generalized_normal_logpdf` /
  `generalized_normal_cdf` / `generalized_normal_logcdf` / `generalized_normal_sf` /
  `generalized_normal_logsf` / `generalized_normal_ppf` / `generalized_normal_isf`
  （`alpha > 0`、`beta > 0`，支撑为整条实轴）。
  - `f(x) = beta / (2 alpha Γ(1/beta)) exp(−(|x − mu| / alpha)^beta)`，
    `logpdf = ln beta − ln 2 − ln alpha − ln Γ(1/beta) − t`，`t = (|x − mu| / alpha)^beta`；
  - 四个尾量共用 `q = Q(1/beta, t)`（上半轴 `x >= mu`：`cdf = 1 − q/2`、`sf = q/2`，
    下半轴互补），`logcdf` / `logsf` 把 `1 − q/2` 收成 `log1p(−q/2)`、另一支为 `ln q − ln 2`；
  - `ppf` 解 `gamma_ppf(1 − 2q, 1/beta, 1)`（或 `gamma_ppf(2q − 1, 1/beta, 1)`）得
    `t = (|x − mu| / alpha)^beta`，再 `mu ± alpha t^(1/beta)`；`isf` 为同一式子的镜像，
    两侧都不做 `1 − q` 的代换；端点 `ppf(0) = isf(1) = −inf`、`ppf(1) = isf(0) = +inf`；
  - 用例含 `beta = 2` 与 `N(mu, alpha²/2)` 逐点互校、`beta = 1` 与 Laplace 逐点互校、
    `beta = 3`、`beta = 0.5`（重尾）的黄金值，以及 `cdf + sf = 1`、`cdf(ppf(q)) = q` 往返
    （黄金值来自 mpmath dps = 60）。

### Numbers

- 测试 **1289 × 4 后端**（`stats` 455）；四后端逐文件覆盖率均为 **9067/9067 = 100%**；
  变异 **1006/1006 KILLED**（新增 M966–M1007）；文档断言 0 失败；展示页 63 项；
  打包 **420 条目 / 870.8 KB**。

## [0.5.32] - 2026-12-24

分布函数线的第三十三步：Dagum（Burr III）分布与非中心 F 分布。

### Added

- **`stats.dist_dagum`**：`dagum_pdf` / `dagum_logpdf` / `dagum_cdf` / `dagum_logcdf` /
  `dagum_sf` / `dagum_logsf` / `dagum_ppf` / `dagum_isf`
  （`a > 0`、`p > 0`，支撑 `[0, +∞)`，无穷）。
  - 四个尾量共用一个核 `logcdf = −p log1p(x^{−a})`：`cdf = exp(logcdf)`、
    `sf = −expm1(logcdf)`、`logsf = log1mexp(logcdf)`，上下尾互不相减；
  - `logpdf = ln a + ln p + (−a p − 1) ln x − (p + 1) log1p(x^{−a})`，先在对数域成型再取 exp，
    `x = 0` 处为 `−inf`；
  - `ppf(q) = (expm1(−ln q / p))^{−1/a}`、`isf(q) = (expm1(−log1p(−q) / p))^{−1/a}`，
    两端自然落到 `0` / `+inf`，`q ∉ [0, 1]` 抛错；
  - 用例含 `(a, p) = (2, 1)`（闭式 `x/(1+x)`）、`(1.5, 3)` 与 `ppf` / `isf` 往返、`cdf + sf = 1`
    （黄金值来自 mpmath dps = 60）。
- **`stats.dist_noncentral_f`**：`noncentral_f_pdf` / `noncentral_f_logpdf` /
  `noncentral_f_cdf` / `noncentral_f_logcdf` / `noncentral_f_sf` /
  `noncentral_f_logsf` / `noncentral_f_ppf` / `noncentral_f_isf`
  （`d1 > 0`、`d2 > 0`、`λ ≥ 0`，支撑 `(0, +∞)`，无穷）。
  - 结构为中心 F 的 Poisson 混合：`J ~ Poisson(λ/2)` 时 `F(d1, d2, λ) = F(d1 + 2J, d2)`；
  - `cdf` 走 `y = d1 x / (d1 x + d2)` 的 `Σ w_j beta_inc((d1 + 2j)/2, d2/2, y)`，
    `sf` 走 `z = d2 / (d1 x + d2)` 的 `Σ w_j beta_inc(d2/2, (d1 + 2j)/2, z)` — **上尾直接加权累加，不做 `1 − cdf`**；
  - `pdf` 走 `Σ w_j f_pdf(x / c, d1 + 2j, d2) / c`，`c = (d1 + 2j) / d1`；
  - 权重在对数域递推（`ln w_{j+1} = ln w_j + ln(λ/2) − ln(j + 1)`），截断
    `j ≤ ⌈λ/2 + 10√(λ/2 + 1) + 40⌉`；
  - `λ = 0` 退化为中心 F，`cdf` / `sf` / `pdf` 三个入口各走一条单支返回 `f_*`，用例逐点互校；
  - `ppf` / `isf` 无闭式：起点 `f_ppf(p, d1, d2) + 1`（`isf` 为 `f_ppf(1 − p, d1, d2) + 1`），
    倍增找上界后定长二分 80 次；端点 `ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`；
  - 用例含非整数自由度 `(2.5, 4.5, 3.0)`、`λ = 30` 的重非中心参数、`ppf` / `isf` 往返与
    `cdf + sf = 1` 恒等（黄金值来自 mpmath dps = 60 的 Poisson 混合求和）。

### Numbers

- 测试 **1273 × 4 后端**（`stats` 439）；四后端逐文件覆盖率均为 **8952/8952 = 100%**；
  变异 **964/964 KILLED**（新增 M927–M965）；文档断言 0 失败；展示页 63 项；
  打包 **416 条目 / 862.0 KB**。

## [0.5.31] - 2026-12-24

分布函数线的第三十二步：Bates 分布与非中心卡方分布。

### Added

- **`stats.dist_bates`**：`bates_pdf` / `bates_logpdf` / `bates_cdf` / `bates_logcdf` /
  `bates_sf` / `bates_logsf` / `bates_ppf` / `bates_isf`
  （`n ≥ 1` 的整数、`b > a`，支撑 `[a, b]`，有限）。
  - 恒等式 `Y = a + (b − a) Z / n`（`Z ~ IH(n)`）把八个入口整体委托给 `dist_irwin_hall.mbt`，
    本文件只承担参数校验与线性缩放，两条路径**数值逐位同源**；
  - `pdf` 的雅可比因子 `n / (b − a)`、`logpdf` 的 `ln(n / (b − a))`、
    `ppf(q) = a + (b − a) ppf_IH(q) / n`、`isf` 走 `isf_IH` 的镜像，不做 `1 − cdf` 的相减；
  - `n` 的整数性、`n ≥ 1`、`b > a` 在八个入口统一校验；用例含 `n = 1` 退化为 `U(a, b)`、
    `n = 2` 的三角密度、`n = 3` / `n = 5` 与 `[−1, 2]` 缩放后的黄金值（mpmath dps = 60）。
- **`stats.dist_noncentral_chi2`**：`noncentral_chi2_pdf` / `noncentral_chi2_logpdf` /
  `noncentral_chi2_cdf` / `noncentral_chi2_logcdf` / `noncentral_chi2_sf` /
  `noncentral_chi2_logsf` / `noncentral_chi2_ppf` / `noncentral_chi2_isf`
  （`k > 0`、`λ ≥ 0`，支撑 `(0, +∞)`，无穷）。
  - 结构为中心卡方的 Poisson 混合：`J ~ Poisson(λ/2)` 时 `χ²(k, λ) = χ²(k + 2J)`，
    `cdf` / `sf` / `pdf` 共用同一族权重 `w_j = exp(−λ/2)(λ/2)^j / j!`，
    **`sf` 直接对上尾加权累加，不做 `1 − cdf`**；
  - 权重在对数域递推（`ln w_{j+1} = ln w_j + ln(λ/2) − ln(j+1)`）再逐项取 exp，
    `λ` 很大时 `exp(−λ/2)` 也不会整体下溢为零；
  - 截断 `j ≤ ⌈λ/2 + 10√(λ/2 + 1) + 40⌉`（Poisson 尾低于 1e-30）；
  - `λ = 0` 退化为中心卡方，三处混合求和各走一条单支返回 `chi2_*`，用例逐点互校；
  - `ppf` / `isf` 无闭式：先倍增找上界，再在 `[0, hi]` 上定长二分（80 次）；
    端点 `ppf(0) = isf(1) = 0`、`ppf(1) = isf(0) = +inf`；
  - 用例含 `k = 2.5`（非整数自由度）、`λ = 30` 的重非中心参数、`ppf` / `isf` 往返与
    `cdf + sf = 1` 恒等（黄金值来自 mpmath dps = 60 的 Poisson 混合求和）。

### Numbers

- 测试 **1258 × 4 后端**（`stats` 424）；四后端逐文件覆盖率均为 **8826/8826 = 100%**；
  变异 **925/925 KILLED**（新增 M887–M926）；文档断言 0 失败；展示页 63 项；
  打包 **412 条目 / 854.1 KB**。

## [0.5.30] - 2026-12-22

分布函数线的第三十一步：Irwin–Hall 分布与离散 Weibull 分布。

### Added

- **`stats.dist_irwin_hall`**：`irwin_hall_pdf` / `irwin_hall_logpdf` / `irwin_hall_cdf` /
  `irwin_hall_logcdf` / `irwin_hall_sf` / `irwin_hall_logsf` / `irwin_hall_ppf` /
  `irwin_hall_isf`（`n ≥ 1` 的整数，支撑 `[0, n]`，有限）。
  - 累积分布为 `F(x) = 1/n! Σ_{k=0}^{⌊x⌋} (-1)^k C(n,k) (x-k)^n`，密度同式换 `n → n-1`；
    组合数与幂全部在对数域（`log_gamma` + `n·ln(x-k)`）成型，符号由 `k` 的奇偶交替给出，
    **不做逐项幂运算的溢出风险转移**；
  - `F` 关于 `n/2` 对称，故 `sf(x) = cdf(n-x)`、`isf(q) = n - ppf(q)`，两条尾部互为镜像、彼此不相减；
  - `cdf` 无闭式反解，在 `[0, n]` 上对 `F(x) = q` 定长二分（100 次）；端点 `ppf(0) = 0`、
    `ppf(1) = n`；`pdf` 与 `cdf` 的支撑外按 `.max(0.0).min(1.0)` 钳位而非分支；
  - `n` 的整数性、`n ≥ 1`、`q ∈ [0, 1]` 在八个入口统一校验；用例含 `n = 1` 退化为均匀分布、
    `n = 2` 的三角密度、`n = 3` 的二次样条与 `n = 5` 的黄金值，均与 mpmath（dps = 60）核对。
- **`stats.dist_discrete_weibull`**：`discrete_weibull_pmf` / `discrete_weibull_logpmf` /
  `discrete_weibull_cdf` / `discrete_weibull_logcdf` / `discrete_weibull_sf` /
  `discrete_weibull_logsf` / `discrete_weibull_ppf` / `discrete_weibull_isf`
  （`0 < q < 1`、`beta > 0`，支撑 `{0, 1, 2, ...}`，无穷）。
  - Nakagawa–Osaki 参数化：`S(k) = q^((k+1)^β)`，四条尾量全部落在这一条闭式上——
    `cdf = -expm1(logsf)`、`logcdf = log1mexp(logsf)`，**不写 `1 - S`**；
  - 质量函数 `pmf(k) = S(k-1) - S(k)` 直接在对数域作差（`exp(a)·(-expm1(b-a))`），
    `logpmf = a + log1mexp(b - a)`，大 `k` 时左端不因下溢丢有效位；
  - `ppf` / `isf` 有闭式反解：`ppf(p) = ⌈(ln(1-p)/ln q)^(1/β)⌉ - 1`、`isf(p)` 同理换 `ln p`，
    取整后钳到 `k ≥ 0`；端点 `ppf(0) = 0`、`ppf(1) = +inf`；
  - 用例含 `β = 1` 退化为几何分布、`β = 2` 与 `β = 0.5` 的黄金值、望远镜求和
    `Σ_{k=0}^{40} pmf(k) = cdf(40)`、整数边界 `ppf(0.875) = 2` / `isf(0.125) = 2` 等台阶判据。

### Numbers

- 测试 **1243 × 4 后端**（`stats` 409）；四后端逐文件覆盖率均为 **8716/8716 = 100%**；
  变异 **885/885 KILLED**（新增 M848–M886 中 39 条有效点）；文档断言 0 失败；展示页 63 项；
  打包 **408 条目 / 846.1 KB**。

## [0.5.29] - 2026-12-22

分布函数线的第三十步：Yule–Simon 分布与 Tukey lambda 分布。

### Added

- **`stats.dist_yule_simon`**：`yule_simon_pmf` / `yule_simon_logpmf` / `yule_simon_cdf` /
  `yule_simon_logcdf` / `yule_simon_sf` / `yule_simon_logsf` / `yule_simon_ppf` /
  `yule_simon_isf`（形状 `alpha > 0`，支撑 `{1, 2, 3, ...}`，无穷）。
  - 望远镜恒等式 `α B(j, α+1) = B(j, α) - B(j+1, α)` 使质量函数成为差的通项：
    `pmf(k) = α B(k, α+1)`，而部分和与上尾都有闭式，**不做逐项求和**；
  - `sf(k) = α B(k+1, α)` 直接在对数域成型（`ln α + lnΓ(k+1) + lnΓ(α) - lnΓ(k+α+1)`），
    `cdf = -expm1(log sf)`、`logcdf = log1mexp(log sf)`，两端都不写 `1 - exp(...)`；
  - `ppf` / `isf` 的判据全部在 `sf` 的对数域比较（`log sf(k) <= ln q`），
    `q` 极小时不因下溢丢精度；端点 `ppf(0) = isf(1) = 1`、`ppf(1) = isf(0) = +inf`；
  - 用例断言望远镜恒等式 `pmf(k) = sf(k-1) - sf(k)`、`cdf + sf = 1`、
    非整数点零质量、以及 `ppf` / `isf` 的台阶判据（边界点均避开精确等值以避免浮点摇摆）。
- **`stats.dist_tukey_lambda`**：`tukey_lambda_pdf` / `tukey_lambda_logpdf` /
  `tukey_lambda_cdf` / `tukey_lambda_logcdf` / `tukey_lambda_sf` / `tukey_lambda_logsf` /
  `tukey_lambda_ppf` / `tukey_lambda_isf`（`lambda` 为任意实数）。
  - 分位闭式 `Q(q) = (q^λ - (1-q)^λ) / λ`（`λ = 0` 时为 `ln(q/(1-q))`，即逻辑分布）；
  - `Q` 关于 `q = 1/2` 反对称，故 `sf(x) = cdf(-x)`、`isf(q) = -ppf(q)`，两条尾部互为镜像；
  - 支撑随 `λ` 变化：`λ > 0` 为 `[-1/λ, 1/λ]`（区间外密度 0、`cdf` 取端点值），
    `λ ≤ 0` 为全体实数；`cdf` 无闭式，在 `q ∈ [0, 1]` 上对 `Q(q) = x` 定长二分（100 次）；
  - `pdf = 1 / Q'(q)`（`Q'(q) = q^(λ-1) + (1-q)^(λ-1)`，`λ = 0` 时 `1/q + 1/(1-q)`），
    端点与支撑外按钳位取 0；
  - 六个 `λ` 无约束的入口不声明 `raise`，`ppf` / `isf` 保留 `q ∈ [0, 1]` 的范围校验。

### Numbers

- 测试 **1227 × 4 后端**（`stats` 393）；四后端逐文件覆盖率均为 **8611/8611 = 100%**；
  变异 **846/846 KILLED**（新增 M810–M847）；文档断言 0 失败；展示页 63 项；
  打包 **404 条目 / 837.8 KB**。

## [0.5.28] - 2026-12-18

分布函数线的第二十九步：Erlang 分布与对数级数分布。

### Added

- **`stats.dist_erlang`**：`erlang_pdf` / `erlang_logpdf` / `erlang_cdf` / `erlang_logcdf` /
  `erlang_sf` / `erlang_logsf` / `erlang_ppf` / `erlang_isf`
  （整数形状 `k >= 1`、尺度 `theta > 0`，即 `k` 个独立 `Exp(theta)` 之和）。
  - 八个入口全部委托 `gamma_*`，本模块只承担形状的整数契约：
    `k = 2.5` 这类半整数在入口处抛 `InvalidArgument`，不靠下游的 `shape > 0` 兜底；
  - 数值细节与 `dist_gamma.mbt` 逐位同源（`cdf = P(k, x/theta)`、`sf = Q(k, x/theta)`、
    分位倍增 + 二分），同参数下与 `gamma_*` 逐点相等；
  - `k = 1` 退化为 `Exp(1/theta)`，测试中与 `exponential_*` 互校。
- **`stats.dist_logseries`**：`logseries_pmf` / `logseries_logpmf` / `logseries_cdf` /
  `logseries_logcdf` / `logseries_sf` / `logseries_logsf` / `logseries_ppf` /
  `logseries_isf`（`0 < p < 1`，支撑 `{1, 2, 3, ...}`，无穷）。
  - `pmf(k) = -p^k / (k ln(1 - p))`，`logpmf = k ln p - ln k - ln(-ln(1 - p))`，
    `ln(1 - p)` 一律走 `log1p(-p)`；
  - `cdf` 的部分和按 `p^j / j` 的递推比 `p*j/(j+1)` 累加、不做逐项幂运算，
    累计到归一化常数后提前收束，代价是 `O(min(k, 收敛长度))`；
  - `sf` 从 `floor(x) + 1` 起直接累加上尾（相对精度 1e-17），不写 `1 - cdf`；
  - `ppf(q)` 单次前向扫描，`isf(q)` 先倍增上界再在整数上二分，两者端点分别为
    `ppf(0) = 1` / `ppf(1) = +inf` / `isf(0) = +inf` / `isf(1) = 1`；
  - 有用例断言同一 `p` 下 `cdf(k) + sf(k) = 1`、`ppf` / `isf` 的台阶判据，
    以及非整数点的零质量口径。

### Numbers

- 测试 **1211 × 4 后端**（`stats` 377）；四后端逐文件覆盖率均为 **8511/8511 = 100 percent**；
  变异 **808/808 KILLED**（新增 M775–M809）；文档断言 0 失败；展示页 63 项；
  打包 400 条目 / 829.3 KB。

## [0.5.27] - 2026-12-18

分布函数线的第二十八步：Wigner 半圆分布与 Benford 分布。

### Added

- **`stats.dist_wigner_semicircle`**：`wigner_semicircle_pdf` / `wigner_semicircle_logpdf` /
  `wigner_semicircle_cdf` / `wigner_semicircle_logcdf` / `wigner_semicircle_sf` /
  `wigner_semicircle_logsf` / `wigner_semicircle_ppf` / `wigner_semicircle_isf`
  （`R > 0`，支撑 `[-R, R]`，随机矩阵理论的半圆律）。
  - `logpdf = ln(2 / (pi R^2)) + ln(R^2 - x^2) / 2`，`pdf` 由它取一次 `exp`：
    支撑两端由 `ln 0` 自然取到 `-inf`，不写 `sqrt(0)` 的除法；
  - `cdf = 1/2 + (x sqrt(R^2 - x^2) + R^2 asin(x / R)) / (pi R^2)`；
    `sf` 用 `acos` 的倒数形式 `(R^2 acos(x / R) - x sqrt(R^2 - x^2)) / (pi R^2)`，
    不与 `1/2` 相消，也不写 `1 - cdf`；
  - `ppf` / `isf` 没有闭式，在 `[-R, R]` 上定长 100 次二分，端点分别落到 `-R` 与 `R`；
  - 有用例断言 `cdf(-x) = sf(x)`、`cdf(x) + cdf(-x) = 1`，并在 `R = 2.5` 上覆盖非单位半径。
- **`stats.dist_benford`**：`benford_pmf` / `benford_logpmf` / `benford_cdf` /
  `benford_logcdf` / `benford_sf` / `benford_logsf` / `benford_ppf` / `benford_isf`
  （取值集 `{1, ..., 9}`，无参数）。
  - `pmf(k) = log10(1 + 1/k)`，`logpmf = ln(ln(1 + 1/k)) - ln(ln 10)`，只在整数点非零；
  - `cdf(x) = log10(k + 1)`、`sf(x) = log10(10 / (k + 1))`，`k = floor(x)`，
    两条尾各自直算，右端不相消；
  - `ppf(p) = ceil(10^p - 1)`、`isf(p) = ceil(10 / 10^p - 1)` 闭式取整并钳到 `[1, 9]`，
    `isf` 不经过 `10^(1 - p)`；
  - 六个无参入口不声明 `raise`（没有可抛错的入参），`ppf` / `isf` 保留 `p` 的范围校验。

### Numbers

- 测试 **1199 × 4 后端**（`stats` 365）；四后端逐文件覆盖率均为 **8431/8431 = 100%**；
  变异 **773/773 KILLED**（新增 M743–M774）；文档断言 0 失败；展示页 63 项；
  打包 396 条目 / 820.7 KB。

## [0.5.26] - 2026-12-18

分布函数线的第二十七步：卡方（Chi）分布与折合正态分布。

### Added

- **`stats.dist_chi`**：`chi_pdf` / `chi_logpdf` / `chi_cdf` / `chi_logcdf` / `chi_sf` /
  `chi_logsf` / `chi_ppf` / `chi_isf`（`k > 0`，支撑 `x >= 0`）。
  - `Chi(k)` 是 `k` 个独立标准正态的模长，即 `chi2(k)` 的平方根：`logpdf` 直接写成
    `(1 - k/2) ln 2 + (k - 1) ln x - x^2 / 2 - ln Gamma(k/2)`，`pdf` 由它取一次 `exp`，
    不走 `2 x f_chi2(x^2)` 的乘积；
  - 四个尾量整体委托 `chi2_*` 于 `x^2`，两侧各走一次卡方的上下尾，互不相减；
  - `ppf` / `isf` 取 `chi2_ppf` / `chi2_isf` 的非负根；
  - `x = 0` 处 `(k - 1) ln x` 是 `0 * -inf`，按 `k > 1` / `k = 1` / `k < 1` 三支分别给
    `-inf` / `ln sqrt(2/pi)` / `+inf`；
  - 有用例逐点比对 `k = 1` 与 `half_normal`、`k = 2` 与 `rayleigh`、`k = 3` 与 `maxwell`。
- **`stats.dist_folded_normal`**：`folded_normal_pdf` / `folded_normal_logpdf` /
  `folded_normal_cdf` / `folded_normal_logcdf` / `folded_normal_sf` / `folded_normal_logsf` /
  `folded_normal_ppf` / `folded_normal_isf`（`sigma > 0`，`mu` 任意实数，支撑 `x >= 0`）。
  - `pdf` 是同一标准正态密度在 `x` 与 `-x` 处的两点和（两次委托 `gaussian_pdf`），
    `logpdf` 在对数域合并两项；
  - `cdf = Phi((x - mu)/sigma) - Phi((-x - mu)/sigma)`，即落在 `[-x, x]` 内的概率，
    `sf` 是两侧尾相加（`Phi((mu - x)/sigma)` 一侧的上尾 + `Phi((-x - mu)/sigma)`），
    不写 `1 - cdf`；
  - `ppf` / `isf` 没有闭式，用「倍增找上界 + 定长二分」分别在 `cdf` / `sf` 上求根；
  - `mu = 0` 时逐点比对 `half_normal_*`，并有用例断言 `mu` 与 `-mu` 给出同一分布；
  - 负 `x` 按本仓半正态的同一口径夹到 0，取右极限。

### Numbers

- 测试 **1185 × 4 后端**（`stats` 351）；四后端逐文件覆盖率均为 **8343/8343 = 100%**；
  变异 **741/741 KILLED**（新增 M711–M742）；文档断言 0 失败；展示页 63 项；
  打包 392 条目 / 812.8 KB。

## [0.5.25] - 2026-12-18

分布函数线的第二十六步：反正弦分布与 Topp–Leone 分布。

### Added

- **`stats.dist_arcsine`**：`arcsine_pdf` / `arcsine_logpdf` / `arcsine_cdf` / `arcsine_logcdf` /
  `arcsine_sf` / `arcsine_logsf` / `arcsine_ppf` / `arcsine_isf`（`a < b`，支撑取开区间 `(a, b)`）。
  - 密度只在开支撑上非零：`pdf = 1 / (pi sqrt((x - a)(b - x)))`，两端按 U 形发散，
    故 `x <= a` 与 `x >= b` 直接取 `0` / `-inf`，不做 `sqrt(0)` 的除法；
  - `cdf = 2 asin(sqrt((x - a) / (b - a))) / pi`，`sf` 换一端同形（`b - x`），
    两尾各自 `asin`，不写 `1 - cdf`；
  - 分位用 `a + (b - a)(1 - cos(pi p)) / 2` 与 `a + (b - a)(1 + cos(pi p)) / 2`：
    `1 ∓ cos` 在 `p = 0, 1` 处精确落到端点，不用 `sin²` 形式；
  - 有用例把 `cdf` / `sf` 与 `Beta(1/2, 1/2)` 的仿射像逐点比对。
- **`stats.dist_topp_leone`**：`topp_leone_pdf` / `topp_leone_logpdf` / `topp_leone_cdf` /
  `topp_leone_logcdf` / `topp_leone_sf` / `topp_leone_logsf` / `topp_leone_ppf` /
  `topp_leone_isf`（`a > 0`，支撑 `[0, 1]`）。
  - `cdf = (x(2 - x))^a`、`logcdf = a(ln x + ln(2 - x))`，令 `t = (1 - x)²` 则
    `sf = -expm1(a log1p(-t))`、`logsf = log1mexp(a log1p(-t))`，四个尾量共用一条通路；
  - `logpdf = ln(2a) + (a - 1)(ln x + ln(2 - x)) + log1p(-x)`；`x = 0` 处 `(a - 1) ln 0` 是
    `0 * -inf`，按 `a > 1` / `a = 1` / `a < 1` 三支分别给 `-inf` / `ln 2` / `+inf`；
  - `ppf(p) = -expm1(log1p(-p^(1/a)) / 2)`、`isf(p) = -expm1(log1p(-exp(log1p(-p) / a)) / 2)`，
    两端 `expm1` 保左端精度。

### Numbers

- 测试 **1170 × 4 后端**（`stats` 336）；四后端逐文件覆盖率均为 **8252/8252 = 100%**；
  变异 **709/709 KILLED**（新增 M679–M710）；文档断言 0 失败；展示页 63 项；
  打包 388 条目 / 803.6 KB。

## [0.5.24] - 2026-12-18

分布函数线的第二十五步：逆 Gamma 分布与逆卡方分布。

### Added

- **`stats.dist_inverse_gamma`**：`inverse_gamma_pdf` / `inverse_gamma_logpdf` /
  `inverse_gamma_cdf` / `inverse_gamma_logcdf` / `inverse_gamma_sf` / `inverse_gamma_logsf` /
  `inverse_gamma_ppf` / `inverse_gamma_isf`（`alpha > 0`、`beta > 0`，支撑 `x > 0`）。
  - 若 `Y ~ Gamma(alpha, 1)`，则 `beta / Y ~ InvGamma(alpha, beta)`：`cdf = Q(alpha, beta / x)`、
    `sf = P(alpha, beta / x)`，两侧各走一侧不完全 Gamma（`gamma_sf` / `gamma_cdf`），
    不写 `1 - cdf`；
  - `logpdf = alpha ln beta - ln Gamma(alpha) - (alpha + 1) ln x - beta / x`，先在对数域成型再取
    一次 `exp`，`beta^alpha` 不在中间步骤溢出；
  - `ppf(p) = beta / gamma_isf(p, alpha, 1)`、`isf(p) = beta / gamma_ppf(p, alpha, 1)`：
    两侧各用一侧的 Gamma 分位，`p -> 1` 时不做 `1 - p` 的相消；
  - 有用例把 cdf / sf 与 `gamma_sf` / `gamma_cdf` 在 `beta / x` 上逐点对齐。
- **`stats.dist_inverse_chi2`**：`inverse_chi2_pdf` / `inverse_chi2_logpdf` /
  `inverse_chi2_cdf` / `inverse_chi2_logcdf` / `inverse_chi2_sf` / `inverse_chi2_logsf` /
  `inverse_chi2_ppf` / `inverse_chi2_isf`（自由度 `k > 0`，支撑 `x > 0`）。
  - `InvChi2(k) = InvGamma(k / 2, 1 / 2)`，八个入口整体委托，委托关系有用例逐入口逐位比对；
  - 另有 k = 1 的用例，锁住「小于 1 的自由度必须被接受」——该分支由变异存活反证后补上。

### Numbers

- 测试 **1159 × 4 后端**（`stats` 325）；四后端逐文件覆盖率均为 **8165/8165 = 100%**；
  变异 **677/677 KILLED**（新增 M647–M678）；文档断言 0 失败；展示页 63 项；
  打包 384 条目 / 796.1 KB。

## [0.5.23] - 2026-12-18

分布函数线的第二十四步：半柯西分布与 Lévy 分布。

### Added

- **`stats.dist_half_cauchy`**：`half_cauchy_pdf` / `half_cauchy_logpdf` / `half_cauchy_cdf` /
  `half_cauchy_logcdf` / `half_cauchy_sf` / `half_cauchy_logsf` / `half_cauchy_ppf` /
  `half_cauchy_isf`（尺度 `sigma > 0`，支撑 `[0, +inf)`）。
  - `cdf = 2 atan(x / sigma) / pi`、`sf = 2 atan(sigma / x) / pi`：上尾取倒数形式，
    与 `cdf` 不共享 `1 - cdf` 的相消；`x < 0` 由钳位取到 `x = 0` 的右极限；
  - `logpdf = ln(2 / (pi sigma)) - log1p((x / sigma)^2)`；
  - `ppf(p) = sigma tan(pi p / 2)`、`isf(p) = sigma / tan(pi p / 2)`；`p = 1` 与 `p = 0` 显式返回
    `+inf` / `0`（`tan(pi/2)` 在双精度只到 1.6e16，`isf(1)` 会退化成 9.2e-17 而非精确 0）；
  - 有用例把 `cdf` / `pdf` / `sf` 与 `Cauchy(0, sigma)` 的一半质量逐点对齐。
- **`stats.dist_levy`**：`levy_pdf` / `levy_logpdf` / `levy_cdf` / `levy_logcdf` / `levy_sf` /
  `levy_logsf` / `levy_ppf` / `levy_isf`（位置 `mu`、尺度 `c > 0`，支撑 `x > mu`）。
  - 记 `z = sqrt(c / (2 (x - mu)))`：`cdf = erfc(z)`、`sf = erf(z)`——上尾直接取 `erf`，
    不写 `1 - cdf`；
  - `logpdf = ln(c / (2 pi)) / 2 - c / (2 (x - mu)) - 1.5 ln(x - mu)`；
  - `ppf(p) = mu + c / Phi^-1(p / 2)^2`、`isf(p) = mu + c / Phi^-1((1 + p) / 2)^2`：
    上侧用 `(1 + p)` 而非 `1 - p`，`p -> 0` 时无相消；两端显式返回 `mu` 与 `+inf`；
  - 分位与 `cdf` / `sf` 互为往返，用例覆盖 `p = 0.05 … 0.95` 五点。

### Numbers

- 测试 **1147 × 4 后端**（`stats` 313）；四后端逐文件覆盖率均为 **8113/8113 = 100%**；
  变异 **645/645 KILLED**（新增 M615–M646）；文档断言 0 失败；展示页 63 项。

## [0.5.22] - 2026-12-18

分布函数线的第二十三步：标准柯西分布与幂分布。

### Added

- **`stats.dist_cauchy`**：`cauchy_pdf` / `cauchy_logpdf` / `cauchy_cdf` / `cauchy_logcdf` /
  `cauchy_sf` / `cauchy_logsf` / `cauchy_ppf` / `cauchy_isf`（位置 `mu`、尺度 `sigma > 0`）。
  - 记 `z = (x - mu) / sigma`：`z < 0` 时 `cdf = atan(-1/z) / pi`，`z >= 0` 时
    `cdf = 1 - atan(1/z) / pi`（`z = 0` 由 `1/0 = inf`、`atan(inf) = pi/2` 自然给 `1/2`），
    `sf` 取对称写法；尾部不做 `0.5 +- atan(z) / pi` 的相消（与 `log_cauchy` 同一手法）；
  - `logpdf = -ln(pi sigma) - log1p(z^2)`；
  - `ppf(p) = mu + sigma tan(pi (p - 1/2))`、`isf` 取反号，`p = 0` / `p = 1` 显式返回 `-inf` / `+inf`
    （`tan` 的浮点极点只到 1.6e16，不能当作无穷）；
  - 有用例逐点比对 `Cauchy(0, 1)` 与 `student_*(., df = 1)`：cdf / sf / pdf / ppf 四路一致。
- **`stats.dist_power`**：`power_pdf` / `power_logpdf` / `power_cdf` / `power_logcdf` /
  `power_sf` / `power_logsf` / `power_ppf` / `power_isf`（指数 `alpha > 0`，支撑 `(0, 1)`）。
  - `cdf = x^alpha`、`logcdf = alpha ln x`；`sf = -expm1(alpha ln x)`、`logsf = log1mexp(alpha ln x)`，
    上尾不写 `1 - cdf`；
  - `logpdf = ln alpha + (alpha - 1) ln x`，两端按 `alpha > 1` / `= 1` / `< 1` 三支取端点极限；
  - `ppf(p) = p^(1/alpha)`、`isf(p) = exp(log1p(-p) / alpha)`，`p -> 0` 一侧不丢有效位。

### Numbers

- 测试 **1136 × 4 后端**（`stats` 302）；四后端逐文件覆盖率均为 **8026/8026 = 100%**；
  变异 **613/613 KILLED**（新增 M583–M614）；文档断言 0 失败；展示页 63 项。

## [0.5.21] - 2026-12-18

分布函数线的第二十二步：广义极值分布（GEV）与 Logit-normal 分布。

### Added

- **`stats.dist_gev`**：`gev_pdf` / `gev_logpdf` / `gev_cdf` / `gev_logcdf` / `gev_sf` /
  `gev_logsf` / `gev_ppf` / `gev_isf`（位置 `mu`、尺度 `sigma > 0`、形状 `xi` 有限）。
  - 记 `z = (x - mu) / sigma`、`t = 1 + xi z`：`logcdf = -t^(-1/xi)`，`cdf = exp(logcdf)`、
    `logsf = log1mexp(logcdf)`、`sf = -expm1(logcdf)`，四个尾量共用同一核，上尾不写 `1 - cdf`；
  - 支撑由 `t > 0` 给出：`xi > 0` 时下界 `mu - sigma / xi`、`xi < 0` 时上界 `mu - sigma / xi`，
    界外按方向取 `0 / 1` 与 `-inf / 0`；
  - `xi = 0` 单独成支，退化为 Gumbel，有用例逐点比对 `gumbel_cdf` / `gumbel_sf` / `gumbel_pdf` /
    `gumbel_ppf` / `gumbel_isf`；
  - `logpdf = -ln sigma + (-1/xi - 1) ln t - t^(-1/xi)`；
  - `ppf(p) = mu + sigma expm1(-xi ln(-ln p)) / xi`，`isf` 用 `-log1p(-p)` 代替 `-ln(1 - p)`，
    `p -> 0` 一侧不丢有效位。
- **`stats.dist_logit_normal`**：`logit_normal_pdf` / `logit_normal_logpdf` /
  `logit_normal_cdf` / `logit_normal_logcdf` / `logit_normal_sf` / `logit_normal_logsf` /
  `logit_normal_ppf` / `logit_normal_isf`（位置 `mu`、尺度 `sigma > 0`，支撑 `0 < x < 1`）。
  - 记 `z = ln x - ln(1 - x)`：四个尾量整体委托 `gaussian_cdf` / `gaussian_logcdf` /
    `gaussian_sf` / `gaussian_logsf`，正态路径的尾部精度原样继承；
  - `ln(1 - x)` 一律写成 `log1p(-x)`，`x -> 1` 一侧不丢有效位；
  - `logpdf = gaussian_logpdf(z, mu, sigma) - ln x - ln(1 - x)`，雅可比项 `1 / (x (1 - x))`
    进入对数域后只做两次减法；
  - `ppf(p) = 1 / (1 + exp(-gaussian_ppf(p)))`，`isf` 由 `gaussian_isf` 对称取得，
    避开 `1 - p` 相消；`p = 0.5` 时回到 `logistic(mu)`（有用例）。

### Numbers

- 测试 **1125 × 4 后端**（`stats` 291）；四后端逐文件覆盖率均为 **7939/7939 = 100%**；
  变异 **581/581 KILLED**（新增 M553–M582）；文档断言 0 失败；展示页 63 项。

## [0.5.20] - 2026-12-18

分布函数线的第二十一步：Nakagami-m 与 Burr XII 分布。

### Added

- **`stats.dist_nakagami`**：`nakagami_pdf` / `nakagami_logpdf` / `nakagami_cdf` /
  `nakagami_logcdf` / `nakagami_sf` / `nakagami_logsf` / `nakagami_ppf` / `nakagami_isf`
  （形状 `m >= 1/2`、功率 `omega > 0`，支撑 `x >= 0`）。
  - 记 `t = m x^2 / omega`：四个尾量直接委托 `gamma_cdf` / `gamma_logcdf` / `gamma_sf` /
    `gamma_logsf` 在 `scale = 1` 上的实现；`Maxwell(sigma)` 恰为 `Nakagami(3/2, 3 sigma^2)`，
    两条路径逐位同源（有用例逐点比对 cdf / sf / logcdf / logsf / ppf）；
  - `logpdf = ln 2 + m ln m - ln Gamma(m) - m ln omega + (2m - 1) ln x - m x^2 / omega`，
    `pdf` 由该式取指数；`m = 1/2` 时 `x = 0` 处密度停在归一化常数 `sqrt(2 / (pi omega))`，
    `m > 1/2` 时为 `0` / `-inf`；
  - `ppf(p) = sqrt(omega / m * Gamma_ppf(p, m, 1))`、`isf` 同理，端点 `0` / `+inf`。
- **`stats.dist_burr`**：`burr_pdf` / `burr_logpdf` / `burr_cdf` / `burr_logcdf` /
  `burr_sf` / `burr_logsf` / `burr_ppf` / `burr_isf`（`c > 0`、`k > 0`，支撑 `x > 0`）。
  - 记 `w = log1p(x^c)`：`logsf = -k w`、`sf = exp(logsf)`、`cdf = -expm1(logsf)`、
    `logcdf = log1mexp(logsf)`，两端都不写 `1 - cdf` / `1 - sf`，尾部小量不丢有效位；
  - `logpdf = ln k + ln c + (c - 1) ln x - (k + 1) w`，`x -> 0+` 时按 `c > 1` / `c = 1` / `c < 1`
    三支取 `-inf` / `ln k` / `+inf`；
  - `ppf(p) = (expm1(-log1p(-p) / k))^(1/c)`、`isf(p) = (expm1(-ln p / k))^(1/c)`，
    两侧的 `expm1` 分别保住 `p -> 0` 与 `p -> 1` 的精度。

### Numbers

- 测试 **1114 × 4 后端**（`stats` 280）；四后端逐文件覆盖率均为 **7833/7833 = 100%**；
  变异 **551/551 KILLED**（新增 M521–M552）；文档断言 0 失败；展示页 63 项。

## [0.5.19] - 2026-12-18

分布函数线的第二十步：Maxwell 与对数 Cauchy 分布。

### Added

- **`stats.dist_maxwell`**：`maxwell_pdf` / `maxwell_logpdf` / `maxwell_cdf` /
  `maxwell_logcdf` / `maxwell_sf` / `maxwell_logsf` / `maxwell_ppf` / `maxwell_isf`
  （尺度 `sigma > 0`，支撑 `x >= 0`）。
  - `s = x / sigma` 时 `s^2` 就是 `chi2(3)`（即 `Gamma(3/2, 2)`），四个尾量直接委托
    `gamma_cdf` / `gamma_logcdf` / `gamma_sf` / `gamma_logsf`，与卡方路径逐位同源；
  - `pdf = sqrt(2/pi) s^2 exp(-s^2/2) / sigma`、`logpdf = ln(2/pi)/2 + 2 ln s - s^2/2 - ln sigma`，
    `logpdf` 不经过 `exp`，`x = 0` 处为 `-inf`；
  - `ppf(p) = sigma sqrt(gamma_ppf(p, 3/2, 2))`、`isf(p) = sigma sqrt(gamma_isf(p, 3/2, 2))`，
    端点 `0` / `+inf`。
- **`stats.dist_log_cauchy`**：`log_cauchy_pdf` / `log_cauchy_logpdf` / `log_cauchy_cdf` /
  `log_cauchy_logcdf` / `log_cauchy_sf` / `log_cauchy_logsf` / `log_cauchy_ppf` /
  `log_cauchy_isf`（位置 `mu`、尺度 `sigma > 0`，支撑 `x > 0`）。
  - `z = (ln x - mu) / sigma`：`z < 0` 时 `cdf = atan(-1/z)/pi`、`z >= 0` 时
    `cdf = 1 - atan(1/z)/pi`，`sf` 对称；两端都不做 `0.5 ± atan(z)/pi` 的相消，
    尾部相对误差不放大；
  - `logcdf` / `logsf` 直接对已是相对准确的小量取对数；
  - `pdf = 1 / (x pi sigma (1 + z^2))`、`logpdf = -ln x - ln(pi sigma) - log1p(z^2)`；
  - `ppf(p) = exp(mu + sigma tan(pi (p - 1/2)))`、`isf(p) = exp(mu - sigma tan(pi (p - 1/2)))`，
    `p = 1` 一侧由 `exp` 上溢得到 `+inf`；
  - `x <= 0` 时密度与下尾取 0，`logpdf` / `logcdf` 返回 `-inf`，`sf` 返回 1。

### Numbers

- 测试 **1103 × 4 后端**（`stats` 269）；四后端逐文件覆盖率均为 **7745/7745 = 100%**；
  变异 **519/519 KILLED**（新增 M492–M520）；文档断言 0 失败；展示页 63 项。

## [0.5.18] - 2026-12-18

分布函数线的第十九步：半正态与广义 Pareto 分布。

### Added

- **`stats.dist_half_normal`**：`half_normal_pdf` / `half_normal_logpdf` /
  `half_normal_cdf` / `half_normal_logcdf` / `half_normal_sf` / `half_normal_logsf` /
  `half_normal_ppf` / `half_normal_isf`（尺度 `sigma > 0`，支撑 `x >= 0`）。
  - 记 `u = x / sigma`：`cdf = erf(u / sqrt 2)`、`sf = erfc(u / sqrt 2)`，两侧各走一次
    `maths.erf` / `maths.erfc`（1 ulp），互不相减；
  - `logcdf = ln(erf(u / sqrt 2))`、`logsf = ln(erfc(u / sqrt 2))`；`u > 39.6` 时 `erfc`
    下溢为 0、`logsf` 返回 `-inf`，与 `gaussian_logsf` 同一口径；
  - `pdf = sqrt(2 / pi) / sigma * exp(-u^2 / 2)`、`logpdf = ln(2 / pi) / 2 - ln sigma - u^2 / 2`，
    `logpdf` 不经过 `exp`；
  - `ppf(p) = -sigma Phi^-1((1 - p) / 2)`、`isf(p) = -sigma Phi^-1(p / 2)`，复用
    `_gauss_ppf_std`；取上尾形式，`p -> 1` 时 `(1 - p) / 2` 仍保持满精度。
- **`stats.dist_genpareto`**：`genpareto_pdf` / `genpareto_logpdf` / `genpareto_cdf` /
  `genpareto_logcdf` / `genpareto_sf` / `genpareto_logsf` / `genpareto_ppf` /
  `genpareto_isf`（形状 `xi` 任意、尺度 `sigma > 0`）。
  - 支撑按 `xi` 分三支：`xi > 0` 为 `[0, +inf)`、`xi = 0` 退化为 `Exp(1 / sigma)`、
    `xi < 0` 为 `[0, -sigma / xi]`；
  - 记 `t = xi x / sigma`、`H = -log1p(t) / xi`（`xi = 0` 时 `H = -x / sigma`），
    `logsf = H`、`sf = exp H`、`cdf = -expm1 H`、`logcdf = ln(-expm1 H)`，
    `logpdf = (xi + 1) H - ln sigma`，四个尾量同源，两侧都不写 `1 - cdf`；
  - `ppf(p) = sigma ((1 - p)^(-xi) - 1) / xi`、`isf(p) = sigma (p^(-xi) - 1) / xi`，
    两式都收在 `expm1` 上，端点由 `ln 0 = -inf` 自然落到 `+inf` 或上界；
  - 支撑外分下界与上界两种取值；上界本身不判外，由 `log1p(-1) = -inf` 取到极限；
    `xi` 为 NaN 时抛 `InvalidArgument`。

### Numbers

- 测试 **1093 × 4 后端**（`stats` 259）；四后端逐文件覆盖率均为 **7668/7668 = 100%**；
  变异 **490/490 KILLED**（新增 M463–M491）；文档断言 0 失败；展示页 63 项。

## [0.5.17] - 2026-12-18

分布函数线的第十八步：半逻辑与对数均匀分布。

### Added

- **`stats.dist_half_logistic`**：`half_logistic_pdf` / `half_logistic_logpdf` /
  `half_logistic_cdf` / `half_logistic_logcdf` / `half_logistic_sf` / `half_logistic_logsf` /
  `half_logistic_ppf` / `half_logistic_isf`（尺度 `sigma > 0`，支撑 `x >= 0`）。
  - 记 `u = x / sigma`、`e = exp(-u)`：`sf = 2 e / (1 + e)`、`logsf = ln 2 - u - log1p(e)`，
    右尾不做相减；
  - `cdf = -expm1(logsf)`、`logcdf = ln(-expm1(logsf))` 与 `logsf` 同源，左端 `cdf ≈ u / 2` 不丢有效位；
  - `pdf = 2 e / (sigma (1 + e)^2)` 取的是 `0.5/σ · sech²(u/2)` 的等价形式，`u` 很大时 `e` 下溢到 0，
    密度自然退到 0，不出现 `0 · inf`；
  - `ppf(p) = sigma (log1p p - log1p(-p))`、`isf(p) = sigma (ln(2 - p) - ln p)`，端点 `0` / `+inf`；
  - 支撑外由 `_half_logistic_clamp` 夹到 0；与逻辑分布的差别只在支撑（半逻辑是逻辑分布取绝对值），
    因此没有位置参数，`cdf` 也不是两支形式。
- **`stats.dist_log_uniform`**：`log_uniform_pdf` / `log_uniform_logpdf` / `log_uniform_cdf` /
  `log_uniform_logcdf` / `log_uniform_sf` / `log_uniform_logsf` / `log_uniform_ppf` /
  `log_uniform_isf`（支撑 `0 < a < b`，取值域为闭区间 `[a, b]`）。
  - 记 `L = ln(b/a)`：`cdf = log1p((x - a)/a) / L`、`sf = log1p((b - x)/x) / L`，两侧都不写 `1 - cdf`，
    贴近端点时由 `log1p` 保住有效位；
  - `logcdf = ln(log1p((x - a)/a)) - ln L`、`logsf = ln(log1p((b - x)/x)) - ln L`；
  - `ppf(p) = a exp(p L)`、`isf(p) = b exp(-p L)`，端点精确取到 `a` / `b`，中位数是几何平均；
  - 区间外 `pdf = 0`、`logpdf = -inf`，与 `uniform` 的支撑口径一致；`L` 只算一次，六个入口共用。

### Numbers

- 测试 **1082 × 4 后端**（`stats` 248）；四后端逐文件覆盖率均为 **7571/7571 = 100%**；
  变异 **461/461 KILLED**（新增 M438–M462）；文档断言 0 失败；展示页 63 项。

## [0.5.16] - 2026-12-17

分布函数线的第十七步：Beta prime（倒 Beta）与 Gompertz 分布。

### Added

- **`stats.dist_beta_prime`**：`beta_prime_pdf` / `beta_prime_logpdf` / `beta_prime_cdf` /
  `beta_prime_logcdf` / `beta_prime_sf` / `beta_prime_logsf` / `beta_prime_ppf` /
  `beta_prime_isf`（两个形状 `a > 0`、`b > 0`，支撑 `x > 0`）。
  - 记 `z = x / (1 + x)`：`cdf = I_z(a, b)`、`sf = I_{1-z}(b, a)`，右尾走补参数的不完全 Beta，
    不写 `1 - cdf`；`logcdf` / `logsf` 取对应 `I` 的对数，`I` 下溢到 0 时返回 `-inf`；
  - `pdf = x^(a-1) (1+x)^(-a-b) / B(a,b)`，`logpdf = (a-1) ln x - (a+b) log1p x - ln B`，
    `ln B` 由 `lnΓ` 组合，形状很大时不下溢；
  - `ppf(p) = y / (1 - y)`、`isf(p) = (1 - y) / y`，`y` 由 `maths.beta_inc_inv` 二分求根得到；
  - 支撑外 `x < 0` 由 `_beta_prime_clamp` 夹到 0，取左端点极限。
- **`stats.dist_gompertz`**：`gompertz_pdf` / `gompertz_logpdf` / `gompertz_cdf` /
  `gompertz_logcdf` / `gompertz_sf` / `gompertz_logsf` / `gompertz_ppf` / `gompertz_isf`
  （率参数 `eta > 0`、尺度 `b > 0`，支撑 `x >= 0`）。
  - 记 `k = b / eta * expm1(eta x)`：`sf = exp(-k)`、`logsf = -k`，右尾不做相减；
  - `cdf = -expm1(-k)`、`logcdf = ln(-expm1(-k))`，`x` 很小时 `k ≈ b x` 不丢有效位；
  - `ppf(p) = log1p(-eta/b * log1p(-p)) / eta`、`isf(p) = log1p(-eta/b * ln p) / eta`，端点 `0` / `+inf`；
  - 与 Gumbel 无关：这里是线性率 `expm1` 的累积，不是极值分布；支撑外由 `_gompertz_clamp` 夹到 0。

### Numbers

- 测试 **1072 × 4 后端**（`stats` 238）；四后端逐文件覆盖率均为 **7485/7485 = 100%**；
  变异 **436/436 KILLED**（新增 M414–M437）；文档断言 0 失败；展示页 63 项。

## [0.5.15] - 2026-12-16

分布函数线的第十六步：Lomax（Pareto II 型）与对数逻辑（Fisk）分布。

### Added

- **`stats.dist_lomax`**：`lomax_pdf` / `lomax_logpdf` / `lomax_cdf` / `lomax_logcdf` /
  `lomax_sf` / `lomax_logsf` / `lomax_ppf` / `lomax_isf`
  （形状 `alpha > 0`、尺度 `lambda > 0`，支撑 `x >= 0`）。
  - 记 `L = log1p(x / lambda)`、`t = alpha L`：`sf = exp(-t)`、`logsf = -t`，右尾不做相减；
  - `cdf = -expm1(-t)`、`logcdf = ln(-expm1(-t))`，左端 `t` 很小时 `-expm1(-t) ≈ t` 不丢有效位；
    远右尾处 `ln` 退到 1e-16 的绝对精度，已在文档注释里写明不承诺相对精度；
  - `ppf(p) = lambda expm1(-log1p(-p)/alpha)`、`isf(p) = lambda expm1(-ln p / alpha)`，端点 `0` / `+inf`；
  - 与 Pareto I 型的差别只在尺度点：下界固定为 0，支撑外由 `_lomax_clamp` 夹到 0。
- **`stats.dist_log_logistic`**：`log_logistic_pdf` / `log_logistic_logpdf` / `log_logistic_cdf` /
  `log_logistic_logcdf` / `log_logistic_sf` / `log_logistic_logsf` / `log_logistic_ppf` /
  `log_logistic_isf`（尺度 `alpha > 0`、形状 `beta > 0`，支撑 `x > 0`）。
  - 记 `z = (x / alpha)^beta`：`cdf = -expm1(-log1p z)`、`sf = exp(-log1p z)`，右尾不做相减；
  - `logcdf = -log1p(1/z)`：`z` 很大时退化成 `-1/z`、很小时退化成 `ln z`，两端都不出现
    `ln(1 - 小数)` 的抵消，因此不需要按 `z` 分两支（与 Gumbel 的 `log1mexp` 同一取舍）；
  - `pdf` 用幂式 `beta/alpha * r^(beta-1) / (1+z)^2`，`x = 0` 处按 `beta` 的三种情形自然分派；
    `logpdf` 在 `x = 0` 只剩 `(beta-1) ln r`，`beta = 1` 的 `0 · (-inf)` 不在契约内（`pdf` 侧仍给 `1/alpha`）；
  - `ppf(p) = alpha (p/(1-p))^(1/beta)`、`isf(p) = alpha ((1-p)/p)^(1/beta)`，端点 `0` / `+inf`。

### Numbers

- 测试 **1062 × 4 后端**（`stats` 228）；四后端逐文件覆盖率均为 **7409/7409 = 100%**；
  变异 **412/412 KILLED**（新增 M393–M413）；文档断言 0 失败；展示页 63 项。

## [0.5.14] - 2026-12-16

分布函数线的第十五步：Kumaraswamy 与 Fréchet 分布。

### Added

- **`stats.dist_kumaraswamy`**：`kumaraswamy_pdf` / `kumaraswamy_logpdf` / `kumaraswamy_cdf` /
  `kumaraswamy_logcdf` / `kumaraswamy_sf` / `kumaraswamy_logsf` / `kumaraswamy_ppf` / `kumaraswamy_isf`
  （两个形状 `a > 0`、`b > 0`，支撑为开区间 `(0, 1)`）。
  - 记 `q = log1p(-x^a)`：`sf = exp(b q)`、`logsf = b q`，右尾不做相减；
  - `cdf = -expm1(b q)`、`logcdf = log1p(-exp(b q))`，左端用 `expm1`、右端用 `log1p` 保有效位；
  - `ppf(p) = (-expm1(log1p(-p)/b))^(1/a)`、`isf(p) = (-expm1(ln p / b))^(1/a)`，端点 `0` / `1`；
  - 支撑外由 `_kumaraswamy_clamp` 夹到 `[0, 1]`，取端点极限值而不是 `NaN`，不写第二组判定。
- **`stats.dist_frechet`**：`frechet_pdf` / `frechet_logpdf` / `frechet_cdf` / `frechet_logcdf` /
  `frechet_sf` / `frechet_logsf` / `frechet_ppf` / `frechet_isf`
  （形状 `alpha > 0`、尺度 `s > 0`，支撑 `x > 0`）。
  - 记 `r = x / s`、`t = r^(-alpha)`：`cdf = exp(-t)`、`logcdf = -t`，都是单次运算；
  - `sf = -expm1(-t)`、`logsf = ln(-expm1(-t))`，与 Weibull 互为倒置关系，同样只有一条 `expm1` 通路；
  - `pdf = alpha / s * r^(-1-alpha) * exp(-t)`、`ppf(p) = s (-ln p)^(-1/alpha)`、`isf(p) = s (-log1p(-p))^(-1/alpha)`；
  - `x <= 0` 按支撑外返回密度 0、`logpdf = -inf`、`cdf = 0`、`sf = 1`。

### Numbers

- 测试 **1052 × 4 后端**（`stats` 218）；四后端逐文件覆盖率均为 **7330/7330 = 100%**；
  变异 **391/391 KILLED**（新增 M372–M392）；文档断言 0 失败；展示页 63 项。

## [0.5.13] - 2026-12-16

分布函数线的第十四步：Weibull 与 Gumbel 分布。

### Added

- **`stats.dist_weibull`**：`weibull_pdf` / `weibull_logpdf` / `weibull_cdf` / `weibull_logcdf` /
  `weibull_sf` / `weibull_logsf` / `weibull_ppf` / `weibull_isf`
  （形状 `k > 0`、尺度 `lambda > 0`，支撑 `x >= 0`）。
  - 全程只用 `t = (x / lambda)^k`：`sf = exp(-t)`、`logsf = -t`，右尾不做相减；
  - `cdf = -expm1(-t)`、`logcdf = log1p(-exp(-t))`，`x = 40`（k = 1.5、lambda = 2）处 `logsf = -89.44` 仍精确；
  - `ppf(p) = lambda * (-log1p(-p))^(1/k)`、`isf(p) = lambda * (-ln p)^(1/k)`，端点 `0` / `+inf`；
  - `x = 0` 处按 `k > 1` 的极限取密度 0、`logpdf = -inf`（`k = 1` 的极限值 `1 / lambda` 不在契约内）。
- **`stats.dist_gumbel`**：`gumbel_pdf` / `gumbel_logpdf` / `gumbel_cdf` / `gumbel_logcdf` /
  `gumbel_sf` / `gumbel_logsf` / `gumbel_ppf` / `gumbel_isf`
  （位置 `mu` 无约束、尺度 `beta > 0`，支撑为全体实数）。
  - 记 `z = (x - mu) / beta`、`u = exp(-z)`：`pdf = u * exp(-u) / beta`、`logpdf = -z - u - ln beta`；
  - `cdf = exp(-u)`、`logcdf = -u`；`sf = -expm1(-u)`、`logsf = ln(-expm1(-u))`，
    `-expm1` 在 `u` 很小时仍保相对精度，因此不写「大小 `u` 分两支」的 `log1mexp` 防御分支；
  - `ppf(p) = mu - beta ln(-ln p)`、`isf(p) = mu - beta ln(-ln(1 - p))`，端点 `∓inf`。

### Numbers

- 测试 **1042 × 4 后端**（`stats` 208）；四后端逐文件覆盖率均为 **7244/7244 = 100%**；
  变异 **370/370 KILLED**（新增 M352–M371）；文档断言 0 失败；展示页 63 项。

## [0.5.12] - 2026-12-16

分布函数线的第十三步：Pareto（I 型）与 Rayleigh 分布。

### Added

- **`stats.dist_pareto`**：`pareto_pdf` / `pareto_logpdf` / `pareto_cdf` / `pareto_logcdf` /
  `pareto_sf` / `pareto_logsf` / `pareto_ppf` / `pareto_isf`
  （形状 `alpha > 0`、支撑下界 `xm > 0`，支撑 `x >= xm`）。
  - 尾部量统一走 `L = ln(x / xm)`：`sf = exp(-alpha * L)`、`logsf = -alpha * L`，不做 `1 - cdf`；
  - `cdf = -expm1(-alpha * L)`，`logcdf = log1p(-exp(-alpha * L))`，右尾退化为 `-exp(-alpha * L)`；
  - `ppf(p) = xm * exp(-log1p(-p) / alpha)`、`isf(p) = xm * exp(-ln p / alpha)`，
    端点分别取到 `xm` / `+inf` 与 `+inf` / `xm`；支撑外密度 0、`logpdf = -inf`、分布函数 0 / 1。
- **`stats.dist_rayleigh`**：`rayleigh_pdf` / `rayleigh_logpdf` / `rayleigh_cdf` /
  `rayleigh_logcdf` / `rayleigh_sf` / `rayleigh_logsf` / `rayleigh_ppf` / `rayleigh_isf`
  （尺度 `sigma > 0`，支撑 `x >= 0`）。
  - 全程只用 `t = x² / (2 sigma²)`：`sf = exp(-t)`、`logsf = -t`，右尾不经过相减；
  - `cdf = -expm1(-t)`，`logcdf = log1p(-exp(-t))`，`x = 20`（sigma = 2）处仍给出 `-1.93e-22`；
  - `ppf(p) = sigma * sqrt(-2 log1p(-p))`、`isf(p) = sigma * sqrt(-2 ln p)`，端点 `0` / `+inf`。

### Numbers

- 测试 **1032 × 4 后端**（`stats` 198）；四后端逐文件覆盖率均为 **7178/7178 = 100%**；
  变异 **350/350 KILLED**（新增 M331–M351）；文档断言 0 失败；展示页 63 项。

## [0.5.11] - 2026-12-16

分布函数线的第十二步：逆高斯（Wald）与逻辑分布。

### Added

- **`stats.dist_inverse_gaussian`**：`inverse_gaussian_pdf` / `inverse_gaussian_logpdf` /
  `inverse_gaussian_cdf` / `inverse_gaussian_logcdf` / `inverse_gaussian_sf` /
  `inverse_gaussian_logsf` / `inverse_gaussian_ppf` / `inverse_gaussian_isf`
  （均值 `mu > 0`、形状 `lambda > 0`，支撑 `x > 0`）。
  - `cdf(x) = Phi(u) + exp(2λ/μ)·Phi(-v)`，`u = sqrt(λ/x)(x/μ − 1)`、`v = sqrt(λ/x)(x/μ + 1)`；
    第二项在左尾与第一项同阶，不能省，也不做 `1 - cdf`；
  - `logcdf` 用 `logaddexp`（取两者较大值做位移，`max` 走 `Double::max`，不在源码里留分支），
    左尾 `x = 0.02` 处 `Φ(u)` 已下溢、结果全由第二项贡献，仍能给出 `-75.75`；
  - `ppf` / `isf` 无闭式，用「倍增找上界 + 100 次定长二分」，端点分别取到 `0` / `+inf` 与 `+inf` / `0`。
- **`stats.dist_logistic`**：`logistic_pdf` / `logistic_logpdf` / `logistic_cdf` /
  `logistic_logcdf` / `logistic_sf` / `logistic_logsf` / `logistic_ppf` / `logistic_isf`
  （位置 `mu` 无约束、尺度 `s > 0`）。
  - `pdf` 用 `z = |x − mu| / s` 的对称形式，`logpdf = −z − ln s − 2·log1p(e^{−z})`；
  - `cdf` / `sf` 按 `z` 的符号分两支，每支只做一次 `exp`，两侧都不做相减；
  - `ppf(p) = mu + s·ln(p / (1 − p))`，`isf(p) = mu − s·ln(p / (1 − p))`，端点取到 `∓inf`。

### Numbers

- 测试 **1022 × 4 后端**（`stats` 188）；四后端逐文件覆盖率均为 **7110/7110 = 100%**；
  变异 **329/329 KILLED**（新增 M311–M330）；文档断言 0 失败；展示页 63 项。

## [0.5.10] - 2026-12-15

分布函数线的第十一步，把连续型里最后两个"闭式、无特殊函数依赖"的族补齐：拉普拉斯与三角。

### Added

- **`stats.dist_laplace`**：`laplace_pdf` / `laplace_logpdf` / `laplace_cdf` / `laplace_logcdf` /
  `laplace_sf` / `laplace_logsf` / `laplace_ppf` / `laplace_isf`
  （位置 `mu` 无约束、尺度 `b > 0`）。
  - `pdf(x) = exp(-|x-μ|/b) / (2b)`，`logpdf` 不经过 `ln(pdf)` 重算；
  - `cdf` 左半支 `0.5·exp(u)`、右半支 `1 - 0.5·exp(-u)`，`sf` 按两侧直接写，两者互补而不互相相减；
  - 接近 1 的那一侧 `logcdf` / `logsf` 用 `log1p`，避免 `ln(1 - tiny)` 丢有效位；
  - `ppf` / `isf` 是 `ln` 的显式反解，`p = 0` / `p = 1` 精确取到 `∓inf`。
- **`stats.dist_triangular`**：`triangular_pdf` / `triangular_logpdf` / `triangular_cdf` /
  `triangular_logcdf` / `triangular_sf` / `triangular_logsf` / `triangular_ppf` /
  `triangular_isf`（`a < b`、`a ≤ c ≤ b`，支撑 `[a, b]`）。
  - `pdf` / `cdf` / `sf` 两侧各自闭式，`sf` 不做 `1 - cdf`；
  - 左退化众数 `c = a` 与右退化众数 `c = b` 是合法参数，密度取对应支在端点处的极限
    `2 / (b - a)`，两条路径各自只走一条除法，不写"宽度为 0"的兜底分支；
  - `ppf` / `isf` 是二次式反解，分界点分别取 `(c - a) / (b - a)` 与 `(b - c) / (b - a)`。

### Numbers

- 测试 **1014 × 4 后端**（`stats` 180）；四后端逐文件覆盖率均为 **7006/7006 = 100%**；
  变异 **309/309 KILLED**（新增 M293–M310）；文档断言 0 失败；展示页 63 项。

## [0.5.9] - 2026-12-14

分布函数线的第十步，补两个"有限支撑 + 显式求和"的离散族：Zipf–Mandelbrot 与负超几何。

### Added

- **`stats.dist_zipf_mandelbrot`**：`zipf_mandelbrot_pmf` / `zipf_mandelbrot_logpmf` /
  `zipf_mandelbrot_cdf` / `zipf_mandelbrot_logcdf` / `zipf_mandelbrot_sf` /
  `zipf_mandelbrot_logsf` / `zipf_mandelbrot_ppf` / `zipf_mandelbrot_isf`
  （类别数 `N ≥ 1` 整数、幂指数 `s > 0`、移位 `θ ≥ 0`，支撑集 `{1, …, N}`）。
  - `pmf(k) = (k+θ)^{-s} / H`，`H = Σ (j+θ)^{-s}` 由截断和计算；
  - `θ = 0` 时逐位退化为 0.5.8 的 `zipf`（测试中互校到 1e-13）；
  - `cdf` / `sf` 两条尾各自求和，`ppf` / `isf` 整数二分。
- **`stats.dist_neg_hypergeometric`**：`neg_hypergeometric_pmf` / `neg_hypergeometric_logpmf` /
  `neg_hypergeometric_cdf` / `neg_hypergeometric_logcdf` / `neg_hypergeometric_sf` /
  `neg_hypergeometric_logsf` / `neg_hypergeometric_ppf` / `neg_hypergeometric_isf`
  （总体 `N ≥ 1`、成功数 `1 ≤ K ≤ N`、停止所需的成功数 `1 ≤ r ≤ K`，均为整数）。
  - `pmf(k) = C(k+r−1, k)·C(N−r−k, K−r) / C(N, K)`，支撑集 `{0, …, N−K}`；
  - `cdf` 自 0 向上累加、`sf` 自 `N−K` 向下累加，`ppf` / `isf` 整数二分；
  - `K = r = 1` 时失败数在 `0..N−1` 上均匀，作为口径自检。

### Fixed

- `neg_hypergeometric_logpmf` 的支撑集上界守卫不能省：`r = K` 时
  `log_gamma(N−r−k+1)` 与 `log_gamma(N−K−k+1)` 在 `k = N−K+1` 同时落在极点上，
  相消得 `NaN` 而非 0。与 0.5.8 的 Beta-二项同源，由 M284 的存活反证后补用例。

### Numbers

- 测试 **1005 × 4 后端**（`stats` 171）；四后端逐文件覆盖率均为 **6919/6919 = 100%**；
  变异 **291/291 KILLED**（新增 M275–M292）；文档断言 0 失败；展示页 63 项。

## [0.5.8] - 2026-12-14

分布函数线的第九步，补上长尾与混合两类离散型：离散幂律（Zipf）与 Beta-二项。

### Added

- **`stats.dist_zipf`**：`zipf_pmf` / `zipf_logpmf` / `zipf_cdf` / `zipf_logcdf` /
  `zipf_sf` / `zipf_logsf` / `zipf_ppf` / `zipf_isf`
  （类别数 `N ≥ 1` 整数、幂指数 `s > 0`，支撑集 `{1, …, N}`）。
  - `pmf(k) = k^{-s} / H_{N,s}`，归一化常数 `H_{N,s} = Σ j^{-s}` 由截断和直接计算；
  - `cdf(x) = H_{floor(x),s} / H_{N,s}`，`sf` 从 `floor(x) + 1` 起算，两条尾各自求和；
  - `ppf` / `isf` 在整数 `[1, N]` 上二分，端点分别返回 1 与 N。
- **`stats.dist_beta_binomial`**：`beta_binomial_pmf` / `beta_binomial_logpmf` /
  `beta_binomial_cdf` / `beta_binomial_logcdf` / `beta_binomial_sf` /
  `beta_binomial_logsf` / `beta_binomial_ppf` / `beta_binomial_isf`
  （试验次数 `n ≥ 0` 整数、形状参数 `a > 0`、`b > 0`，支撑集 `{0, …, n}`）。
  - `pmf(k) = C(n,k)·B(k+a, n−k+b) / B(a, b)`，`logpmf` 用 `log_gamma` 组装，大 `n` 不溢出；
  - `cdf` / `sf` 在支撑集上直接求和，上尾从 `n` 往下加；
  - `a = b = 1` 时退化为离散均匀 `1/(n+1)`（测试中互校）。

### Fixed

- `beta_binomial_logpmf` 的支撑集上界守卫不能省：`b` 为整数时 `log_gamma(n−k+1)`
  与 `log_gamma(n−k+b)` 同时在极点取 `+inf`，相消后得到 `NaN` 而不是 0。
  该分支由 M266 的存活反证，测试补了 `a = b = 1, k = n + 1` 的用例。

### Numbers

- 测试 **997 × 4 后端**（`stats` 163）；四后端逐文件覆盖率均为 **6804/6804 = 100%**；
  变异 **273/273 KILLED**（新增 M257–M274）；文档断言 0 失败；展示页 63 项；打包 320 条目 / 676.9 KB。

## [0.5.7] - 2026-12-14

分布函数线的第八步，收口有限支撑的离散族：离散均匀与超几何。

### Added

- **`stats.dist_discrete_uniform`**：`discrete_uniform_pmf` / `discrete_uniform_logpmf` /
  `discrete_uniform_cdf` / `discrete_uniform_logcdf` / `discrete_uniform_sf` /
  `discrete_uniform_logsf` / `discrete_uniform_ppf` / `discrete_uniform_isf`
  （整数支撑集 `{a, …, b}`，`n = b − a + 1`）。
  - `logpmf = −ln n`、`cdf(k) = (k − a + 1)/n`、`sf(k) = (b − k)/n` 均为闭式，
    两端分别退化为 0 / 1，不经累加；
  - `ppf(p) = a + ceil(p·n) − 1`、`isf(q) = ceil(b − q·n)`，端点 `p = 0` / `p = 1` 单独给值。
- **`stats.dist_hypergeometric`**：`hypergeometric_pmf` / `hypergeometric_logpmf` /
  `hypergeometric_cdf` / `hypergeometric_logcdf` / `hypergeometric_sf` /
  `hypergeometric_logsf` / `hypergeometric_ppf` / `hypergeometric_isf`
  （总体 `N`、成功数 `K`、抽样数 `n`，支撑集 `[max(0, n − (N − K)), min(n, K)]`）。
  - `logpmf` 用 6 个 `log_gamma` 组装组合数，`cdf` 从下界逐项累加、`sf` 从上界逐项累加，
    两侧都不反演对方；
  - `ppf` / `isf` 在整数支撑集上二分（200 次），端点直接返回上下界。

### Numbers

- 测试 **989 × 4 后端**（`stats` 155）；四后端逐文件覆盖率均为 **6691/6691 = 100%**；
  变异 **255/255 KILLED**（新增 M239–M256）；文档断言 0 失败；展示页 63 项；打包 316 条目 / 669.6 KB。

## [0.5.6] - 2026-12-14

分布函数线的第七步，把离散族补齐到四个：几何与负二项。

### Added

- **`stats.dist_geometric`**：`geometric_pmf` / `geometric_logpmf` / `geometric_cdf` /
  `geometric_logcdf` / `geometric_sf` / `geometric_logsf` / `geometric_ppf` / `geometric_isf`
  （成功概率 p∈(0,1]，支撑集为首次成功前的失败次数）。
  - `cdf(k) = 1 − (1−p)^{k+1}` 用 `-expm1((k+1)·log1p(-p))`，`sf(k) = (1−p)^{k+1}`
    用 `exp((k+1)·log1p(-p))`，小 p 时不丢有效位，两条尾各自直算；
  - `ppf` / `isf` 共用一段上尾整数求根（`ppf(p) = isf(1−p)`），初始上界不足时倍增。
- **`stats.dist_negbinomial`**：`negbinomial_pmf` / `negbinomial_logpmf` / `negbinomial_cdf` /
  `negbinomial_logcdf` / `negbinomial_sf` / `negbinomial_logsf` / `negbinomial_ppf` /
  `negbinomial_isf`（次数 r>0 可非整数、成功概率 p∈(0,1]）。
  - `cdf(k) = I_p(r, k+1)`、`sf(k) = I_{1−p}(k+1, r)`，直接落在不完全 Beta 上；
  - `pmf` / `logpmf` 用 `log_gamma` 组装，`p = 1` 的退化质量在 `logpmf` 内直接给出；
  - `r = 1` 时与 `geometric` 同分布（测试中互校）。

### Numbers

- 测试 **981 × 4 后端**（`stats` 147）；四后端逐文件覆盖率均为 **6576/6576 = 100%**；
  变异 **237/237 KILLED**（新增 M223–M238）；文档断言 0 失败；展示页 63 项；打包 312 条目 / 662.8 KB。

## [0.5.5] - 2026-12-14

分布函数线的第六步，转入离散分布：泊松与二项，两者的分布函数分别落在不完全 Gamma 与不完全 Beta 上。

### Added

- **`stats.dist_poisson`**：`poisson_pmf` / `poisson_logpmf` / `poisson_cdf` / `poisson_logcdf` /
  `poisson_sf` / `poisson_logsf` / `poisson_ppf` / `poisson_isf`（率参数 λ>0）。
  - `cdf(k) = Q(k+1, λ)`、`sf(k) = P(k+1, λ)`，两条尾各自直算；
  - `pmf` / `logpmf` 走对数形式，`k!` 用 `log_gamma(k+1)`；非整数点与负点无质量；
  - `ppf` / `isf` 共用一段上尾整数求根（`ppf(p) = isf(1−p)`），初始上界不足时倍增。
- **`stats.dist_binomial`**：`binomial_pmf` / `binomial_logpmf` / `binomial_cdf` / `binomial_logcdf` /
  `binomial_sf` / `binomial_logsf` / `binomial_ppf` / `binomial_isf`（整数 n≥0、p∈[0,1]）。
  - `cdf(k) = I_{1−p}(n−k, k+1)`、`sf(k) = I_p(k+1, n−k)`，两条尾各自直算；
  - `p = 0` 与 `p = 1` 的退化点由 `logpmf` 直接给出质量，避免 `ln 0`；
  - `ppf` / `isf` 在整数 `[0, n]` 上二分，端点 `ppf(1) = n`、`isf(0) = n`。

### Numbers

- 测试 **973 × 4 后端**（`maths` 76、`stats` 139）；四后端逐文件覆盖率均为 **6475/6475 = 100%**；
  变异 **221/221 KILLED**（新增 M210–M222，其中 M213 因冗余守卫被删除而撤销）；文档断言 0 失败；展示页 62 项；打包 308 条目 / 655.5 KB。

## [0.5.4] - 2026-12-14

分布函数线的第五步：F 分布与对数正态分布，前者建在 0.5.3 的不完全 Beta 上，后者建在 0.5.0 的高斯上。

### Added

- **`stats.dist_f`**：`f_pdf` / `f_logpdf` / `f_cdf` / `f_logcdf` /
  `f_sf` / `f_logsf` / `f_ppf` / `f_isf`（自由度 d1、d2）。
  - 令 `y = d1·x/(d1·x + d2)`，`cdf = I_y(d1/2, d2/2)`、`sf = I_{1−y}(d2/2, d1/2)`，两条尾各自直算；
  - `pdf` 走对数形式再取指数，`ln B(d1/2, d2/2)` 由 `log_gamma` 组装；
  - `ppf` / `isf` 用 `beta_inc_inv` 反解 y 再换回 x，误差 ≈ 1 ulp，不额外二分。
- **`stats.dist_lognormal`**：`lognormal_pdf` / `lognormal_logpdf` / `lognormal_cdf` / `lognormal_logcdf` /
  `lognormal_sf` / `lognormal_logsf` / `lognormal_ppf` / `lognormal_isf`（对数尺度 μ、σ>0）。
  - `cdf` / `sf` / `logcdf` / `logsf` 全部落到高斯的对应入口上，取 `z = (ln x − μ)/σ`；
  - `ppf` / `isf` 是闭式 `exp(μ + σ·Φ⁻¹(p))`，与高斯的反函数共用 Acklam + Newton。

### Numbers

- 测试 **965 × 4 后端**（`maths` 76、`stats` 131）；四后端逐文件覆盖率均为 **6375/6375 = 100%**；
  变异 **209/209 KILLED**（新增 M199–M209）；文档断言 0 失败；展示页 62 项；打包 303 条目 / 636.5 KB。

## [0.5.3] - 2026-12-14

分布函数线的第四步：正则化不完全 Beta，以及建在其上的 Beta 与 Student-t 分布。

### Added

- **`maths.beta_inc`**：正则化不完全 Beta 函数 I_x(a, b)。
  - Lentz 连分式 + 对称变换 I_x(a,b) = 1 − I_{1−x}(b,a)，切分点 `x < (a+1)/(a+b+2)`；
  - 收敛阈值 `1e-15`、迭代上限 10000，超限抛 `InvalidArgument`；`a ≤ 0`、`b ≤ 0` 或 x 越界拒绝。
- **`maths.beta_lower`**：非正则化 B_x(a, b) = I_x(a, b) · B(a, b)。
- **`maths.beta_inc_inv`**：解 I_y(a, b) = p，在 `[0, 1]` 上二分 200 次。
- **`stats.dist_beta`**：`beta_pdf` / `beta_logpdf` / `beta_cdf` / `beta_logcdf` /
  `beta_sf` / `beta_logsf` / `beta_ppf` / `beta_isf`（形状 a、b）。
  - `cdf = I_x(a,b)`、`sf = I_{1−x}(b,a)`，两条尾各自直接算，不互相相减；
  - `pdf` 走对数形式再取指数，端点按形状参数取极限（a<1 时在 0 处发散）；
  - `ppf` 复用 `beta_inc_inv`；`isf` 在上尾上直接二分，避免 `1 − inv` 在 x→0 时丢有效位。
- **`stats.dist_student`**：`student_pdf` / `student_logpdf` / `student_cdf` / `student_logcdf` /
  `student_sf` / `student_logsf` / `student_ppf` / `student_isf`（自由度 ν）。
  - `cdf` 用 `0.5 · I_{ν/(ν+t²)}(ν/2, 1/2)` 加符号镜像，两侧尾都不经过 `1 − cdf`；
  - `ppf` / `isf` 区间倍增定界后二分 200 次，误差 ≈ 1 ulp。

### Numbers

- 测试 **957 × 4 后端**（`maths` 76、`stats` 123）；四后端逐文件覆盖率均为 **6297/6297 = 100%**；
  变异 **198/198 KILLED**（新增 M185–M198）；文档断言 0 失败；展示页 62 项；打包 299 条目 / 631.0 KB。

## [0.5.2] - 2026-12-13

分布函数线的第三步：先补正则化不完全 Gamma（P/Q），再在其上落 Gamma 与卡方。

### Added

- **`maths.gamma_p` / `maths.gamma_q`**：正则化下/上不完全 Gamma 函数。
  - 级数支（`x < a + 1`）与连分式支（`x ≥ a + 1`），收敛阈值 `1e-15`、迭代上限 10000；
  - 上尾 `Q` 在 `x ≥ a + 1` 时直接由连分式给出，不经过 `1 - P`；
  - 迭代超限抛 `InvalidArgument`，不返回半成品；`a ≤ 0` 或 `x < 0` 拒绝。
- **`maths.gamma_lower` / `maths.gamma_upper`**：非正则化 γ(a, x) / Γ(a, x)。
- **`stats.dist_gamma`**：`gamma_pdf` / `gamma_logpdf` / `gamma_cdf` / `gamma_logcdf` /
  `gamma_sf` / `gamma_logsf` / `gamma_ppf` / `gamma_isf`（形状 k、尺度 θ）。
  - `cdf = P(k, x/θ)`、`sf = Q(k, x/θ)`，互补但不互相相减；
  - `ppf` / `isf` 无闭式，从均值 `θ·k` 起步倍增定界后二分 200 次，误差 ≈ 1 ulp。
- **`stats.dist_chi2`**：χ²(k) 的同一组 8 个入口，全部委托 `Gamma(k/2, 2)`，两条路径数值同源。

### Numbers

- 测试 **945 × 4 后端**（`maths` 71、`stats` 115）；四后端逐文件覆盖率均为 **6164/6164 = 100%**；
  变异 **184/184 KILLED**（新增 M176–M184）；文档断言 0 失败；展示页 62 项。

## [0.5.1] - 2026-12-13

分布函数线的第二步：在 0.5.0 的 `erf`/`erfc` 与高斯分布之上，补齐均匀分布与指数分布。

### Added

- **`stats.dist_uniform`**：`uniform_pdf` / `uniform_logpdf` / `uniform_cdf` /
  `uniform_logcdf` / `uniform_sf` / `uniform_logsf` / `uniform_ppf` / `uniform_isf`。
  - 支撑区间取闭区间 `[a, b]`，`b <= a` 抛 `InvalidArgument`；
  - `cdf` / `sf` 分别用 `(x-a)/(b-a)` 与 `(b-x)/(b-a)` 计算，不互相相减；
  - `ppf(0) = a`、`ppf(1) = b` 精确成立，`isf` 是同一线性变换的右端点形式。
- **`stats.dist_exponential`**：`exponential_pdf` / `exponential_logpdf` /
  `exponential_cdf` / `exponential_logcdf` / `exponential_sf` / `exponential_logsf` /
  `exponential_ppf` / `exponential_isf`。
  - `cdf` 用 `-expm1(-λx)`，`cdf(1e-12)` 的相对误差不再被 `1 - exp` 吃掉；
  - `ppf` 用 `-log1p(-p)/λ`，小 `p` 保持相对精度；
  - `logcdf` 按 `λx < ln2` 在 `ln(-expm1(-λx))` 与 `log1p(-exp(-λx))` 两支间切换；
  - `logsf` 直接返回 `-λx`，远尾不下溢；`sf(500)` 下溢为 0 属预期。

### Numbers

- 测试 **932 × 4 后端**（`stats` 106）；四后端逐文件覆盖率均为 **6062/6062 = 100%**；
  变异 **175/175 KILLED**（新增 M167–M175）；文档断言 0 失败；展示页 62 项。

## [0.5.0] - 2026-12-13

分布函数线的第一步：先把 `erf` / `erfc` 从 1e-7 精度修到 1 ulp，再在它上面落正态分布
的密度与分布函数。**本版尚未 `moon publish`。**

### Added

- **`stats.dist_gaussian`**：`gaussian_pdf` / `gaussian_logpdf` / `gaussian_cdf` /
  `gaussian_logcdf` / `gaussian_sf` / `gaussian_logsf` / `gaussian_ppf` / `gaussian_isf`。
  - 上尾（`sf`/`logsf`）与分位数（`ppf`/`isf`）互补，不通过 `1 - cdf` 相减；
  - `ppf` 用 Acklam 有理逼近 + 一步 Newton 修正，绝对误差 ≤ 1e-12（测试按 1e-12 断言）；
  - 参数守卫：`sigma <= 0` 与 `p ∉ [0,1]` 抛 `InvalidArgument`；`p = 0/1` 返回 `∓inf`。

### Changed

- **`maths.erf` / `maths.erfc` 重写**（原 Abramowitz & Stegun 7.1.26，相对误差 ~1e-7，
  且 `erfc = 1 - erf` 在大正 `x` 上被减法抵消吃光有效位）。新实现移植 FreeBSD msun
  `s_erf.c`（SunPro 1993）：`|x| < 0.84375` 用 `x + x·R(x²)`，`[0.84375, 1.25)` 用 erfc1，
  `[1.25, 2.857)` / `[2.857, 28)` 用两组 `exp(-x²-0.5625+R/S)/x` 有理逼近，`|x| ≥ 6` 的
  `erf` 饱和到 ±1，`x ≥ 28` 的 `erfc` 下溢为 0。
  - 实测：`erfc(1)` 0.15729931025 → **0.15729920705028513**（真值 …5131），
    `erfc(10)` 从 0（旧的减法抵消）→ **2.088487583762545e-45**。
  - `maths_test` 里三条 pin 住旧近似值的 `inspect` 黄金值随之更新；新增一个 26 条断言的
    精度回归测试块。
  - 已知边界：`erfc` 在 `x ≥ 28` 返回 0（真值 < 1e-340）；`erfcx` 在 `x > 27` 因 `exp(x²)`
    溢出退化为 `inf`/`NaN`（该函数仍是私有）。

### Numbers

- 测试 **924 × 4 后端**（`maths` 68、`stats` 98），四后端逐文件覆盖率均为 **6007/6007 = 100%**；
  变异 **166/166 KILLED**（新增 M159–M166）；文档断言 0 失败；展示页 62 项；打包 283 条目 / 609.9 KB。

## [0.4.0] - 2026-12-13

0.3.41–0.3.43 三块的收口发布。按 `governances/20261213_0.4.0_project/plan_v1.md` 的 S1–S4
逐项完成：README 的「尚未移植」三条要么实现、要么改成有理由的边界声明，台账里到期的缺口清零。
**本版无破坏性变更**：新增全部是增量入口，改动的只有不可达分支的删除与文档措辞。
**发布动作（`moon publish` + `v0.4.0` tag）由维护者执行。**

### Added

- `sparse.solve_triangular`（上/下三角，按结构校验否则 `InvalidArgument`）与 `sparse.cg`
  （对称正定、只求解，不直接分解）——0.3.41。
- `linalg.axpy` / `linalg.gemv` / `linalg.gemm` 三个稠密 BLAS 入口——0.3.43。

### Changed

- 0.3.42 删除池化空窗口的 4 个 `cnt == 0` 防御分支（Same/Valid 下不可达，证明见
  `docs/quality-ledger.json` 的 `historical_note`），core 覆盖率 5902/5902 = 100%，`gaps` 归零；
  `control_card.mjs` / `state_vector.mjs` 相应支持空台账。
- README「尚未移植的功能」收窄：BLAS 明确只到三件、稀疏明确只到 CSR 基础、Plotting 标注
  「不移植，非待办」并给出重开条件（`governances/20261213_0.4.0_project/s4_plotting_decision.md`）。
- 「不适用」里的「未实现稀疏存储」改为「无 GPU 后端；稀疏只覆盖 CSR 构造/matvec/转置/缩放/
  matmul/matmul_dense」。

### Numbers

- 测试 **917 × 4 后端**（native / wasm / wasm-gc / js）；覆盖率 **5936/5936 = 100%**；
  变异 **158/158 KILLED**；文档断言 0 失败；展示页 62 项；打包 281 条目。

## [0.3.43] - 2026-12-13

0.4.0 功能线 S3：**稠密 BLAS 子集**。补上 `axpy` / `gemv` / `gemm` 三个入口，只做乘法本身，
不引入 alpha/beta 的组合形式；稀疏左操作数继续走 `sparse/`，不复制第二套循环。
**本版尚未 `moon publish`，registry 仍是 0.3.2。**

### Added

- **`linalg/blas.mbt`**：
  - `axpy(alpha, x, y)`：`y + alpha * x`，要求两边都是 1-D 且等长，返回新数组。
  - `gemv(a, x)`：稠密 `m × k` 乘长度 `k` 的向量，返回长度 `m`。
  - `gemm(a, b)`：稠密 `m × k` 乘 `k × n`，返回 `m × n`；内维不一致抛 `InvalidArgument`。
  - 零长度维度合法：`m×0` 的 `gemv` 返回 `m` 个 0，`m×0` 乘 `0×n` 返回 `m×n` 的全零。
- **6 个新测试**：`axpy` 手算值与 `alpha = 0`、`axpy` 秩/长度守卫、`gemv` 手算值与零内维、
  `gemv` 秩/长度守卫、`gemm` 手算值、`gemm` 内维守卫 + 零内维 + 零行。
- **5 个新变异点** M154–M158（`axpy` 丢缩放项、`axpy` 放宽等长、`gemv` 用行号索引 `x`、
  `gemm` 只留最后一个内项、`gemm` 放宽内维）：158/158 KILLED。

### Changed

- 测试 911 → **917**（×4 后端）；覆盖率 5902/5902 → **5936/5936 = 100%**
  （`linalg/blas.mbt` 满覆盖）；`docs/quality-ledger.json` 的 `tests_min` 与 baseline 同步。
- `linalg/README.md`：接口表补三个 BLAS 入口，修正 `is_triangular` 这个不存在的名字
  （实际是 `is_triu` / `is_tril`），安装版本号同步。
- README / AGENTS / `docs/` 的测试数、变异数、覆盖率、源文件行数同步到 0.3.43。

### Notes

- `gemm` 不含 `alpha`/`beta`：需要 `A·B + C` 时由调用方叠加 `axpy`/`add`，避免为三种运算
  引入四套签名。稀疏 × 稠密向量/矩阵的入口仍是 `@sparse.matvec` / `@sparse.matmul_dense`。
- `gemm` 用朴素三重循环（无分块）：当前体量下可读性优先，性能基线由 `bench/` 的比值判据守住。

## [0.3.42] - 2026-12-13

0.4.0 功能线 S2：**清掉池化空窗口的覆盖率缺口**。不新增接口，只把两处不可达的防御分支
换成等价的无分支表达，core 覆盖率到达 100%，台账 gaps 归零。
**本版尚未 `moon publish`，registry 仍是 0.3.2。**

### Changed

- **`ndarray/nn_pool.mbt`**：`avg_pool2d` / `avg_pool3d` 的 `if cnt == 0 { 0.0 } else { sum_val / cnt }`
  改为 `sum_val / cnt.to_double()`。Same/Valid 下窗口必与输入相交（证明见
  `docs/quality-ledger.json` 的 `historical_note`），可达域内结果与旧实现逐位相同。
- **`ndarray/nn_backward_pool.mbt`**：`avg_pool_backward` 的 2D/3D 两处 `if cnt > 0 { ... } else { 0.0 }`
  改为先算 `out_grad_idx` 再无条件相除；`cnt == 0` 时散射循环不写入任何位置，除零结果不会进入输出。
- **覆盖率 5906/5910 = 99.93% → 5902/5902 = 100%**（`nn_pool.mbt` 61/61、
  `nn_backward_pool.mbt` 99/99）；测试数不变，仍 911 × 4 后端。
- `docs/quality-ledger.json`：`gaps` 清空，新增 `historical_note` 记录不可达证明与再判条件；
  baseline 覆盖率改为 5902/5902，`version` 同步 0.3.42。
- README / AGENTS / `docs/` 的覆盖率口径与「已知限制」段同步；`docs/release.md` 去掉
  「聚合上限 99.93%」的说法。

### Notes

- 删除分支而非补测试，是因为数学上不存在可达输入；保留分支只能靠「已知限制」年年续期，
  而台账明确禁止把已知限制当永久豁免。
- 若将来放开显式 padding，前向会立刻得到 NaN（而不是静默 0），反向因空窗口不散射而不受影响；
  届时需要按 `count_include_pad` 语义重新定义，而不是恢复旧分支。

## [0.3.41] - 2026-12-13

0.4.0 功能线：**稀疏求解器**。三角求解走前代/后代，一般 SPD 系统走共轭梯度；
两者都只承诺能证明的边界，不硬撑成通用解算器。**本版尚未 `moon publish`，registry 仍是 0.3.2。**

### Added

- **`SparseMatrix::solve_triangular(b, lower, unit_diag)`**：解 `A x = b`，`A` 为 `n × n`
  三角阵。`lower=true` 前代、`false` 后代；`unit_diag=true` 时对角按 1 处理，既不读存储值
  也不要求对角存在。下三角里出现 `j > i`、上三角里出现 `j < i` 抛 `InvalidArgument`，
  不静默忽略（忽略会返回不报错的错误解）。
- **`SparseMatrix::cg(b, tol, max_iter)`**：共轭梯度，零初值。停止判据
  `||r||₂ <= tol * max(1, ||b||₂)`；零右端直接返回零解（0 次迭代）；`pAp <= 0` 抛错；
  `max_iter` 次后不收敛抛错，信息带迭代次数与残差。非对称系统请 `to_dense` + `linsolve_lu`。
- **4 个新测试**：上下三角对拍稠密解、`unit_diag`（含上三角）、五项守卫、CG 三对角 SPD
  对拍稠密解 + 零右端 + 不定矩阵 + `max_iter=0` + 坏容差；`sparse/moon.pkg` 为 `wbtest`
  引入 `linalg` 仅用于对拍。
- **6 个新变异点** M148–M153（三角守卫放宽一格、后代索引反向、`alpha` 乘除互换、
  `beta` 乘除互换、`p` 更新符号、收敛判据退化成 `<= 0.0`）：153/153 KILLED。

### Changed

- 测试 907 → **911**；覆盖率 5849/5853 → **5906/5910 = 99.93%**（`sparse/solve.mbt` 57/57、
  `sparse/sparse.mbt` 110/110），余额仍是两个池化文件的 4 个 `defensive_unreachable`。
- `docs/quality-ledger.json`：`version`、`tests_min`、baseline（911 / 5906-5910 / 153）同步。
- `sparse/README.md`：接口表补 `solve_triangular` / `cg`，行为说明写明三角结构与 SPD 边界。
- `README.md`、`AGENTS.md`、`docs/`：测试数、覆盖率、变异数、源文件行数统一到 0.3.41。

### Notes

- 对角项只检查「存在」而不检查「非零」：`from_triplets` 的不变量会丢弃精确 `0.0`，
  存着零对角不可能出现，多写一个 `== 0.0` 分支只会得到不可达代码。
- `cg` 的错误类型统一用 `InvalidArgument`：`OwlError` 没有 `NotConverged` 变体，
  新造一个会让所有下游 `match` 失效，收益不抵成本。

## [0.3.40] - 2026-12-13

0.4.0 功能线：**稀疏矩阵乘法**。补上 CSR × CSR 与 CSR × 稠密两条最常用的积，形状契约与
零结构不变量沿用 0.3.39。**本版尚未 `moon publish`，registry 仍是 0.3.2。**

### Added

- **`SparseMatrix::matmul`（稀疏 × 稀疏）**：按 A 的非零 (i, k) 把 A_ik 乘到 B 的第 k 行，
  `stamp` 数组记录本行触到的列，避免按整行宽度扫描；乘积中恰好抵消为 0.0 的位置不落结构。
  要求 `A.cols == B.rows`，否则抛 `InvalidArgument`；0×0 相乘合法。
- **`SparseMatrix::matmul_dense`（稀疏 × 稠密 2 维）**：要求稠密矩阵的行数等于 `A.cols`，
  秩不为 2 或行数不符一律拒绝。
- **4 个新测试**：稀疏积与稠密积对拍（2×3 · 3×2）、抵消项不落结构、维度不符与空矩阵、
  `matmul_dense` 对拍与秩/行数守卫。
- **6 个新变异点** M142–M147（乘积只留末项、守卫查行而非列、stamp 反向、乘积只留抵消项、
  宽度读成行数、丢末列）：147/147 KILLED。

### Changed

- 测试 903 → **907**；覆盖率 5824/5828 → **5849/5853 = 99.93%**（`sparse/sparse.mbt` 110/110）。
- `docs/quality-ledger.json`：`tests_min`、baseline（907 / 5849-5853 / 147）、`version` 同步到 0.3.40。
- `sparse/README.md`：接口表补 `matmul` / `matmul_dense`，示例与守卫说明同步。

### Notes

- `scripts/mutation_test.mjs` 支持 `RESUME=1` 断点续跑：本机长进程会在不定时刻被硬杀，
  脚本逐点把判定写进 `_build/mutation-state.json`，并把正在变异的文件原文存进 `state.inflight`，
  下次启动先回写再继续；只有 147 点全部判定且无存活/跳过时才写 `docs/mutation-checks.json`。

## [0.3.39] - 2026-12-12

0.4.0 功能线的第二块：**稀疏矩阵（CSR）**。不做专用分解，只把「稀疏结构 → 数值结果」这条
最常用的路走通，并让不变量由测试与变异点兜住。**本版尚未 `moon publish`，registry 仍是 0.3.2。**

### Added

- **`sparse/` 包：`SparseMatrix`（CSR）**。
  - `from_triplets`：计数排序建 `indptr`，行内插入排序 + 同列合并，精确 0 项丢弃；
    形状为负、数组不等长、下标越界一律抛 `InvalidArgument`。
  - `from_dense` / `to_dense`：只接受 2 维，往返保序。
  - `matvec`：秩或长度不匹配拒绝；`transpose`：按 (j, i) 重建，结构随值搬运。
  - `scale`、`get`（行内二分，未命中返回 0.0）、`nnz`、`density`、`row_entries`。
  - 不变量：`indptr` 单调、行内列号严格递增、`values` 不含 0.0——因此 `nnz` 是真实非零数。
- **8 个新测试**：合并/排序/丢零、重复项求和、四类构造守卫、稠密往返、matvec 与稠密对拍、
  转置结构与 matvec、缩放不改原对象、空矩阵与越界。
- **6 个新变异点** M136–M141（重复项覆盖而非求和、零项残留、行内排序反向、matvec 只留末项、
  转置未重排、`from_dense` 只留零）：141/141 KILLED。

### Changed

- 测试 895 → **903**；覆盖率 5739/5743 → **5824/5828**（`sparse/sparse.mbt` 85/85 = 100%）。
- `docs/quality-ledger.json`：`tests_min`、baseline（903 / 5824-5828 / 141）、`version` 同步到 0.3.39。
- README「尚未移植」里的「稀疏矩阵」收窄为「稀疏矩阵的专用求解器」：CSR 基础已实现，
  稀疏 LU/Cholesky 仍未做。

### Notes

- 行内合并用插入排序，单行非零数很大时退化为 O(k²)；这是有意的取舍（CSR 的典型行非零数很小），
  真出现长行再换堆排序。
- `to_dense` 直接传 `Int` 维度给 `Array[Int32]`，依赖 MoonBit 里 `Int` 与 `Int32` 同型（见 README Q2）。
- 代码规模口径本轮改为可复算写法：`Get-ChildItem -Recurse -Filter *.mbt` 逐文件取行数求和，
  不含 `_build`（旧文档的 32,077 行用的是另一套数法，故与 32,180 不可直接相减对比）。

## [0.3.38] - 2026-12-12

0.4.0 功能线的第一块：把 README 里挂了很久的 **Y0/Y1 第二类贝塞尔函数**补上，并顺手把
J0/J1 的渐近段拉到同一量级。**本版尚未 `moon publish`，registry 仍是 0.3.2。**

### Added

- **`maths/bessel_y.mbt`：Y0 / Y1（诺伊曼函数，x > 0）**。两段式，系数全部由 DLMF 公式
  现场递推、无查表：
  - `0 < x <= 12`：诺伊曼级数（DLMF 10.8.1），用 ψ(k+1) = H_k - γ 把双伽马函数化成调和数；
  - `x > 12`：Hankel 渐近展开（DLMF 10.17.3），与 J 共用 P/Q 级数，累积到最小项为止。
  - 边界：NaN → NaN、x < 0 → NaN（实轴上是复值）、x = 0 → -inf、x = +inf → 0。
  - 精度：对 mpmath 30 位参考值，`x ∈ [0.01, 1000]` 最大相对误差 3.7e-11（交界点附近）。
- **7 个新测试**：14 点参考值表、Wronskian 恒等式 J0·Y1 - J1·Y0 = -2/(πx)（12 个点，
  不依赖参考表）、交界点连续性、边界行为、Y1 近零渐近 -2/(πx)、Y0 首个正零点。
- **6 个新变异点** M130–M135（Y0 级数 k=0 项、Y1 第三项符号、Y0 渐近 cos 支、P/Q 最小项
  停止、Y 分界点、J0 用错 ν）：135/135 KILLED。

### Changed

- **J0/J1 渐近段改用共用的 P/Q 级数**（原来只有一阶修正）：x = 25 处绝对误差由 9.7e-8
  降到 8e-15，x >= 16 已到 f64 精度；分界点 25 → 10（级数段在 25 处因抵消只剩约 7 位）。
  页面演示值 `j0(2)` 走级数段，不受影响。
- `docs/quality-ledger.json`：`tests_min` 888 → 895、baseline 覆盖率 5690/5694 → 5739/5743、
  变异 129 → 135，`version` → 0.3.38。

### Notes

- 参考值由 mpmath（`mp.dps = 30`）生成，容差 1e-9 相对，实测余量约 27 倍；生成方式写在
  测试文件头，便于复算与替换。
- 覆盖率 5739/5743 = 99.93%，新增 49 个单元全部覆盖；缺口仍是池化反向那 4 个
  `defensive_unreachable`。
- `scripts/mutation_test.mjs`：结果改为逐条即时输出（此前只在末尾统一打印，长跑过程中
  日志只有一行 `=== baseline ===`，看起来像卡死）；并补 SIGINT/SIGTERM/SIGHUP 恢复钩子，
  中断时把正在变异的文件写回原样，避免下一次 baseline 因残留变异体报红。
- 本版实测工具链为 `moon 0.1.20261126` / `moonc v1.0.0-rc1`；`docs/assessment.md` 里的
  `moon 0.1.20261117` 属于 0.3.32 那次评估的存档，不作改写。

## [0.3.37] - 2026-12-12

本轮没有库代码改动：把《测试系统理论》里**能落地、能复算**的部分裁成治理件，其余
（SLO / DORA / 加权健康度 H / 变更覆盖率）明确拒绝并给出理由。**本版尚未 `moon publish`，
registry 仍是 0.3.2。**

### Added

- **状态向量** `scripts/state_vector.mjs` + `docs/state-vector.json`：硬约束 C1–C7（测试数 /
  覆盖率 / 变异 / 文档断言 / 展示页 / 缺口到期 / 证据链）合取判定，成熟度按文件事实自判
  （当前 L4 闭环型）。输出**不含时间戳**，可逐字节 diff，用来证明"这一轮有没有改变动作"。
- **理论裁剪文档** `docs/quality-state.md`：状态向量 7 个分量的可得性、七条支配定律的本地证据
  与反例、三类控制的执行器、六种失效模式的传感覆盖、成熟度分级（L4；L5 还差"质量可预测"
  与"测试组合自优化"两条，故障注入已由每周定时变异满足）。被拒绝的条目逐条写理由，
  不留"以后再做"的模糊豁免。
- **机读传感器** `docs/docs-checks.json` / `docs/pages-checks.json`：`check_docs` / `check_pages`
  结束时写快照（失败也写，避免留下陈旧 PASS），供状态向量读取，不再靠人工把 62、0 这些数字
  抄进命令行。

### Changed

- `scripts/check_release_ready.mjs`：发布清单 11 步 → 12 步，新增 `state`（依赖 `ledger`）。
- `docs/quality-ledger.json`：`version` 0.3.35 → 0.3.37（此前落后实际版本两个版本）。
- `docs/control-loop.md`、`docs/README.md`、`docs/release.md`：同步 12 步清单与状态向量入口。

### Fixed

- **变异测试在 Windows 上少测一个变异体**：`algodiff/ops_arr.mbt` / `ops_arr2.mbt` 的工作区副本是 CRLF，
  而 M110 的锚点是跨行字符串、按 LF 书写，`split(old)` 得 0 次命中后被计成 SKIPPED——于是本机是
  128/129、CI（ubuntu）是 129/129，两边长期不一致。现改为匹配前归一化行尾、写回时还原，`ONLY=M110`
  已由 SKIPPED 转 KILLED。详见 `docs/defects.md` 的 0.3.37 工具链条目。

### Notes

- 逃逸率在本库没有分母（无线上流量），改用**变异存活率**作代理，并在文档里写明它只覆盖变异点
  代表的缺陷族、不得单独作为放行依据。
- 变更覆盖率被拒：MoonBit 覆盖率报告只到单元级聚合，`--enable-coverage` 无 per-test 归因，
  强行计算是伪精度。

## [0.3.36] - 2026-12-09

本版没有库代码改动：把 astrolabe 上已经跑通的那套"可发布性"门禁搬到 owl-mbt，并补掉 0.3.35
遗留的发布侧缺口。**registry 目前仍是 0.3.2，本版需要一次 `moon publish` 才生效。**

### Added

- **发布前总闸** `scripts/check_release_ready.mjs`：11 步固定顺序（fmt / check --deny-warn /
  docs / pages / package / coverage / ledger / 覆盖率矩阵 / perf / mutation / published）。
  `--skip-slow` 只跑快步骤（约 3 分钟），`--online` 才验 registry，`--only docs,package` 可单跑。
- **四后端覆盖率矩阵** `scripts/check_coverage_matrix.mjs`：逐后端 clean → test --enable-coverage →
  report。两道判据——聚合不低于 ledger 门槛（99.9%），且**逐文件 100%**；低于 100% 的文件必须登记在
  `docs/quality-ledger.json` 的 gaps 里且数字吻合；登记了却已补满算"登记过期"，同样红。
  实测四后端一致：888 测试 / 5690-5694 / 99.93%。
- **性能门禁** `scripts/check_perf.mjs` + `docs/perf-budget.json`：绝对微秒数只做 10 倍数量级护栏
  （本机与 GitHub runner 实测差约 10 倍），真正守的是**同轮比值**——add128/add64 ≈ 4、
  dot64/dot32 ≈ 8、fft1024/fft256 ≈ 5、ifft/fft ≈ 2、inv32/inv16 ≈ 8、svd16/svd8 ≈ 8、
  gaussian1000/gaussian100 ≈ 10。每条比值有上界（复杂度退化）**也有下界**（基准被常量折叠后
  比值塌到 1，是"跑得飞快"的假绿）。8 判据 / 18 基准，`--self-test` 五个反例全对。
- **打包门禁** `scripts/check_package.mjs`：跑 `moon package` 后用纯 JS 读 zip 中央目录（无外部
  依赖）验 PKG1–PKG9。实测 253 条目 / 524.5 KB 压缩 / 1820.8 KB 未压缩，全过。owl-mbt 有 163 个
  `.mbt`、16 个 `moon.pkg` 分布在 11 个包里，PKG5（每个源文件都进包）在这里比 astrolabe 更要紧：
  漏一个包的 `moon.pkg`，消费者 `moon add` 后整块模块就缺了。
- **发布后验证** `scripts/verify_published.mjs`：PUB1–PUB6（registry 可达且 name 一致 / 版本在册
  未 yank / latest 指向目标 / build_status success / metadata 与 moon.mod 逐字段一致 / 端到端
  `moon add` → 消费者包调 `@maths` 的 sin、exp、cos、hypot → 输出 ok）。失败不写快照。
- **基准补齐同族尺寸对**：`ndarray.add[64x64]`、`ndarray.dot[32x32]`、`linalg.inv[16x16]`、
  `linalg.svd[8x8]`、`ndarray.gaussian[100]`。没有这一半，性能门禁只能比绝对时间。
- `scripts/ci/install_moonbit.sh`：安装后校验 `~/.moon/lib/core/moon.mod`，缺则清理重装一次，
  仍缺才 `::error::` 并打印目录诊断。CI 里 5 处重复安装收成一处。
- `.gitattributes`：`*.sh text eol=lf`（Windows 上 `core.autocrlf=true` 会把脚本存成 CRLF）。

### Changed

- `scripts/check_coverage.mjs`：门槛从写死的 90% 改为从 `docs/quality-ledger.json` 读
  （targets 99.9% + baseline 绝对数 5690，两条都要满足）；开跑前先 `moon coverage clean`；
  `--cov-out` 保留完整报告供 control card 对账；写 `docs/coverage.json` 真值。
- `docs/quality-ledger.json`：`targets.coverage_pct_min` 90 → 99.9（剩余 0.07% 是台账里
  两处 defensive_unreachable）。
- `scripts/check_docs.mjs` A4：原来钉死 `CORE_MIN === '90.0'`，改为校验"门槛确实来自 ledger
  且不低于 99.9%"——阈值只能被有 diff 地调整。
- CI 5 job → 9 job：新增 coverage-matrix / perf / published；bench 改 wasm smoke；mutation 进
  周六 schedule（`timeout-minutes: 180`）；published 与 mutation 只在手动与周调度跑。

### Fixed

- **覆盖率报告偶发 `error: conflicting trace metadata for file id 'walkzzz/owl_mbt/bench$main'`**：
  根因是 `_build` 里同时留着单文件项目 `bench.mbtx` 与 `bench/` 包的旧构建元数据，两者争同一个
  包 id；`moon coverage clean` 清不掉，`moon clean` 后消失。脚本已固定"先 clean 再采"的顺序。
- `check_coverage.mjs` 的 `shell: true`：单字符串命令虽不触发 DEP0190，仍与仓库其余脚本统一为
  直接 spawn，并去掉一层 shell 解析。

### Removed

- `bench.mbtx`：0.2.0 时期的单文件基准副本，用的是旧 `bench(name, iters, () => ...)` 签名，
  `moon check bench.mbtx` 现在直接报 `Error [4021]`；它还和 `bench/` 争同一个包 id，正是上面那条
  trace 冲突的来源。真正的基准是 `bench/main.mbt`。

### Metrics

- 测试 888 × 4 后端 = 3552 全绿；四后端覆盖率一致 5690/5694 = 99.93%；变异 129/129 KILLED；
  文档断言 7/7；Pages 62 checks；包 253 条目。
- 性能（本机 native release）：add128 50us、dot64 560us、fft1024 40us、inv32 140us、
  gaussian1000 130us；八条比值判据全部在区间内。
- **发布状态（2026-12-09 已闭环）**：维护者执行 `moon publish` 后 0.3.36 上架，
  registry `latest_version` 已指向 0.3.36；`node scripts/verify_published.mjs` 的
  PUB1–PUB6 全绿（含端到端 `moon add → 消费者包 → moon run`），快照见 `docs/published.json`。
  0.3.3–0.3.35 仍未上架，但「装得到的版本」与「文档写的版本」从此一致。

## [0.3.35] - 2026-12-08

### Fixed

- **`hessian` 在数组归约/拼接体上静默返回错误结果，且 1-D 输入不可用**（本版主缺陷）：
  旧实现是反向套反向（`jacobian(grad(f), x)`），docstring 自己写着"may be unreliable /
  experimental"。把这句话变成测量之后，两处静默错误浮出水面——`sum((concat(x, x))^2)`
  在 x=[0.5,-1.5] 返回零矩阵（正确值是 `diag(4, 4)`），`(sum(x, axis=0))^2` 返回 `0`
  （正确值是 `2J`）。根因是 `concatenate` 与 `sum(axis)` 的反向实现把传进来的
  余切值/操作数当作普通数组使用（`primal_` 一路剥到 `Arr`、`repeat` 重建常量），
  二阶信息在节点处被截断，而外层 jacobian 拿到的是"已经算完"的一阶梯度，于是差额
  被静默丢弃。同时 `hessian` 只接受 `[1, n]` 行向量，1-D 点（优化循环里最自然的形态）
  会撞上 `jacobian` 的秩校验。
  现改为**解析梯度 + 中心差分**：`H[:, j] = (grad f(x+h_j e_j) - grad f(x-h_j e_j)) / (2 h_j)`，
  `h_j = 1e-5·(1+|x_j|)`；接受 `[n]` 与 `[1, n]` 两种输入，统一返回 `[n, n]`。
  代价是 `2n` 次梯度求值、误差 `O(h^2)`（实测 ~1e-9），换来的是对**所有**算子体都
  正确——一个写明精度的近似远好于一个静默的错误值。真正的二阶 AD 需要"余切保持为
  AD 节点"的伴随实现，属于更大的重构，已记入台账。

### Changed

- `jacobian_shape_test.mbt` 的容差从 `1e-12` 放宽到 `1e-9`：hessian 现在是差分而非精确
  代数结果，断言必须匹配方法本身的精度。

### Added

- `algodiff/hessian_diff_test.mbt`（10 项）：1-D 点闭合解（`sum(x^3)` 的 `diag(6,12)`）、
  耦合体 `s^3`、同一叶子被用两次、6 个非线性体的 FD 电池、行向量二次型
  （`H = W + Wᵀ`，含非对称 W）、concat(x, x²) 的闭合解 `diag(2+12x²)`、softmax 加权、
  `keep_dims=false` 的轴归约、标量/3-D 点拒绝、空点返回 `[0,0]`。
- 变异点 M126–M129：中心差分的 `1/2` 因子、1-D 检测、列循环上界、行向量取错维度。

### Metrics

- 测试 878 → 888（×4 后端 = 3552 全绿）；core 覆盖率 5663/5667 → 5690/5694（99.9%，
  `algodiff/api.mbt` 106/106 满覆盖）；变异 125 → 129 全 KILLED；缺口仍为 2 文件 / 4 单元。

### Docs

- **文档级收口**：新增 [`docs/README.md`](docs/README.md) 作为文档入口（每份文档负责什么 /
  数字真相源 / 一条条可复算的命令 / 写作约定）；README 的规模与测试数回写实测值
  （163 文件 32,001 行，库代码 71 文件 15,055 行，888 测试），覆盖率与变异徽章修正为
  99.9% / 129-129；新增「已知限制（诚实标注）」段（hessian 的差分口径、池化两处不可达
  分支的证明、覆盖率统计范围）；`CONTRIBUTING.md`（561 → 888）、`docs/control-loop.md`
  （测试地板 829 → 888、变异 84/84 → 129/129、覆盖实测 99.9%）与申报书的测试数同步；
  `algodiff/README.md` 的分文件覆盖率（旧的 93–99%）改为实测 953/953 = 100%；
  展示页修正许可证标注（MIT → LGPL-2.1+）、补「已知边界」中的 hessian 说明、
  文档区新增文档地图 / 缺陷台账 / 控制回路 / 变更日志四个入口。

## [0.3.34] - 2026-12-08

### Fixed

- **`jacobian_prime` 的文档承诺了一个从未工作的路径**：docstring 写「1D 输入时 m/n 默认 1」，实际会构造 `[1,1]` 基向量，然后在 `jacobianv` 里以「vector dimension mismatch」失败——错误指向错误的层。现在对 rank < 2 的输入直接抛 `InvalidArgument`，消息说明用 `reshape([1,n])` 包装；真正支持的 `[1,n] -> [1,m]` 形式行为不变。

### Changed

- `algodiff/ops_arr.mbt` 的 `sum_` / `sum(axis)` adjoint 改用 `unpack_arr`：`F(_) => F(1.0)` 与 `_ => F(1.0)` 三处通配臂按构造不可达（`DR` 节点的 primal 必为数组），保留它们只会掩盖不变量破损。该文件 57/61 → 57/57。
- 台账缺口从 5 文件 / 13 单元降到 **2 文件 / 4 单元**，剩下的全部是 `avg_pool` 的 `cnt == 0` 防御分支（与反向同源），并在台账里写下了不可达证明。

### Added

- `linalg/coverage_closure_test.mbt`（3 项）：`is_triu`/`is_tril` 在「高矩阵」下的 `n` 边界、`trace` 的 `min(m,n)` 两侧（方阵/高/宽）、`rank` 默认容差的 `max(m,n)` 两侧。这三处分支此前只有单一朝向的夹具，另一侧从未执行。
- `algodiff/jacobian_prime_guard_test.mbt`（1 项）：1-D 输入被拒且消息指向 `jacobian_prime`；`[1,2] -> [1,2]` 的 Jacobian 仍为 `[2,2]` 且取值 `3.0`。
- 变异点 M123–M125：`jacobian_prime` 的秩守卫、`sum` adjoint 的 `keep_dims` 分支、`trace` 的 `min(m,n)` 选择。

### Metrics

- 测试 874 → 878（×4 后端 = 3512 全绿）；core 覆盖率 5661/5674 → 5663/5667（99.9%，`api.mbt` 79/79、`ops_arr.mbt` 57/57、`linalg.mbt` 190/190 全部满覆盖）；变异 122 → 125 全 KILLED；台账 5 文件 / 13 单元 → 2 文件 / 4 单元。

## [0.3.33] - 2026-12-08

### Fixed

- **零长轴归约整数除零（native 退出码 `0xc0000094`）**：`reduce_params` 用 `_numel_shape(shape) / (shape[axis] * slice_size)` 求切片数，`shape[axis] == 0` 时分母为 0，`sum(zeros([0,3]), axis=0)` 直接中止整个进程，`try/catch` 接不住。现在零长轴按 `(0, 0)` 短路：`sum` 返回被压缩轴以外的形状、元素全为 0（NumPy 语义），而不是崩溃。
- **`min`/`max` 在零长轴上静默返回极值**：`min(zeros([0,3]), axis=0)` 此前给出 `[max_float, max_float, max_float]`，是一个看起来合理但错误的数字，会一路传播。零长轴没有极值，现按 NumPy 行为抛 `InvalidArgument`。

### Added

- `ndarray/reduce_zero_axis_test.mbt`（4 项）：零长轴的 `sum` 形状与取值、`keep_dims=false` 的 squeeze 结果、`[0,0]` 双重空轴、`[3,0]` 的零长输出轴，以及 `min`/`max` 的拒绝契约（并确认非零长轴取值不变）。
- `algodiff/reduce_zero_axis_test.mbt`（1 项）：`algodiff.sum` 在零长轴上的前向值与 adjoint —— cotangent 按归约长度（0）复制，梯度保持 `[0,3]` 且无元素。
- 变异点 M120–M122：归约切片数守卫、`min` 零长轴守卫、`max` 零长轴守卫。

### Metrics

- 测试 869 → 874（×4 后端 = 3496 全绿）；core 覆盖率 5657/5670 → 5661/5674（99.8%，新增 4 行全部命中，`core.mbt` 51/51、`reduction.mbt` 80/80）；变异 119 → 122 全 KILLED；台账仍 5 文件 / 13 单元。

## [0.3.32] - 2026-12-08

### Fixed

- **`tile` / `repeat` 的零 reps 直接崩进程**：`repeat(x, [0])` 在 `out_idx[i] / reps[i]` 上整数除零（native 退出码 `0xc0000094`），`tile(zeros([0,3]), [2,1])` 在 `% x.shape[i]` 与 `data[0]` 上越界。两者都是原生崩溃，`try/catch` 接不住、整个测试进程中止。
- **负 reps 造出负形状**：`new_shape` 为负、`_numel_shape` 为负，直接传给 `FixedArray::make`。现在两个函数都按轴报错。
- **`transpose` 在 3 维及以上遇到空数组 panic**：2 维有专门的双层 `for` 快路径所以侥幸无事，通用路径的 `while` 循环体无条件先执行一次，`data[0]` 落在空缓冲区外。
- **`pad` 空源 panic**：`pad(zeros([0]), [[1,1]], v)` 的输出长度是 2，但拷贝循环先读 `x.data[0]`。现在空源直接返回全填充值的结果。
- **广播把 `0 vs 1` 算成 1**：`get_broadcasted_dims` 用「取较大值」，`zeros([0,3]) + zeros([3])` 被算成 `[1,3]`，随后按 `[1,3]` 逐元素拷贝并读空缓冲区。

### Changed

- 广播维度改为标准规则：两侧相等取该值，一方为 1 取另一方，否则抛 `InvalidArgument`。因此 `0` 与 `1` 广播得到 `0`（与 NumPy 一致），不会再凭空多出一行。

### Added

- `ndarray/tile_repeat_contract_test.mbt`（4 项）：零 reps、空源维度、负 reps 拒绝、`tile` 块重复与 `repeat` 元素重复的语义对照、秩 0 输入。
- `ndarray/zero_copy_contract_test.mbt`（3 项）：3 维空数组转置（含自定义置换）、空源 `pad`、零长广播结果。
- 变异点 M113–M119。

### Metrics

- 测试 862 → 869（×4 后端 = 3476 全绿）；core 覆盖率 5647/5660 → 5657/5670（99.8%，`shape_ops.mbt` 193/193、`arithmetic.mbt` 119/119、`extra.mbt` 159/159、`core.mbt` 49/49）；变异 112 → 119 全 KILLED；台账仍 5 文件 / 13 单元。

## [0.3.31] - 2026-12-08

### Fixed

- **`algodiff.concatenate(axis=-1)` 反向传播 native panic**：adjoint 里拿构造期的原始 `axis` 去取 `shape[axis]`，`-1` 直接越界，`try/catch` 接不住、整个测试进程中止。现在构造期先用 `@ndarray.axis_index` 归一化，再据此切分上游梯度。
- **`algodiff.concatenate` 按首元素分派，常量在前会静默丢图**：`concatenate([常量 Arr, 变量 DR])` 走 `Arr` 分支返回普通数组，计算图整段消失且不报错。现在先扫描 `has_dr` / `has_df` 再分派（DR 优先）。
- **`algodiff.transpose` 无法表达列置换**：原先只有「反转所有轴」一种形态，`axis=[1,2,0]` 这类置换写不出来，reshape/permute 的梯度只能绕行。现在增加 `axis~ : Array[Int32] = []`，adjoint 用逆置换 `inv[perm[i]] = i` 还原。
- **`ndarray.split` 拒绝负轴**：`concatenate`/`stack`/`sum` 都接受负轴，只有 `split` 直接抛 `InvalidArgument`，于是「负轴拼起来」的结果没法用负轴拆回去。现统一走 `_normalize_axis`。
- **`ndarray.softmax(标量)` 抛 `InvalidArgument`**：同一份 `log_sum_exp(标量)` 正常，softmax 却在轴归一化处失败。rank-0 只有单个元素，softmax 定义为 `1.0`，现在早返回 `{shape: [], data: [1.0]}`。

### Changed

- 变异点 M32 重新锚定到 `ndarray.split` 的分段和校验（原锚点「concatenate 拒绝标量」随分派重写消失，首次全量跑出现 SKIPPED）。
- `algodiff.concatenate` 的 DF 分支允许常量输入，并为常量补齐 `zeros` 切向（此前混合输入一律抛 `mixed types`）。
- `algodiff/ops_arr2.mbt` 去掉三处不可达 `match` 兜底，改用 `unpack_arr`；该文件覆盖率 58/60 → 78/78。

### Added

- `algodiff/ad_axis_contract_test.mbt`（5 项）：非自逆置换 `[1,2,0]` 的逐元素梯度（手算 `gx[1,2,3] = gy[2,3,1] = 24.0`）、默认转置自逆、`concatenate(axis=-1)` 反向切分、常量在前保留计算图、DF 常量切向为零。
- `ndarray/shape_axis_contract2_test.mbt`（2 项）：`softmax` 标量（含负数输入）、`split` 负轴与 `-rank` 越界、`split`/`concatenate` 负轴 round-trip。
- 变异点 M106–M112：softmax 标量早返回、`split` 轴归一化、transpose 逆置换与 adjoint 方向、concatenate 轴归一化/分派/常量切向。

### Metrics

- 测试 855 → 862（×4 后端 = 3448 全绿）；core 覆盖率 5621/5638 → 5647/5660（99.8%，`ops_arr2.mbt` 78/78、`real_ops.mbt` 94/94、`extra.mbt` 157/157）；变异 105 → 112 全 KILLED；台账 7 文件 / 17 单元 → 5 文件 / 13 单元。

## [0.3.30] - 2026-12-08

### Fixed

- **`squeeze` 静默接受任意轴**：`axis` 数组直接与维度下标比较，于是 `squeeze(x, axis=[-1])` 什么都不删（负轴永不等于 `0..<rank`），`axis=[5]` 也是静默 no-op。现在统一走 `_normalize_axis`，负轴按 `rank + ax` 计数、越界抛 `InvalidArgument`。
- **`squeeze` 会把长度不为 1 的维删掉**：`squeeze(of_array(6 值, [2,3]), axis=[0])` 返回 `shape=[3]` 但数据仍是 6 个元素——形状与缓冲区不再自洽，后续任何 `numel` 校验都会把它当成合法数组。现在显式拒绝，错误信息带轴号与实际长度。
- **`expand` 的 `d` 参数从未被使用**：函数体只用 `hi` 决定头/尾，`expand(x, 1)` 与 `expand(x, 0)` 完全相同。现在 `d` 是真正的插入位置（`0..=rank`，支持负值），`hi=true` 保留为「追加到末尾」的简写并优先于 `d`。
- **`concatenate` 拒绝负轴**：`stack`、`sum`、`softmax` 都接受负轴，只有 `concatenate` 直接 `ax < 0 → raise`。现在同样归一化，`axis=-1` 与 `axis=rank-1` 等价。
- **`concatenate` / `stack` 遇零长输入直接 native panic**：拷贝循环无条件先执行一次 `data[out_flat] = arr.data[arr_flat]`，零长输入上 `arr.data[0]` 越界，try/catch 接不住、整个测试进程中止。现在零长输入只参与形状校验与偏移累加，不进入拷贝循环。

### Changed

- `ndarray.squeeze` 与 `ndarray.expand` 增加 `raise`（越界轴 / 非 1 维 / 非法插入位置）；调用点在 `reduction.mbt` 内部，本身已声明 `raise`，无需改动。

### Added

- `ndarray/shape_axis_contract_test.mbt`（6 项）：squeeze 负轴与重复轴、越界与非 1 维抛错、expand 在头/中/尾与 `-1`、`concatenate` 负轴、`concatenate`/`stack` 零长输入、`stack` 负插入位置。
- 变异点 M99–M105：squeeze 用原始轴索引、跳过非 1 维检查、expand 忽略 `d`、concatenate/stack 保留原始负轴、两处零长输入守卫。

### Metrics

- 测试 849 → 855（× 4 后端 = 3420 全绿）；core 覆盖率 5612/5629 → 5621/5638（99.7%，`shape_ops.mbt` 186/186 全命中）；变异 98 → 105 全 KILLED；台账仍为 7 文件 / 17 单元。

## [0.3.29] - 2026-12-08

### Changed

- **`ndarray.sum/min/max` 改用 `axis~ : Int32? = None`（签名变更）**：旧实现写的是 `let ax = axis; if ax < 0 { 整数组归约 }`，而默认参数就是 `-1`——于是「显式指定最后一维」与「不传轴」完全等价，与 0.3.28 修的 `log_sum_exp` 是同一缺陷族。现在 `None` 才是整数组归约，`Some(ax)` 统一走 `_normalize_axis`（负轴按 `rank + ax`，越界抛 `InvalidArgument`）。
- **`compute` 的 `Op` 语义保持不变**（`axis < 0` 仍表示整数组归约），由 `eval` 侧新增的 `_op_axis` 转成 `None` 再交给 `@ndarray`。这样形状推断（`_infer_shape_fold`）与求值不会分叉成两套轴约定。
- `algodiff.sum` 同步改为 `Int32?`；adjoint 改用 `match captured_axis`，并在拿到真实原始形状后才归一化轴（前向 `@ndarray.sum` 已经校验过），因此删掉了构造期 `primal_shape` 匹配与一条不可达兜底分支。

### Added

- `ndarray/axis_index`：`_normalize_axis` 的公开形式，让 `@algodiff` 之类需要自行归约的包复用同一套轴规则，而不是各写一份。
- `ndarray/reduce_axis_test.mbt`（4 项）：`None` 与 `Some(-1)`/`Some(-2)` 的形状与数值对照、min/max 负轴、`Some(-rank-1)` 抛错、`axis_index` 契约。
- `algodiff/ad_coverage_test.mbt` 追加 2 项：负轴（`keep_dims` 两种）反向传播的逐元素梯度、默认整数组归约的梯度全 1。
- `compute/compute_wbtest.mbt` 追加 1 项：`Op::Sum/Min/Max` 在 `axis=-1` 上求值必须与形状推断同为「整数组归约」。
- 变异点 M92–M98：忽略请求轴、放过 `axis == rank`、adjoint 用未归一化的负轴、`eval` 把负轴当成真轴、整数组 adjoint 系数写错。

### Metrics

- 测试 842 → 849（× 4 后端 = 3396 全绿）；core 覆盖率 5595/5612 → 5612/5629（99.7%，新增 17 个代码单元全部命中）；变异 91 → 98 全 KILLED；台账仍为 7 文件 / 17 单元。

## [0.3.28] - 2026-12-08

### Fixed

- **`log_sum_exp` 把「显式负轴」当成「整数组归约」（语义错误）**：实现只判断 `axis < 0` 就返回全局 `log_sum_exp_`，而默认参数正是 `-1`。结果 `log_sum_exp(x, axis=-1)` 对任何多维输入都返回形状 `[1]` 的全局值，`axis=-2` 与 `axis=-1` 完全等价。现改为 `axis~ : Int32? = None`：`None` 才是整数组归约（保持 Owl 默认语义），显式轴（含负数）按 `rank + axis` 归一化并做上下界校验。`moon.mod` 层属签名变更，调用点需把 `axis=0` 写成 `axis=Some(0)`。
- **`softmax` 把任意负数轴折成最后一维**：`axis=-2` 在二维上被静默当成 `axis=1`，按列归一化的意图被执行成按行归一化——数值全合法，只是算错了轴。现用统一归一化，越界抛 `InvalidArgument`。
- **`sum_slices` 用轴号直接索引 `shape`**：`axis == rank` 触发 native `PanicError`（try/catch 接不住），`axis=-1` 返回与形状不自洽的结果。现归一化并校验；另修 `zeros([0,3])` 上的 `num_rows == 0` 除法中止，改为返回全 0（空和）结果。

### Added

- `ndarray/_normalize_axis`：负轴计数 + 上下界校验的唯一实现点，三个入口共用；错误信息带操作名、轴号与秩。
- `ndarray/axis_contract_test.mbt`（6 项）：默认全局归约、显式 `-1`/`-2` 语义、越界轴抛错（`axis=2` 与 `axis=-3`，后者此前是 panic）、`softmax` 列归一化对照、`sum_slices` 负轴与零前导块。
- M88–M91：轴边界检查删除、负轴折叠、零块除法、`softmax` 忽略轴参数。

### Changed

- 测试 836 → **842**（四后端 3368）；覆盖率 5585/5602 → **5595/5612（99.7%）**（新增 10 个代码单元全部命中）；变异 87 → **91**。
- 缺口台账不变（7 文件 / 17 单元），本轮新增代码无新增未覆盖单元。
## [0.3.27] - 2026-12-08

### Fixed

- **`gamma` 的负半轴符号分支从未被执行**：reflection 的符号项 `sgn` 只被 `Γ(−0.5)`（n 为偶数）覆盖，`sgn = +1` 的奇偶分支在整份测试里零命中。若奇偶判断写反，`Γ(−1.5)`、`Γ(−2.5)` 会整体变号而旧用例仍然全绿。现补 `Γ(−1.5) = 4/3·√π`、`Γ(−2.5) = −8/15·√π`、`Γ(−3.5) = 16/105·√π` 与负半轴递推自洽断言。
- **`diag` 负偏移在高矩阵上走的分支未被验证**：`n = if rows + kv < cols { rows + kv } else { cols }` 的第二条只在「高矩阵」出现，此前只有 2×5 宽矩阵用例。5×2、k=-1/-3 的用例现已锁定列钳位，避免把列数当行数读越界。

### Added

- **6 个 `undiagnosed` 缺口全部下钻到具体行/分支**（0.3.26 台账把它们的 `review_by` 定在本版本）：`gamma.mbt` 符号奇偶、`order.mbt` 降序比较器的相等分支、`neuron.mbt` 的 `_min_scalar` 上钳位（ReLU6 / HardSigmoid 饱和区）、`matrix.mbt` 的 `diag` 列钳位、`shape.mbt` 的「输入无 shape 槽位」两侧兜底。新增 `maths/gamma_parity_test.mbt`、`stats/order_desc_test.mbt`、`neural/neuron_clamp_test.mbt`、`ndarray/diag_neg_offset_test.mbt`、`compute/broadcast_empty_shape_wbtest.mbt`。
- **M85–M87 变异点**：gamma 符号反转、relu6 上限 6→5、diag 列钳位退化为 `rows + kv`。
- **`nn_pool` 的 `cnt == 0` 分支改判为不可达并附证明**：SAME padding 下 `out = ceil(in/stride)`、`pad = max((out-1)*stride + k − in, 0)/2`，故窗口起点 `s = (out-1)*stride − pad < in` 且 `s + k − 1 ≥ 0`，每个窗口至少覆盖一个输入元素。台账里写明「只有放开 Valid/显式 padding 才会变成可测，届时不应保留死分支」。

### Changed

- 覆盖率 5579/5602 → **5585/5602（99.7%）**；测试 829 → **836**；变异 84 → **87**；缺口台账 12 文件/23 单元 → **7 文件/17 单元**，`undiagnosed` 归零。
## [0.3.26] - 2026-12-08

### Added

- **控制卡 `scripts/control_card.mjs` + 台账 `docs/quality-ledger.json`**：把质量指标从「每次发版手改约 20 处文档」改为单一机器可读副本 + 可执行校验。脚本做四类检查：阈值漂移（`coverage_pct_min` 必须 ≥ 90、变异必须 1.0）、传感漂移（台账的缺口数字必须与 `moon coverage report` 逐文件相等）、证据链自洽（缺口之和必须等于基线蕴含的未覆盖单元数）、缺口到期（`review_by` ≤ 当前版本即失败）。四类检查均用临时台账验证过会红。
- **`docs/control-loop.md`**：把工程控制论的四层闭环裁剪到本库——技术闭环（编译/测试/变异/文档）、可靠性闭环（缺陷→根因→回归→变异→台账）、治理闭环（版本节奏与缺口预算）、组织闭环（`moon publish` 由维护者执行）。同时明确拒绝套用 SLO / 错误预算 / DORA / MTTD，因为本库没有线上流量，套用会变成指标剧场。
- **缺口台账分类**：12 个文件 / 23 个单元，按 `undiagnosed` / `language_exhaustive` / `defensive_unreachable` 三类登记，每条带 owner、`review_by` 与到期动作；6 个 `undiagnosed` 项一律把 `review_by` 定在 0.3.27，不允许无限期挂账。

### Fixed

- **`AGENTS.md` 的变异点数停在 23**：实际已是 84，属于典型的「手工同步文档 → 数字漂移」。这类漂移是引入控制卡的直接动因：数字应该由传感器校验，而不是靠人记忆维护。
## [0.3.25] - 2026-12-08

### Fixed

- **`kendall_tau` 不校验两个样本等长（真实缺陷）**：配对循环的边界取自 `x0.length()`，却用它索引 `x1`。`kendall_tau([1.0,2.0,3.0], [1.0])` 读到 `x1[1]` 越界，native `PanicError` 中止进程（探针复现）；反方向 `x0` 短、`x1` 长时不报错，多出来的样本被静默丢弃，返回一个基于「截断后样本」的 τ——数值看起来完全合法。现在要求两者等长，否则 `InvalidArgument("kendall_tau: samples differ in length (3 vs 1)")`。

### Added

- `stats/kendall_guard_test.mbt`（2 项）：三种不等长组合（`x1` 短、`x0` 短、`x1` 长）全部抛错，等长但少于 2 个元素仍报原有错误；等长样本的数值不回归（完全一致 `1.0`、完全反向 `-1.0`、含 tie 的 `2/3`）。
- `scripts/mutation_test.mjs` 新增 M84（长度守卫），共 84 个变异点。
## [0.3.24] - 2026-12-08

### Fixed

- **`scani` / `scan` 的 `axis` 越界直接 panic（真实缺陷）**：`scani` 只把负数轴统一当成「最后一维」，从不校验上界。`scani(f, zeros([2,2]), axis=2)` 去取 `x.shape[2]`，native `PanicError` 中止进程（探针复现）。现在 `axis` 必须在 `[-rank, rank)` 内，否则 `InvalidArgument("scani: axis 2 out of bounds for rank 2")`。
- **负数轴不论大小都等于「最后一维」（同函数的语义错误）**：`axis=-2`、`axis=-7` 都被当成 `rank-1`，用户以为在按行扫描，实际按列扫。现在负数轴按 `rank + axis` 归一化，`-2` 在二维数组上真的是第 0 轴。
- **`scan` / `scani` 签名改为 `raise`**，`ndarray/pkg.generated.mbti` 同步。

### Added

- `ndarray/scan_axis_guard_test.mbt`（3 项）：四组越界轴对 `scan` / `scani` 双查；`-2`/`-1` 与 `0`/`1` 的逐元素等价（附显式累加值，避免只测别名）；零长轴与 rank-0 输入的行为。
- `scripts/mutation_test.mjs` 新增 M82–M83（轴范围守卫、负数轴归一化），共 83 个变异点。
## [0.3.23] - 2026-12-08

### Fixed

- **`of_array` / `of_arrays` 不校验源数据长度（真实缺陷）**：`of_array([1.0, 2.0], [3])` 按 `numel(shape)` 逐个读源数组，源短一个元素就 `PanicError` 中止进程（探针确认）。反向的静默错误同样存在：源比形状长时多出来的元素被直接丢弃，调用者拿到的是「成功」但少了一截数据的数组。现在要求 `arr.length() == numel(shape)`，否则 `InvalidArgument("of_array: source has N elements but shape needs M")`。
- **`of_arrays` 的参差行**：列数取首行长度，短行越界读（`PanicError`）、长行尾部被静默截断。现在逐行比对，不一致即 `InvalidArgument("of_arrays: row i has N elements, row 0 has M")`。
- **两个函数签名改为 `raise`**：`ndarray/pkg.generated.mbti` 同步；仓库内 7 处测试辅助函数（`_adc_const`、`_bc_arr`、`_ba_mat`、`_tc_arr`、`_aud_mat`、`_arr`、`_eg_arr`）随之标注 `raise`。

### Added

- `ndarray/creation_guard_test.mbt`（2 项）：短源 / 长源 / 形状元素数为 0 的对齐检查；参差行（含首行为空）四组拒绝；合法 2×3、1×1、`[0,0]`、`[1,0]` 形状的值与形状核对。
- `scripts/mutation_test.mjs` 新增 M80–M81（两处长度守卫），共 81 个变异点。
## [0.3.22] - 2026-12-07

### Fixed

- **`to_rows` / `to_cols` 在非二维输入上直接读 `shape[1]`（真实缺陷）**：一维输入 `shape` 只有一项，取 `shape[1]` 立刻 `PanicError` 中止进程；三维输入 `shape[0]` / `shape[1]` 恰好是前两维，函数只读前 `r*c` 个元素并把结果标成二维——静默截断，比 panic 更难发现。两者现在都先校验秩为 2，否则 `InvalidArgument("to_rows: input must be 2-D")` / `("to_cols: input must be 2-D")`。
- **签名随之变为 `raise`**：`Arrays[Ndarray]` 的返回契约多了一条「输入必须二维」，`ndarray/pkg.generated.mbti` 同步更新。

### Added

- `ndarray/matrix_guard_test.mbt` 新增 1 项：一维 / 三维输入对两个函数全部抛错；`of_rows ∘ to_rows` 与 `of_cols ∘ to_cols` 对 2×3 矩阵逐元素还原（形状与数据双向核对）；`[0,0]` / `[0,3]` / `[3,0]` 三种零长形状的分段结果，含 `to_cols(zeros([0,3]))` 返回的 3 个空向量。
- `scripts/mutation_test.mjs` 新增 M78–M79（两处秩守卫），共 79 个变异点。
## [0.3.21] - 2026-12-07

### Fixed

- **`copy_row_to` / `copy_col_to` 对非二维矩阵 panic、对二维向量静默写错（真实缺陷）**：两者都直接取 `mat.shape[1]`，一维 `mat` 立刻 `PanicError`（探针实测进程 abort）。另一条更隐蔽：`vec` 只校验 `data.length()`，所以 `vec` 为 `[1, n]` 的二维数组时长度恰好匹配并「成功」写入——调用者以为传的是向量，实际绕过了形状契约。现在 `mat` 必须二维、`vec` 必须一维，否则 `InvalidArgument`。

### Added

- `ndarray/copy_guard_test.mbt`（1 项）：两个函数对一维/三维 `mat` 与二维 `vec` 全部抛错；合法路径逐元素核对（写第 1 行、写第 2 列）。
- `scripts/mutation_test.mjs` 新增 M74–M77：两个函数各自的 `mat` / `vec` 秩守卫，共 77 个变异点。

## [0.3.20] - 2026-12-07

### Fixed

- **`linalg` 的八个矩阵入口对非二维输入直接 panic（真实缺陷）**：`lu` / `det` / `logdet` / `inv` / `linsolve_lu` / `chol` / `qr` / `rank` 第一行就取 `a.shape[1]`，一维输入只有一项，native `PanicError` 中止进程（`try/catch` 接不住）。探针实测 `det([1,2,3])` 即 abort。现在统一走 `_require_2d(op, a)`，抛 `InvalidArgument("<op>: input must be a 2-D matrix")`。
- **三维输入被静默当成扁平 `n×n`**：`chol` 对 `[2,2,2]` 的输入 `shape[0] == shape[1] == 2`，方阵检查通过，随后只读前 4 个元素并返回一个「合法」结果——比 panic 更危险。同一个守卫一并封掉。

### Added

- `linalg/rank_guard_test.mbt`（2 项）：八个入口对一维与三维输入全部抛 `InvalidArgument`；二维路径不回归（`det`、`inv·A ≈ I`、`L·Lᵀ`、`Q·R`、`rank`）。
- `scripts/mutation_test.mjs` 新增 M67–M73：七个入口的秩守卫逐个删除，共 73 个变异点（`rank` 的守卫由 `qr` 的守卫兜底，属同语义双保险，不设变异点）。

## [0.3.19] - 2026-12-07

### Fixed

- **`get_slice` / `set_slice` 的越界 spec 直接 panic（真实缺陷）**：spec 展开前不校验维度。`get_slice([[0, 5]], of_array([1,2,3],[3]))` 生成索引 `0..5`，读 `x.data[3..5]` 越界，native 抛 `PanicError`——`try/catch` 接不住的进程级中止；`[[5]]`、`[[-9]]`、`[[-9, 1]]` 同理。带符号步长也能走出维度：`[[0, 2, -1]]` 生成 `0, -1, -2`。现在先校验 `start ∈ [0, dim)`，再逐个校验生成出的索引，越界统一抛 `InvalidArgument`（`slice: start … out of bounds` / `slice: index … out of bounds`）；`set_slice` 共用同一套展开逻辑，一并受保护。
- **spec 数量多于秩时读 `dims[rank]` panic**：`get_slice([[0], [0]], zeros([3]))` 在 `_expand_slice_indices` 里越界。现在抛 `InvalidArgument("slice: 2 axis specs for a rank-1 array")`。
- **零长维度让拷贝循环跑一次空缓冲区（真实缺陷）**：`get_slice([], zeros([0, 3]))` 的 `numel = 0`，但 `while` 循环仍进入一次并写 `data[0]`，`PanicError`；`set_slice` 同样。现在 `numel == 0` 时 `get_slice` 直接返回同形状空数组、`set_slice` 直接返回原数组。
- **删掉一处冗余守卫**：原先 `stop` 的独立越界检查被逐索引检查完全覆盖（同一种错误、同一类异常），保留会让「去掉 stop 检查」成为等价变异。合并为单点校验后，改由「负 stop 归一化」变异点守护。

### Added

- `ndarray/slice_guard_test.mbt`（4 项）：6 组越界 spec 对 `get_slice`/`set_slice` 均抛错、spec 数量多于秩、零长维度（`[0,3]` 与 `[3,0]`、`set_slice` no-op）、合法切片不回归（负单索引、`[0,-1]`、`[-1,0]` 降序、`[0,2,2]` 步长）。
- `scripts/mutation_test.mjs` 新增 M61–M66：spec 数量守卫、start 上界、负 stop 归一化、逐索引越界、`get_slice`/`set_slice` 空缓冲区短路，共 66 个变异点。

## [0.3.18] - 2026-12-07

### Fixed

- **`ndarray.draw` 把抽出的索引列表当成切片范围（真实缺陷）**：`get_slice` 的每维 spec 语义是 `[start]` 单点、`[start; stop]` 范围、`[start; stop; step]` 步长范围。`draw` 在 `count > 1` 时把 `indices`（如 `[0, 3, 1]`）整个塞进 spec，于是被解释成**从 0 到 3 的连续范围**：输出长度与 `count` 无关，返回的 `indices` 与实际抽出的块对不上。旧用例只断言 `shape[1]`，`shape[0]` 恰好偶合时通过，缺陷因此长期潜伏；`compute` 侧曾为此写了「循环 count 次单抽再 concatenate」的绕行。现在按 `outer × count × inner`（`inner = prod(dims[axis+1..])`）块直接 gather，保留重复与顺序；新增 `count < 0` 守卫，`count == 0` 返回轴长 0。
- **`ndarray.one_hot` 越界索引静默变成全零行（真实缺陷）**：范围外索引此前被 `if idx >= 0 && idx < depth` 直接跳过，产出看似合法的全零 one-hot，下游训练拿不到任何信号却不报错。现改为 `raise InvalidArgument`，并补「输入必须 1-D」「`depth >= 0`」两条守卫；签名改 `raise`，`pkg.generated.mbti` 同步。
- **`compute` 的 `Draw` 去掉绕行**：因上面的缺陷，`eval` 原先循环 `count` 次 `draw(x, 1)` 再 `concatenate`；现在一次 `@ndarray.draw` 即可，与 `@ndarray` 语义对齐，`Draw(0)` / `Draw(-1)` 仍抛 `InvalidArgument`。
- **`compute` 的 `OneHot` 收敛到 `@ndarray.one_hot`**：删除重复的 `_one_hot` 校验循环（13 个覆盖单元），守卫只保留一份实现，避免两处规则漂移。

### Added

- `ndarray/draw_test.mbt`（4 项）：轴 0 行随 `indices`、轴 1 列采样、三维中间轴（`outer > 1` 且 `inner = 2`）的块布局、`count = 0` / `count > dim`（有放回）与负 `count` 守卫。
- `ndarray/one_hot_test.mbt`（2 项）：`index == depth` / 负索引抛错、二维输入与负 `depth` 抛错、空输入 `[0]` 返回 `[0, depth]`。
- `compute/draw_parity_wbtest.mbt`（2 项）：`Op::Draw` 的输出必须是整行/整列拷贝（行内差值恒定、列不跨行），能抓住块步长错位。
- `scripts/mutation_test.mjs` 新增 M55–M60：draw 输出轴长、draw 外层步长、one_hot 高索引/秩/负深度守卫、`Draw` 零 count 守卫，共 60 个变异点。

## [0.3.17] - 2026-12-07

### Fixed

- **`of_rows` / `of_cols` 用首个元素的「行数」当行长（真实缺陷）**：两者都写 `let c = arrs[0].shape[0]`。传入 `[1, 2]` 这种一维长度 2、但要按「一行两列」解释的元素时，`shape[0]` 是 1，于是结果变成 `[n, 1]`,第二列被**静默丢弃**（探针实测 `of_rows([of_array([1,2],[1,2]), of_array([3],[1])])` 返回 `[2, 1]` 且值错位）；长度不齐时则读穿短缓冲区直接 panic（`of_cols` 探针确认）。
- 现在两者都要求「每个元素必须是一维、且长度一致」，否则 `raise InvalidArgument`（`of_rows: rows must be 1-D` / `rows must all have the same length`，`of_cols` 对应列语义）；空列表明确返回 `[0, 0]`。签名改为 `raise`，`pkg.generated.mbti` 同步。

### Added

- `ndarray/matrix_guard_test.mbt` 追加 1 项：等长一维行的正例（逐元素核对）、空列表 `[0, 0]`、行长不齐/首个元素为二维/后续元素为二维四类输入全部抛错。
- `linalg/linalg_edge_test.mbt` 追加 1 项 **0×0 契约**：`det = 1`（空乘积）、`logdet = 0`、`rank = 0`、`trace = 0`、`lu`/`inv`/`chol`/`qr` 均返回 `[0, 0]`、`linsolve_lu(0×0, [0,1])` 返回 `[0, 1]`——这些行为本来就是对的，但此前没有任何用例，属于随时可能被“修坏”的隐性契约。
- `scripts/mutation_test.mjs` 新增 M51–M54：`of_rows`/`of_cols` 对首元素与后续元素的秩守卫，共 54 个变异点。

### Verified

- `moon test --target all`：806 测试 × 4 后端全绿（共 3224 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5552/5579 = 99.5%**（0.3.16 为 5540/5569）；`ndarray/matrix.mbt` 96 → 108/109、`linalg/linalg.mbt` 184/187。
- 变异 **54/54 KILLED**。M51/M54 第一次跑时 SURVIVED：用例只把二维元素放在**第二个**位置，被「后续元素」守卫接住了，首元素守卫没被测到；补上 `of_rows([matrix_row])` 单元素用例后才杀掉。

## [0.3.16] - 2026-12-07

### Fixed

- **`svd` 的零奇异值列不是单位向量（契约不符）**：`_svd_core` 只对 `sigma > 0` 的列做归一化，零奇异值列（全零矩阵、秩亏矩阵）留成零向量，与文档写的「U 列正交」直接矛盾——`UᵀU` 出现 0 对角线，做投影/求零空间会得到零基。现在对每个零奇异值列用标准基做两遍 Gram–Schmidt 补齐，保留第一个残差范数 > 0.5 的候选；零奇异值对 `A = U·diag(S)·Vᵀ` 无贡献，因此补齐不改变重建结果。`linalg/svd.mbt` 覆盖率 64/64 = 100%。
- **三角/对角/对称谓词在一维输入上 panic**：`is_triu` / `is_tril` / `is_diag` / `is_symmetric` 直接读 `shape[1]`，传向量即越界 panic。四者现在先判秩，非 2-D 返回 `false`（向量既不是三角矩阵也不是对角矩阵，返回 `false` 比中止进程更合理），签名不变。
- **`trace` 在一维输入上 panic**：`linalg.trace` 与 `ndarray.trace` 同样读 `shape[1]`。两者改为 `raise InvalidArgument("trace: input must be 2-D")`；`compute` 的 `Trace` 节点本来就有 `_require_rank(..., 2, ...)`，调用链不受影响。
- **`ndarray.diag` 在一维输入上 panic**：改为 `raise InvalidArgument("diag: input must be 2-D")`，与 0.3.11 起 `get`/`set`、0.3.15 起 `row`/`rows` 的守卫风格一致。

### Added

- `linalg/svd_test.mbt` 追加 2 项：全零 `3×2` 矩阵（`S = [0, 0]`、`U`/`V` 仍列正交、重建全零）、`1×3` 与 `3×1` 退化形状（`S = 5`、`u = [0.6, 0, 0.8]`、`rank = 1`）。
- `linalg/linalg_edge_test.mbt` 追加 2 项：四个谓词对向量/三阶张量返回 `false` 且 2-D 正例不变；`trace(向量)` 抛 `InvalidArgument`、`trace(2×2)` 仍为 5。
- `ndarray/matrix_guard_test.mbt` 追加 1 项：`diag`/`trace` 对一维与三阶输入抛错，`diag`/`trace` 的 2-D 正例不变（包括 `[2, 3]` 的 `trace = 6`）。
- `scripts/mutation_test.mjs` 新增 M45–M50：`is_triu`/`is_diag` 秩守卫、`linalg.trace`/`diag` 秩守卫、零奇异值列补齐、补齐时的 Gram–Schmidt 投影，共 50 个变异点。

### Verified

- `moon test --target all`：804 测试 × 4 后端全绿（共 3216 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5540/5569 = 99.5%**（0.3.15 为 5513/5542）；`linalg/svd.mbt` 64/64 达 100%，`linalg/linalg.mbt` 184/187、`ndarray/matrix.mbt` 96/99。
- 变异 **50/50 KILLED**。
- 过程中 M50 第一版（去掉补齐列的归一化）被判为等价变异：标准基候选的范数本就是 1，除以 `nrm` 是恒等操作。换成「跳过 Gram–Schmidt 投影」后，新增的秩亏用例 `[[1,1],[1,1]]` 才真正杀掉它——说明变异点本身也需要被验证，不能只看 KILLED 数量。

## [0.3.15] - 2026-12-07

### Fixed

- **`linsolve_lu` 的一维右端项直接 panic**（本版主缺陷）：函数先校验 `b.shape[0] != n`（一维向量恰好通过），随后读 `b.shape[1]` 取列数——一维输入的 `shape` 只有一项，native 直接 `PanicError` 中止进程，wasm/js 拿到越界值。现在前置 `b.shape.length() != 2` 抛 `InvalidArgument("linsolve_lu: b must be a 2-D matrix")`，文档注明「向量解请 reshape 成 `[n, 1]`」。
- **计算图 `Row` 在零行二维输入上 panic**：`eval_node(Op::Row, [zeros([0, 2])])` 走 `2 => @ndarray.rows(x, [0])`，读第 0 行的空缓冲区越界。现在 `shape[0] == 0` 时抛 `InvalidArgument("Row requires a non-empty input")`。
- **`Row` 的形状推断对零行输入撒谎**：`_infer_shape_row` 对任意 2-D 输入都报 `[1, cols]`，`[0, c]` 也报 `[1, c]`，而这样的输出根本取不到。现在 `s[0] > 0` 才给 `[1, cols]`，否则 `[None]`，与 `eval` 的拒绝保持一致。
- **`row` / `rows` 的索引未校验（越界读写）**：`@ndarray.row(a, -1)` 用负索引计算偏移后直接读 `data`，`rows` 里任一坏索引同理；native 越界 panic，等价于读坏内存。两者现在先校验秩为 2（`InvalidArgument`），再逐索引校验 `0 <= idx < row_num(x)`（`OutOfRange`），空索引列表仍合法返回 `[0, cols]`。签名相应改为 `raise`（与 0.3.11 的 `get`/`set` 守卫一致），`pkg.generated.mbti` 已同步。

### Changed

- `linalg` 私有 `_lu_decompose` 删掉从未使用的 `m` 参数：它按 `FixedArray::make(n * n, ...)` 分配却按 `m * n` 拷贝，`m > n` 时会写穿缓冲区。四个调用方（`lu`/`det`/`logdet`/`linsolve_lu`）本来就都传 `n`，去掉参数即消除该隐患。

### Added

- `linalg/linalg_edge_test.mbt` 追加 1 项：一维右端项必须抛错，`[n, 1]` 正例仍解得 `[2, 1]`。
- `ndarray/matrix_guard_test.mbt`（2 项）：`row`/`rows` 的负索引与越界索引全部抛 `OutOfRange`、非 2-D 输入抛 `InvalidArgument`、空索引列表返回 `[0, cols]`、正例逐元素核对。
- `compute/eval_guard_wbtest.mbt` 追加 1 项：`Row` 对 `[0, 2]` 抛错，且 `infer_shape` 对 `[0, 2]` 返回 `[None]`、对 `[3, 2]` 仍返回 `[1, 2]`。
- `scripts/mutation_test.mjs` 新增 M40（`linsolve_lu` 接受一维右端）、M41（`Row` 读空输入第 0 行）、M42（零行输入仍报 `[1, cols]`）、M43/M44（`row`/`rows` 丢失负索引守卫），共 44 个变异点。

### Verified

- `moon test --target all`：798 测试 × 4 后端全绿（共 3192 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5513/5542 = 99.5%**（0.3.14 为 5499/5528）；`compute/eval.mbt` 388/388 达 100%，`ndarray/matrix.mbt` 84 → 92/95、`linalg/linalg.mbt` 172 → 174/177、`compute/shape.mbt` 438 → 440/442。
- 变异 **44/44 KILLED**（M40–M44 首轮即被杀）。
- 三处新守卫都是「先复现 panic、再改抛错」：`linalg/tmp_repro_test.mbt` 与 `compute/tmp_repro_wbtest.mbt` 草稿确认 native 直接 `PanicError` 中止测试进程后，才落成正式回归用例。

## [0.3.14] - 2026-12-07

### Fixed

- **非方阵 `jacobian` 返回转置形状**（本版主缺陷）：`algodiff/api.mbt` 的 `jacobian_prime` 在 `m > n` 分支把 n 个 JVP（各自 `[1, m]`）直接 `concatenate(axis=0)` 拼成 `[n, m]`；`m <= n` 分支把 m 个 JTV（各自 `[1, n]`）拼成 `[m, n]` 后又 `transpose` 成 `[n, m]`。两条路径实际都返回 J^T，只有方阵时 shape 相同才被掩盖，`hessian` 又因 H 对称一直正确。现在两个分支统一输出 `[m, n]` 的 J（`m > n` 补 `transpose`，`m <= n` 去掉 `transpose`），并在文档注明“shape `[m, n]`（outputs × inputs），与 Owl 一致”。
- 既有用例 `algodiff/ad_coverage_test.mbt` 的 wide jacobian 段原本断言的是 J^T 布局（`jd[2] = 3`、`jd[3] = 4`），随本次修复改为断言 `shape == [3, 2]` 与 J 的行主序值（`jd[1] = 4`、`jd[2] = 2`、`jd[5] = 6`）——这条断言此前把错误方向“锁死”了。

### Changed

- `misc/countmin.mbt` 的 `cms_incr`/`cms_count` 删掉 `if raw < 0 { raw + s.w }` 回绕：`_hash31` 末尾 `& _bigprime`（2^31 - 1）已保证非负，两条负索引分支恒假。改为直接 `_hash31(x, ai, bi) % s.w` 并加注释说明为何不需要回绕。该文件覆盖率随之达 35/35 = 100%。

### Added

- `algodiff/jacobian_shape_test.mbt`（3 项）：tall `[3, 2]` 的 J 行主序 `[1, 4, 2, 5, 3, 6]`、wide `[1, 2]` 的 `[3, 2]` 形状、方阵非对称映射 `w^T = [[1, 3], [2, 4]]` 且 `hessian` 仍为 `2I`。
- `ndarray/branch_arms_test.mbt`（4 项）：`get_slice` 负索引 `[[-1]]`、显式降序步长 `[[], [2, 0, -1]]`、无步长时按边界自动降序 `[[1, 0]]`；`scan` 在单元素 lane 上返回原样副本；`diag` 的 `k = ±5` 越界返回空与 `k = ±1` 正例；`trace` 的 tall `[4, 1]` 与 wide `[1, 4]`。
- `stats/branch_arms_test.mbt`（4 项）：单元素 `variance`/`std` 为 0；`kendall_tau` 长度 < 2 抛错、完全一致对为 1.0；`sort(inc=false)` 降序；`gamma(-0.5)`、`log_gamma(-1.5)`、`log_gamma(-0.25)` 的负半轴反射值（用 Python `math.lgamma` 独立核对）。
- `neural/neuron_parts_wbtest.mbt` 的 dropout 用例补一条 `train=false` 标量直通断言（不新增测试计数）。
- `scripts/mutation_test.mjs` 新增 M39（非方阵 jacobian 丢掉 `transpose` 回到 J^T），共 39 个变异点。

### Verified

- `moon test --target all`：794 测试 × 4 后端全绿（共 3176 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5499/5528 = 99.5%**（0.3.13 为 5498/5532 = 99.4%；分母下降 4 因为删掉 count-min 两处死分支、jacobian 两处 `if` 合并）。`misc/countmin.mbt` 35/35、`ndarray/matrix.mbt` 84/87、`ndarray/slicing.mbt` 66/67。
- 变异 **39/39 KILLED**（M39 首轮即被杀）。
- 剩余未覆盖点仍是“构造器穷尽所需的通配/防御分支”（`ops_arr` 的 `primal_` 兜底、`reverse` 遍历的 `_ => continue`、`nn_backward_pool` 在 `Same` 填充下不可达的 `cnt == 0`），已在 `docs/assessment.md` 缺口表逐条标注，未用排除注释绕过门槛；`moon coverage report -f full_summary` 仍报 29 个“表达式/区域”级缺口，而 `-f caret` 只列 10 行，无工具可定位到行。

## [0.3.13] - 2026-12-07

### Fixed

- **广播反向在“增加前导维”时直接抛错**（本版主缺陷）：`algodiff/ops_piso.mbt` 的私有 `squeeze_broadcast` 原来一旦发现梯度秩高于操作数秩就 `raise InvalidArgument("squeeze_broadcast: dimension mismatch")`。于是 `grad(fn(x) { sum_(add(ones([2, 2]), x)) }, pack_arr([1, 2]))` 这类前向完全合法的广播，反向会直接失败。现在先用 `sum(axis=0, keep_dims=false)` 循环消掉多出来的前导维，再从**最后一个轴往前**收缩被拉伸的轴（轴下标不会因前一次收缩而错位），并且被拉伸轴的归约使用 `keep_dims=true`，使 `[2, 1]` 这类操作数的梯度保持 `[2, 1]` 而不是塌成 `[2]`。
- **`relu_mask` 对嵌套节点返回全零**：原来 `match primal_(x) { F, Arr, _ => zero(x) }` 的 `_` 分支不可达，`DF`/`DR` 输入被当作“未知”返回零掩码。改为按构造器递归剥离一层，前向/反向节点现在得到其 primal 的真实 ReLU 子梯度。

### Changed

- `compute/graph.mbt` 的 `invalidate` 改用 `stack.remove(stack.length() - 1)` 取栈顶，删掉 `match stack.pop() { None => () | Some(...) => ... }` 里恒不可达的 `None` 分支（与 `algodiff/reverse.mbt` 的遍历写法统一）。
- `algodiff/ops_arr2.mbt` 的 `concatenate` 前向分支删掉对 `concatenate(primal_arrs)` 结果再做 `match cp { DF(...) => ... | _ => ... }` 的死分支：这里两侧输入都是纯数组，`cp` 必然是 `Arr`，直接沿用最后一个前向操作数的 tag。
- `algodiff/ops_piso.mbt` 的广播反向全程使用 `T` 级 `sum`，不再需要 `unpack_arr`/`pack_arr` 往返。

### Added

- `algodiff/broadcast_bwd_test.mbt`（5 项）：`[2]` 广播到 `[2, 2]` 的前导维求和（值 2/2）、`[1, 3]` 拉伸轴求和后仍为 `[1, 3]`（值全 2）、标量广播到 `[2, 2]` 得 4、广播减法保持负号、非均匀权重下前导维归约必须按列求和（[4, 6] 而非 [3, 7]）。
- `algodiff/ad_internal_wbtest.mbt`（8 项，白盒）：`_prepend2` 保留既有元素；`set_slice` 对标量直接返回、对 `DF` 原样透传；`relu_mask` 剥离 `DF`（正→1、负→0）与 `DR`（经 `mul` 构造的反向节点）；反向过程中新建的前向节点（tag 更新）走 `DF×DR` 的 `cmp_tag == 1` 分支（`grad` 内 `diff_prime(v => add(v, x))`，seen=4、梯度 6）；反向遍历跳过 primal 叶子（`add(x, 2)` 梯度 1、`mul(add(x, 2), 3)` 梯度 3）；`concatenate` 前向分支拒绝混合类型。
- `algodiff/ad_api_guard_test.mbt`（3 项）：`grad` 输出非标量抛错、`jacobianv_prime` 切向形状不符抛错（同形正例）、`jacobianTv_prime` 输出向量形状不符抛错（同形正例）。
- `algodiff/ops_arr_guard_test.mbt`（2 项）：`concatenate` 拒绝“数组头 + 标量尾”、标量 `softmax` 返回 1。
- `ndarray/edge_branches_test.mbt`（10 项）：`min_`/`max_`/`mean_` 空数组抛错；`reshape` 的 `[-1, 4]` 不可整除、双 `-1`、显式 `-2`，以及 `[3, -1]` → `[3, 2]` 正例；`concatenate([])`/`stack([])`；`fma` 形状不等时走广播两遍回退；`add_inplace` 形状不匹配；`equal` 秩/形状不等与 `not_equal`；`greater_equal`/`less_equal` 的 false 分支；`dawsn` 逐元素；空 1-D `softmax` 返回 `[0]`；`conv3d` 核 rank≠5 抛错。
- `compute/eval_guard_wbtest.mbt`（6 项）：`Op::Draw` 的 0 与负索引、`Op::ColNum` 非 2D、`Op::Row` rank>2、`Op::Rows([0])` 非 2D、`Op::Reshape([-2])`、`get_node_value` 对未赋值节点抛错，各配一个正例。
- `neural/neuron_parts_wbtest.mbt`（5 项）：`neuron_input`/`neuron_linear` 的 `mkpri`/`mkadj`/`mkpar` 与 `get_in_shape`/`get_out_shape`、`LinearNoBias` 三件套、`Dropout` 标量直通与 `Arr` 在 `train=false` 时直通、`_min_scalar` 的标量与 `Arr` 两条路径。
- `optimise/params_branch_wbtest.mbt`（4 项）：`Momentum::Standard` + `Clipping::Value` 的 `minimise_fun` 路径、`Stopping::Const` 首轮 `break`、`Clipping::Value` 三端、`Clipping::L2norm` 的缩放与不变。
- `maths/special_edge_test.mbt`（3 项）：`log_gamma(NaN)`、`log1mexp` 两段分支、`log1pexp` 的饱和与零。
- `stats/sample_guard_test.mbt`（3 项）：`choose` 越界抛错与正常抽取、`cov` 长度不等抛错与总体协方差、`argsort` 降序平局稳定。
- `scripts/mutation_test.mjs` 新增 M36（前导维归约轴错误）、M37（`relu_mask` 丢弃前向节点）、M38（被拉伸轴的收缩顺序错误），共 38 个变异点。

### Verified

- `moon test --target all`：783 测试 × 4 后端全绿（共 3132 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5498/5532 = 99.4%**（0.3.12 为 98.1%）；`algodiff/ops_piso.mbt` 172/172、`algodiff/ops_siso.mbt` 135/135、`algodiff/ops_arr_ext.mbt` 83/83、`compute/eval.mbt` 386/386、`compute/graph.mbt` 60/60、`ndarray/arithmetic.mbt` 118/118、`ndarray/comparison.mbt` 125/125、`ndarray/reduction.mbt` 69/69、`ndarray/shape_ops.mbt` 177/177 全部达 100%。
- 变异 **38/38 KILLED**（M36–M38 首轮即被杀）。
- 未覆盖残留 34 行中，`ops_arr`/`reverse`/`nn_backward_pool` 的若干行为“构造器穷尽所需的通配/防御分支”，已在 `docs/assessment.md` 缺口表逐条标注，未用排除注释绕过门槛。
## [0.3.12] - 2026-12-07

### Changed

- **`algodiff.shape` 去掉不可达分支**：原来 `match primal_(x) { F | Arr | _ => raise }`，而 `primal_` 必然递归到 `F`/`Arr`，`_` 分支永不执行。改为按构造器递归（`DF`/`DR` 各自下沉一层），`shape` 因此不再需要 `raise`，`arr_shape` 的 `raise` 也一并去掉。
- **`algodiff.copy_primal_` 去掉不可达分支并改为递归剥离**：`match primal(x)` 之后的 `_` 分支同样不可达。改为按构造器匹配，嵌套 `DF`/`DR` 递归剥离，返回值不再与输入的 primal 数组共享引用（此前 `_` 分支的注释已承认只剥一层）。
- 删除 `ndarray.get` / `ndarray.set` 中逐维校验之后的扁平范围检查（`idx < 0 || idx >= data.length()`），该检查在 `_check_index` 之后恒为假，属 0.3.11 自身引入的死分支。

### Added

- `algodiff/piso_matmul_test.mbt`（3 项）：双标量 `matmul`（`ff_aa`）、同节点前向 `matmul(v, v)`（`df_dab`，梯度 `2x`）、标量×前向节点（`df_da` 混合）。
- `algodiff/primal_edge_test.mbt`（6 项）：标量 `arr_shape` 为空、`is_float`/`is_arr` 穿透 `DF`（含 Owl 语义下 `is_arr` 对标量返回 `true` 的怪癖）、`adjref`/`reset_zero` 拒绝前向节点、`copy_primal_` 剥离前向节点、反向节点上的 `adjref`/`shape`/`copy_primal_`。
- `algodiff/softplus_edge_test.mbt`（2 项）：`x < -20` 的 `exp(x)` 饱和分支、`x = 0` 的中间区间精度。
- `stats/quantile_edge_test.mbt`（2 项）：`p < 0` / `p > 1` 抛 `InvalidArgument`、空数组经 `quantile`/`percentile`/`median` 三条入口抛错。
- `stats/gamma_prng_edge_test.mbt`（3 项）：Marsaglia-Tsang 的 `shape < 1` 分支（200 次 `std_gamma_rvs(0.5)`，均值≈0.5）、`shape >= 1` 的 log 检验接受分支（400 次 `std_gamma_rvs(2.0)`，均值≈2.0）、`prng_self_init` 重置后取值落在 `[0,1)`。
- `ndarray/fft_guard_test.mbt`（4 项）：`ifft` 拒绝非 1-D、长度不匹配、非 2 的幂，以及 4 点 `fft`→`ifft` 往返。
- `misc/log_format_test.mbt`（3 项）：Debug/Warn/Fatal 各自的 ANSI 颜色码、`colorful = false` 的纯文本回退、级别阈值过滤。
- `misc/utils_edge_test.mbt`（1 项）：`approx_equal_rel` 的两个 `max(|a|,|b|)` 分支、大数吸收、真正不相等的用例。
- `scripts/mutation_test.mjs` 新增 M33（quantile 上界守卫）、M34（ifft 的 2 的幂守卫）、M35（softplus 负饱和），共 35 个变异点。

### Verified

- `moon test --target all`：734 测试 × 4 后端全绿（共 2936 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5432/5539 = 98.1%**（0.3.11 为 97.4%）；`algodiff/ops_piso_ext.mbt` 22/22、`algodiff/ops_siso_ext.mbt` 49/49、`algodiff/types.mbt` 80/80、`algodiff/creation.mbt` 21/21、`misc/log.mbt` 37/37、`misc/utils.mbt` 36/36、`stats/dist.mbt` 67/67、`stats/quantile.mbt` 21/21、`stats/prng.mbt` 26/26、`ndarray/fft.mbt` 37/37 全部达 100%。
- 变异 **35/35 KILLED**（M33–M35 首轮即被杀）。

## [0.3.11] - 2026-12-07

### Fixed

- **`ndarray.scani` / `ndarray.scan` 是空操作（真实缺陷）**：内层循环上界 `sz[ax] - stride` 恒为 0（`slice_size` 与 `calc_strides` 在轴上永远相等），循环体从未执行，累加扫描退化成数组拷贝——`scan(+ , [1,2,3,4])` 返回原数组。现按「每条沿轴 lane 独立扫描」重写：lane 起点按 `ax_len * stride` 块铺开，每步 `data[cur] = f(j, data[idx], data[cur])`，`j` 为 1 基轴坐标。
- **`ndarray.get` / `ndarray.set` 只校验扁平下标，不校验每一维（真实缺陷）**：`get(a, [0, 3, 0])` 在形状 `[2,3,4]` 上扁平化为 12，仍然 `< 24`，于是静默读到另一个元素（`set` 则写错位置）。现新增 `_check_index`，逐维校验 `0 <= index[i] < shape[i]`，越界抛 `InvalidArgument`。
- **`algodiff.concatenate` 对全标量输入静默返回第一个值**：`concatenate([F(1), F(2)])` 既不是拼接也不可能拼接，却返回 `1`；现在抛 `InvalidArgument("concatenate: expects array inputs")`。单元素列表仍原样返回。

### Changed

- 删除 `ndarray.creation` 的私有 `slice_size`（`scani` 重写后无调用者，且与 `calc_strides` 重复）与 `algodiff.concatenate` 里未被读取的 `all_primal` 变量。

### Added

- `ndarray/scan_edge_test.mbt`（6 项）：1-D / 矩阵 axis 0 / 矩阵末轴 / 3-D 中间轴 / 1 基坐标参数 / 长度 1 轴不扫描。
- `ndarray/access_edge_test.mbt`（5 项）：3-D `get`/`set` 的展开路径、秩不符、逐维越界（含新守卫的别名用例）、`matrix @ vector`、`dot` 不支持秩。
- `stats/order_edge_test.mbt`（5 项）：`kendall_tau` 的 discordant 计数与短输入守卫、`rank` 三种 ties 策略、`minmax_i` / `min` / `max` 空数组守卫。
- `misc/dataframe_edge_test.mbt`（7 项）：字符串首列、空列列表、三个原始列访问器、空列均值、`col_min` 的下降序列、含 int/string 列的 `dataframe_to_string`。
- `maths/number_theory_edge_test.mbt`（3 项）：`powmod` 定义域与 `m==1 && b==0`、`fermat_fact` 偶数输入与多步搜索、`is_prime` 的大数基组（`2^31-1` 与 `2147483645`）。
- `algodiff/scalar_fallback_test.mbt`（2 项）：`transpose` / `reshape` / `flatten` / `get_slice` 的标量直通，`concatenate` 拒绝标量。
- `scripts/mutation_test.mjs` 新增 M30（scan 跳过首步）、M31（逐维索引守卫禁用）、M32（concatenate 静默接受标量），共 32 个变异点。

### Verified

- `moon test --target all`：710 测试 × 4 后端全绿（共 2840 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5398/5541 = 97.4%**（0.3.10 为 96.6%）；`misc/dataframe.mbt` 74/74、`maths/number_theory.mbt` 50/50 达 100%，`stats/order.mbt` 93/95、`ndarray/creation.mbt` 68/71、`ndarray/matrix.mbt` 83/87。
- 变异 **32/32 KILLED**（M30–M32 首轮即被杀）。

## [0.3.10] - 2026-12-07

### Fixed

- **`neural.update_network` 不校验参数块数量**：`us` 短于拓扑长度时 `us[i]` 直接下标越界（native 即 panic），长于拓扑时多余块被静默丢弃。现在前置 `us.length() != nn.topo.val.length()` 校验并抛 `InvalidArgument`，签名相应改为 `raise`（此前只能靠 panic 失败）。
- **`Network.outputs` 从未赋值，`get_outputs` 恒返回空数组**：`outputs` 只在 `make_network` 里初始化为 `[]`，此后没有任何写入点，公开的 `get_outputs(nn)` 对任何构建好的网络都拿不到输出节点。现在 `run` 在算出 sink 后写入 `outputs = [sink]`，`forward` 与 `backward` 都经 `run`，训练/推理路径一致。

### Changed

- **删除 `run` 的不可达分支**：`topo` 非空时每个节点都会写 `output`，sink 的 `None` 分支永不成立；改为复用 `collect_output([sink])[0]`，保留「无输出即 `InvalidArgument`」契约的同时消掉死分支。

### Added

- `neural/graph_wbtest.mbt`（6 项，白盒）：`to_name` 覆盖全部 10 个 `Neuron` 变体（`Add` / `Concatenate` 无公开构造器，用包内结构体字面量构造）；`get_roots` / `get_outputs` 在 `run` 前后的状态；`collect_output` 对未运行节点报错、运行后取值；`add_node(act_typ=Some(...))` 追加激活节点（拓扑 +2、`size` +2、`prev` 指向被包裹节点）；重复 `add_node` 不重复加边；`update_network` 的过短/过长/正确三种长度。
- `scripts/mutation_test.mjs` 新增 M28（`update_network` 参数块守卫禁用）、M29（`run` 不记录输出节点），共 29 个变异点。

### Verified

- `moon test --target all`：684 测试 × 4 后端全绿（共 2736 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5347/5536 = 96.6%**（0.3.9 为 96.2%）；`neural/graph.mbt` 从 15 行缺口到 **129/129 = 100%**。
- 变异 **29/29 KILLED**（M28/M29 首轮即被杀）。

## [0.3.9] - 2026-12-07

### Fixed

- **`ndarray.copy_row_to` / `copy_col_to` 不校验目标索引**：两者只校验向量长度，随后用 `ind * cols + j` / `i * cols + ind` 直接写缓冲，`ind` 越界时写到矩阵之外（native 越界即 panic，语义上等同写坏缓冲）。现在按 `rows` / `cols` 校验 `0 <= ind < len`，越界抛 `InvalidArgument`。
- **`linalg.qr` 的 Householder 零向量分支不可达**：`norm == 0.0` 已提前 `continue`，且 `alpha = ±norm` 保证 `v` 非零，`v_norm_sqr == 0.0` 的 `continue` 是死代码；删除并把该不变量写成注释。

### Added

- `ndarray/extra_test.mbt`（5 项）：`copy_` / `copy_row_to` / `copy_col_to` 的长度与索引守卫（含越界与负索引）；`pad` 的四种 padding 写法（`[before, after]`、缺维、空对、单值对称）；`to_string` 的 0-D、3-D 平铺、1-D 与 2-D 截断，以及 `nan` / `±inf` / 整数值补点 / 科学计数法。
- `linalg/linalg_edge_test.mbt`（6 项）：`det` / `logdet` / `inv` / `linsolve_lu` 的非方阵与右端维度守卫；奇异矩阵（`det` 返 0、`logdet` / `linsolve_lu` 抛错）；`qr(thin=true)` 的 `NotImplemented`；`rank` 的显式 `tol`；`tridiag_solve` 的空系统、长度不符、首枢轴与消元枢轴为零；`is_symmetric` 的非方阵。
- `scripts/mutation_test.mjs` 新增 M25（`copy_` 尺寸守卫）、M26（`linsolve_lu` 右端行守卫）、M27（`copy_row_to` 索引守卫），共 27 个变异点。

### Verified

- `moon test --target all`：678 测试 × 4 后端全绿（共 2712 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5327/5535 = 96.2%**（0.3.8 为 95.6%）；`ndarray/extra.mbt` 125/142 → 144/144 = 100%，`linalg/linalg.mbt` → 172/175 = 98.3%。
- 变异 **27/27 KILLED**（M25–M27 首轮即被杀）。

## [0.3.8] - 2026-12-07

### Fixed

- **`stats.hist_sorted` / `stats.hist_weighted_sorted` 空数据先读 `x[0]`**。两者用首元素与 `bins[0]` 比较来决定初始箱位，`x` 为空时是一次未检查的数组下标，空样本（例如过滤后没有数据）拿不到任何可解释的结果。现在前置校验并抛 `InvalidArgument("hist_sorted: empty data")` / `InvalidArgument("hist_weighted_sorted: empty data")`，与其余直方图入口的错误契约一致。
- **`compute` 形状推断存在不可达分支**。`_infer_shape_broadcast_n` 用 `Option` 累加器加末尾 `match` 收尾，其中 `None` 分支永远不可达（循环内已提前返回），改为先取出首个形状再逐个广播，删除死分支。

### Added

- `compute/shape_guard_wbtest.mbt`（10 项）：把「畸形输入下推断必须答 `None`，而不是看起来合理但错的形状」写成契约。覆盖 concatenate（轴越界/空输入列表/秩不一致/非轴维不一致/已知+未知混合）、stack（轴越界与负轴归一化/空列表/秩或形状不一致）、tile / repeat / split（重复次数秩或负值、切分越界/空/求和不符）、draw / one_hot / row / rows（轴越界/零计数/秩不符/索引越界或负值）、conv1d / max_pool2d 窗口（步长或核秩不符、窗口大于输入）、transpose_conv1d（步长秩/非正步长/通道不符）、dot（1D/2D 四种组合 + transa/transb + 内维不符 + 秩 3 不支持）；另有图级用例确认「未知形状保持未知，`eval_graph` 抛 `InvalidArgument`」（含 concat 维不匹配、stack 形状不匹配两张坏图）。
- `stats/histogram_edge_wbtest.mbt`（7 项）：`bsearch` 的空边界/低于首边界/达到或超过末边界/内部定位；`setup_uniform_binning` 的 `n < 1` 与空数据、`setup_nonuniform_binning` 少于两个边界；`hist_sorted` 的空边界/单一边界/空数据/低于与超过量程、末边界归属；加权三入口的长度不匹配与空数据；`normalise` 与 `normalise_density` 的零总数（计数与加权两侧）以及归一化守恒（概率和为 1、密度积分为 1）。
- `scripts/mutation_test.mjs` 新增 M24（concat 非轴维守卫关闭），共 24 个变异点。

### Changed

- `stats/moon.pkg` 补 `import { "moonbitlang/core/test" } for "wbtest"`。此前只有 `for "test"`，白盒测试文件无法使用 `@test` 断言。

### Verified

- `moon test --target all`：667 测试 × 4 后端全绿（共 2668 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5291/5534 = 95.6%**（0.3.7 为 94.7%）；`compute/shape.mbt` 438/440 = 99.5%（剩余 2 行为 `match` 收尾），`stats/histogram.mbt` 149/166 → 166/166 = 100%。
- 变异 **24/24 KILLED**（M24 首轮即被 concat 守卫测试杀死）。

## [0.3.7] - 2026-12-07

### Fixed

- **`algodiff.relu` 在数组原值上梯度恒为 0**。反向闭包用 `is_positive(primal)` 判断激活，而该函数只处理 `F`：`Arr` 一律走 `_ => false`，于是 `relu([0.7, 1.1, ...])` 的梯度全 0（有限差分为 1），正向切向同样被清零。现在改为逐元素掩码 `relu_mask`（`1` 当原值 > 0，否则 `0`；0 处取次梯度 0），`df` 与 `dr` 都改为 `mul(切向, mask)`，标量与数组路径一致；训练里带 ReLU 的网络梯度不再静默消失。
- **`algodiff` 数组/混合模式缺少系统回归**。此前 `algodiff_test.mbt` 覆盖标量路径与少数数组算子，`Arr` 分支、tag 序、广播收缩基本无测试，包内 7 个文件覆盖率 63%–86%。

### Added

- `algodiff/ad_coverage_test.mbt`（14 项）：17 个一元算子的数组分支逐个对中心差分（`h=1e-6`，相对 1e-4）；7 个二元算子的 `Arr×Arr` 对两个操作数的梯度；四类混合 tag 序（`DF×DR`、`DR×DF` 两个方向）与同 tag 冲突抛错；`DR×DR` 同 tag 双梯度与 `mul(e, e)` 梯度累加；`sum(keep_dims)` 两种邻接；三输入 `concatenate` 反向切分；广播邻接（`[2,1]×[2,2]` 收缩到 `[2,1]`，标量广播回填）；`grad_prime` / `jacobianv_prime` / `jacobianTv_prime` / `jacobian`（宽输出走前向分支）/ `hessian_prime`（要求 2D 行向量）；`matmul` 的四种操作数组合与正反向；`softplus` 的 `|x|>20` 饱和分支。
- `scripts/mutation_test.mjs` 新增 M23（ReLU 数组掩码置零），共 23 个变异点。

### Changed

- `algodiff` 的 `is_positive` 私有辅助删除，由 `relu_mask` 取代（无公开 API 变更，`pkg.generated.mbti` 不变）。

### Verified

- `moon test --target all`：650 测试 × 4 后端全绿（共 2600 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5242/5535 = 94.7%**（0.3.6 为 91.4%）；`algodiff` 各文件：`ops_siso.mbt` 133/134 = 99.3%、`ops_piso.mbt` 172/175 = 98.3%、`builder.mbt` 116/121 = 95.9%、`api.mbt` 77/82 = 93.9%、`ops_arr.mbt` 56/60 = 93.3%、`types.mbt` 72/79 = 91.1%、`ops_arr2.mbt` 56/63 = 88.9%。
- 变异 **23/23 KILLED**（M23 首轮即被新差分测试杀死）。

## [0.3.6] - 2026-12-07

### Fixed

- **卷积、池化、上采样反向接口缺少参数校验**。`conv{2,3}d_backward_{input,kernel}`、`max/avg_pool{2,3}d_backward`、`upsampling2d_backward` 直接按 `shape[0..rank+1]` 取维度并按下标读 `output_grad`：传入秩不符、`stride` 长度或符号不对、通道数不匹配、`output_grad` 形状不符的张量时，会越界 panic（native）或静默算出错误梯度。现在统一由 `ndarray/nn_backward_check.mbt` 校验，畸形输入抛 `InvalidArgument` 并带定位信息。
- **池化反向不核对 `output_grad` 形状**。池化输出形状由 `padding / kernel / stride` 重算得出，之前不检验 `output_grad` 是否与之一致；现逐维比较，不一致即拒绝，避免用错位缓冲算出一个"看起来正常"的梯度。
- **`nn_backward_conv.mbt` 残留死代码**。`_apply_perm` 与 `_transpose_axis` 是旧转置卷积实现的辅助函数，0.3.5 重写后已无调用，却仍计入覆盖率分母（该文件因此恒为 79.5%）；删除后该文件 100% 覆盖。

### Added

- `ndarray/backward_check_wbtest.mbt`（3 项）：conv / pool / upsampling 反向的 13 条错误路径，外加正向对照确保校验不误伤合法调用。
- `conv_grad_wbtest.mbt` 新增 `dilated_conv3d` 在 `rate=[1,1,1]` 时与 `conv3d` 的正反向等价性（同时覆盖 `_downsample_kernel3d` 的直通分支）。
- `transpose_conv_wbtest.mbt` 新增卷积核秩与 `output_grad` 秩的错误路径。
- 新增错误消息断言助手：错误路径不再只断言"抛了 `InvalidArgument`"，而是断言消息命中具体守卫（否则一个越界读恰好抛错也能让测试变绿，M20 首次运行即因此存活）。

### Changed

- **破坏性**：`conv2d/conv3d_backward_{input,kernel}`、`max/avg_pool2d/3d_backward`、`upsampling2d_backward` 改为 `raise`。`conv1d`、`max/avg_pool1d` 与膨胀卷积反向本来就 `raise`，调用方无需改动。

### Verified

- `moon test --target all`：636 测试 × 4 后端全绿（共 2544 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 **5058/5532 = 91.4%**；`nn_backward_conv.mbt` 70/70、`nn_backward_check.mbt` 44/44、`nn_backward_dilated.mbt` 44/44、`nn_backward_transpose.mbt` 144/144 均为 100%，`nn_backward_pool.mbt` 101/103 = 98.1%。
- 变异 **22/22 KILLED**（新增 M20 conv 梯度秩校验、M21 池化输出形状校验、M22 池化空输出校验）。M20 与 M22 首轮 SURVIVED，改为断言错误消息 / 空梯度缓冲后才变 KILLED。

## [0.3.5] - 2026-12-07

### Fixed

- **转置卷积 1D/2D/3D 的正向与反向全部重写**。此前 1D/2D 通过"借道卷积反向"实现，1D 包装沿用了 2D 的维度约定并在末尾做元素数不匹配的 `reshape`；2D 的 `backward_input` 与 `backward_kernel` 返回值互换了形状；3D 正向直接套用 `conv3d` 的输出公式（`in/stride`），与 1D/2D 的 `in*stride` 不一致。现在三者共用同一套定义：`out[i*stride + d - pad] += input[i] * kernel[d]`，`Same` 输出 `in*stride`、`Valid` 输出 `(in-1)*stride + k`，padding 为 `max(0, k - stride)/2`（`Valid` 为 0）。
- **`transpose_conv{1,2,3}d_backward_{input,kernel}` 增加 `padding` 参数与秩/通道/步长/`output_grad` 形状校验**，畸形输入抛 `InvalidArgument`，不再越界 panic 或返回形状错误的结果。
- **膨胀卷积核梯度取错对象**。`dilated_conv{1,2,3}d_backward_kernel` 之前把原始卷积核传给 `conv*_backward_kernel`，得到的梯度形状小于下采样所需尺寸，`_downsample_kernel*` 随即越界 panic。现改为先 `_upsample_kernel*` 求梯度再下采样。
- **`ndarray.reshape` 不校验元素总数**。显式传入与元素数不符的 `new_shape` 时此前会保留原缓冲区，产出 `data.length != 元素数` 的不一致数组；现严格校验并拒绝负维，`-1` 推断路径保持不变。
- **compute：`TransposeConv3d` 形状推导错误地复用 `conv3d` 规则**。改为与 `ndarray` 一致的转置卷积公式，并补上卷积核输入通道与步长正数的校验。

### Added

- `ndarray/transpose_conv_wbtest.mbt`（9 项）：1D/2D 解析值、`Same` 居中语义、三种秩的输出形状规则、1D/2D/3D 反向的中心差分校验、`conv2d` 与 `transpose_conv2d` 的伴随恒等式、参数与 `reshape` 错误路径。
- `ndarray/conv_grad_wbtest.mbt`（7 项）：`conv1d/2d/3d` 与 `dilated_conv2d` 反向的有限差分校验，`avg_pool2d` 反向的有限差分校验，`max_pool2d` 反向的路由与质量守恒校验。
- `compute/audit_wbtest.mbt` 的环检测用例改为断言错误消息包含 `cycle`，避免"少输入"错误掩盖环检测失效（变异 M14 由此重新变为可杀死）。
- `scripts/mutation_test.mjs` 新增 4 个变异点（M16 转置卷积 `Same` padding、M17 `Valid` 输出长度、M18 膨胀卷积核梯度、M19 `reshape` 元素数校验），共 19 个。

### Changed

- `transpose_conv{1,2,3}d` 与对应反向函数统一为 `raise`；反向函数新增 `padding~` 可选参数（默认 `Same`）。调用方需按需传入实际 padding。
- 移除 `nn_conv.mbt` 中已无调用的 `_calc_transpose_conv2d_output_shape`，转置卷积全部实现集中在 `nn_backward_transpose.mbt`。

### Verified

- `moon test --target all`：632 测试 × 4 后端全绿（native / wasm / wasm-gc / js，共 2528 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 5000/5496 = 91.0%；`nn_backward_transpose.mbt` 142/144 = 98.6%，`nn_backward_dilated.mbt` 43/44 = 97.7%。
- 变异 19/19 KILLED；`check_docs` 6/6、`check_pages` 62 项全 PASS。

## [0.3.4] - 2026-12-07

### Fixed

- **compute：`Dot(transa, transb)` 的 payload 此前完全被忽略**。`eval_node` 先按标志转置操作数再调 `@ndarray.dot`；`_infer_shape_dot` 采用同一规则：1D×1D → `[1]`（与 `@ndarray.dot` 一致，此前误报 `[]`）、1D×2D → `[n]`、2D×1D → `[m]`、2D×2D → `[m, n]`，内维不匹配或秩 >2 返回 `None`。
- **compute：`SumReduce(axes)` 忽略轴列表**。求值改用 `@ndarray.sum_reduce(x, axis=axes)`（空轴=保秩全 1，非空轴=被归约轴置 1），形状推导按同一语义逐轴置 1；越界轴返回 `None`。
- **compute：广播形状不校验兼容性**。`_broadcast_shapes` 现在返回 `Option`，`[2,3] + [4,5]` 推为 `None` 而不是错误的 `[4,5]`；任一侧形状未知时也返回 `None`，不再拿另一侧冒充结果。
- **compute：`FMA(x,y,z)` 只按前两个输入推导形状**，且 `is_binary(FMA)` 误报为二元。现按三个输入共同广播，并从 `is_binary` 中移除。
- **compute：`Reshape` 无条件回填 `s`**。现在解析 `-1`（以元素数反推）、拒绝多个 `-1`/负维/元素数不匹配；`Reshape([-1])` 的推断形状为真实维度而非 `-1`。
- **compute：秩敏感算子直接下标 `shape[1]` 会 panic**。`RowNum`/`ColNum`/`Trace`/`Inv` 在形状推导中要求 2D（`Inv` 还要求方阵），`eval_node` 对 `Trace`/`Inv` 及全部 Conv/TransposeConv/MaxPool/AvgPool 增加秩校验，畸形输入抛 `InvalidArgument` 而非越界 panic。
- **compute：`ScalarPow` / `PowScalar` 操作数顺序颠倒**。按 Owl 语义统一为 `ScalarPow = s ** v`、`PowScalar = v ** s`（与 `ScalarSub`/`ScalarDiv`/`ScalarAtan2` 的“标量在前”约定一致）。
- **compute：依赖成环不会报错**。新增 `has_cycle(graph)`，`eval_graph` 检测到环时抛 `InvalidArgument`（README 此前声称会抛 `OwlError`，实际只在取不到父值时失败）。
- **compute：`eval_node` 输入不足时越界 panic**。新增算子最小输入数校验（`FMA`/`ClipByValue` 为 3，二元与标量二元为 2），少连一条边会得到明确错误。
- **ndarray：`dot` 的内维未校验**。1D×1D、1D×2D、2D×1D 三条分支补齐长度校验（2D×2D 原本已有），避免静默越界读；`reshape` 推断 `-1` 时校验整除。

### Added

- `compute/audit_wbtest.mbt`（18 项）：`-1` 重塑、`SumReduce` 轴语义、广播不兼容、`FMA` 三输入、秩校验、`Dot` 四种秩组合与 `transa`/`transb`、rank-0 转置、环检测、多输出、中间值覆盖、手动 `invalidate`、欠连线报错、17 个构造器全覆盖。
- `compute/value_oracle_wbtest.mbt`（5 项）：逐元素值 oracle——二元算术/比较/`Hypot`/`Atan2`、一元 12 个算子、标量算子操作数顺序、`ClipByValue`/`ClipByL2norm`、广播节点“推断形状 == 求值形状”。
- `scripts/mutation_test.mjs` 新增 5 个 compute 变异点（广播兼容、1D 点积形状、`sum_reduce` 轴、环检测、`PowScalar` 顺序），共 15 个。

### Verified

- 616 测试 × 4 后端全绿（native / wasm / wasm-gc / js，共 2464 次执行）；compute 包 91 项。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 4922/5397 = 91.2%（门槛 90%）；compute 1005/1043 = 96.4%，`constructors.mbt` 17/17。
- 变异 15/15 KILLED；docs 6/6；pages 自检通过。

## [0.3.3] - 2026-12-07

### Fixed

- **compute：转置形状推断错误（十一月黑客松验收驳回项 1）**。`infer_shape` 对 `Transpose` 走 `_infer_shape_01` 原样透传，任意 `[m, n]` 转置后仍报 `[m, n]`。现按 `Op::Transpose(axis)` 的排列重排维度（空排列=维度逆序），并校验长度/越界/重复；`eval_node` 同步把 payload 传给 `@ndarray.transpose(x, axis~)`，此前 payload 被忽略。新增 `op_transpose_axis(axis)` 构造入口。
- **compute：输入更新后返回旧结果（验收驳回项 2）**。`eval_graph` 仅判断 `is_assigned`，节点一旦算过就永远跳过；`set_node_value` 只改自身，不使下游失效。现引入失效传播：`set_node_value` 置自身 `Valid` 并沿 `next` 边迭代地把全部后代置 `Invalid`；`eval_graph` 只重算 `Invalid` 节点，`Valid` 节点复用缓存。新增公开 `invalidate(Node)` / `is_valid(Node)`；`get_node_value` 对「有值但已失效」的节点抛 `InvalidArgument`，杜绝静默读到陈旧值。`eval_graph` 对未赋值的 `Var/Noop/Const` 输入报出节点名。
- **compute：同批形状推断透传审计**。`Concatenate`（沿轴求和、其余维一致）、`Stack`（插入新轴）、`Tile`/`Repeat`（逐维乘）、`Split`（输出 0 取 `parts[0]`）、`Draw`（轴长=count）、`OneHot`（`[n]→[n,depth]`）、`Get`（`[1]`）、`Row`/`Rows`、`RowNum`/`ColNum`/`Trace`/`SumReduce`（`[1]`）、`Min/Max/Sum/LogSumExp`（按 `keep_dims`/`axis`）、`Conv1d/2d/3d`、`MaxPool/AvgPool 1d/2d/3d`、`UpSampling2d`、`TransposeConv1d/2d/3d` 全部由透传改为真实规则。`infer_shapes` 对源节点优先取自身值形状，不再把调用方 `set_node_shape` 的结果覆盖成 `None`。

### Added

- `compute/shape_oracle_wbtest.mbt`：形状 oracle 差分测试，逐项断言「推断形状 == 求值后实际形状」，覆盖约 60 组 op/形状（含卷积、池化、上采样、转置卷积、广播、归约、拼接/堆叠/切分、OneHot、Draw）。
- `compute/regression_wbtest.mbt`：验收缺陷回归——2D 转置、显式排列转置、单次/多次输入更新、菱形共享子图、1000 层链、50 次连续更新、陈旧值读取报错、缺输入报错。
- `docs/defects.md`：缺陷台账（现象/复现/根因/修复/回归/状态）。

### Verified

- 597 测试 × 4 后端全绿（native / wasm / wasm-gc / js，共 2388 次执行）。
- `moon check --deny-warn --target all` 零警告；`moon fmt --check` 通过。
- core 覆盖率 4742/5227 = 90.7%（门槛 90%）；变异 10/10 KILLED；docs 6/6；pages 自检通过。

## [0.3.2] - 2026-11-27

### Changed

- **许可证改为 LGPL-2.1-or-later**：本项目是 Owl（LGPL-2.1+）的 MoonBit 移植，由 OCaml 源码翻译而来，属改编/衍生作品。按 LGPL-2.1 对衍生作品的要求，整体沿用原项目许可证；此前 LICENSE 声明为 MIT 的表述不成立（GitHub 亦识别为 `NOASSERTION`）。`LICENSE` 替换为 LGPL-2.1 标准全文，新增 `NOTICE` 记录本项目与上游 Owl 的版权归属、移植声明与许可证选择；`moon.mod` 的 `license` 同步为 `LGPL-2.1-or-later`；README 许可证段、License badge 与项目信息表同步更新。

### Verified

- 582 测试 × 4 后端全绿；本次仅许可证与文档变更，无代码改动。

## [0.3.1] - 2026-11-20

### Added

- **测试 561 → 582**：KDE（Scott/Silverman 带宽、单样本/常量数据异常）、erf/erfc/erfcx、Bessel J0/J1（级数/渐近/奇偶/NaN）、特殊函数分支（signum/dawsn/xlogy/logit/expit/log1mexp/log1pexp）、CountMin（初始化/非法参数/计数）、矩阵视图（row/rows/diag 正负偏移/行列转换/dot/trace）
- `scripts/check_coverage.mjs`：覆盖率门槛（core ≥ 90%，排除 bench/examples）
- `scripts/mutation_test.mjs`：10 变异点（kde/erf/bessel/special/countmin/matrix），要求 100% KILLED
- `scripts/check_docs.mjs`：5 断言（版本/CHANGELOG、测试数、死链、覆盖率门槛+CI、assessment 口径）
- `AGENTS.md`：构建门禁、包结构、工程纪律、版本纪律
- **在线演示（GitHub Pages + WasmGC）**：`playground/` 导出层（`#export_name` + `pkgtype(kind: "foreign_library")`，8 个 f64 边界函数：dot4/det2/mean4/var4/gamma/j0/erf/kde_pdf）、`docs/` 静态页 + canvas 绘图、`.github/workflows/pages.yml` 自动构建 wasm 并部署、`scripts/check_pages.mjs` 自检（资源/导出/数值一致性）

### Changed

- CI 重构：quality（fmt / check / `.mbti` 严格 drift / docs）/ test × 4 后端 / coverage / bench smoke / 手动 mutation
- 覆盖率口径修正：README 旧称 97.7% → **实测 90.6%（4516/4982，排除 bench/examples/playground）**；门槛 90%
- 版本 0.3.1（0.3.0 为 mooncakes 已发布版本）

### Verified

- 582 测试 × 4 后端全绿；`moon check --deny-warn --target all` 零警告
- core 覆盖率 90.6%；变异 10/10 KILLED；docs 断言 5/5

## [0.3.0] - 2026-11-16

### Added

- **性能基准**：`bench/` 可执行包（`moon run bench --release`）+ `docs/benchmark.md`——13 组核心操作基准（ndarray 基础/FFT/SVD/LU/gamma/j0/AD/PRNG，wasm 与 native 双 release 口径，参数数组防常量折叠），与覆盖率数据共同构成质量量化证据
- **契约校验**：各包 `pkg.generated.mbti` 接口快照入库，CI 新增 `moon info` 契约校验步骤（mbti diff 未记录于 CHANGELOG 则阻断合并）
- **贡献指南**：`CONTRIBUTING.md`（环境搭建/开发流程/质量门禁/API 变更流程/测试要求）
- `bench.mbtx` standalone 基准脚本（0.3.0 发布后可 `moonx bench.mbtx` 直接运行）

### Changed

- CI 后端矩阵补 wasm-gc（native/wasm/wasm-gc/js 四后端，与 supported_targets 对齐）
- 迁移指南修正：`?→~` 仅是签名声明语法变化，调用点 `f(x=1)` 写法不变（实测验证）
- README 新增：适用与不适用场景、0.x 版本说明、FAQ 与踩坑指南、维护与反馈段（含响应时效 SLA）
- README 记录测试覆盖率 97.7%（moon coverage analyze 实测）

## [0.2.0] - 2026-11-16

### Breaking Changes

> 0.x 阶段按 SemVer 允许 API 变化；完整迁移方案见 [docs/migration-0.1.1-to-0.2.0.md](docs/migration-0.1.1-to-0.2.0.md)。

- **包布局**：源码从 `src/` 前缀迁移到模块根目录（扁平多根包布局），全部包引用路径变化；`@types` + `@const` 合并为 `@core`（25 个声明等价迁移，签名零变化）
- **Int → Int32**：约 150 处索引/形状/计数参数与返回值
- **可选参数声明语法**：签名声明 `x? : T = v` → `x~ : T = v`（约 30 个函数）；调用点 `f(x=1)` 写法不变，下游调用代码无需改动（实测验证）
- **raise 变化**：ndarray 11 个函数新增 raise（边界校验显式抛错）；`maths::dawsn`/`ndarray::dawsn` 移除 raise（已实现真实算法）
- **无 API 移除、无 API 改名**：0.1.1 的 665 个公开声明在 0.2.0 中全部可用（177 处签名变化均属上述 4 类）

### Added

- 特殊函数（`maths`）：`gamma`/`log_gamma`（Lanczos 近似 + reflection）、`beta`、`j0`/`j1`（幂级数 + Hankel 渐近）、`dawsn`（原项目 NOT_IMPLEMENTED 占位，本版完整实现）
- `ndarray.fft` / `ndarray.ifft`：一维 radix-2 Cooley-Tukey 快速傅里叶变换（2 的幂长度）
- `linalg.svd`：单边 Jacobi（Hestenes）thin SVD（原项目 NOT_IMPLEMENTED 占位，本版自行实现）
- `compute`：`eval_node` 全部可计算 op 实现，40+ passthrough 清零——形状类 Tile/Repeat/Concatenate/Stack/Split/UpSampling2d、标量算术与比较 18 个（标量取自 [1] 形状输入节点）、ClipByValue/ClipByL2norm、Get/Set/RowNum/ColNum/Row/Rows、Inv/Trace（经 linalg，无环依赖）、Conv1d/2d/3d 与 TransposeConv 全系列、全部 Max/AvgPool、OneHot、Draw、带轴 Min/Max/Sum/LogSumExp；语义不可无状态实现的 op（AD Prime 变体、FusedAdagrad、CopyRowTo/CopyColTo、ToRows/OfRows）由静默返回错误结果改为显式 raise `NotImplemented`
- `neural`：Dropout 层训练模式 inverted dropout 实现——bernoulli 掩码（keep 概率 `1-rate`）逐元素置零并按 `1/(1-rate)` 缩放，推理模式直通；`run_neuron` 新增可选 `train~` 参数，graph 层透传 `Node.train` 标志
- `optimise`：`run_clipping` 梯度裁剪实现——`L2norm` 在 primal 范数超过 `c` 时按 `c/norm` 重缩放（保留 AD 值图）；`Value` 经 `@ndarray.clip_by_value` 逐元素裁剪到 `[min,max]`（Owl 原版 `M.clamp` 语义，作用于梯度方向故裁剪 primal 值不破坏更新正确性）
- `optimise`：`run_stopping` Early 停止实现——`current_batch >= min_batches` 且当前批次损失相对 `patience` 批次前无下降（primal 值比较）时停止；签名从 `(Stopping, Double)` 改为 `(Stopping, State)`（包私有函数），调用点改为在停止判定前记录当前批次 loss
- `misc`：Logger 彩色输出实现——`format_msg` 按 `colorful` 开关对等级词做 ANSI 着色（Debug 青/Info 绿/Warn 黄/Error 红/Fatal 品红）

### Changed

- 重构为扁平多根包布局（源码从 `src/` 迁移到根级目录）
- 合并 `types` + `const` 为 `core` 零依赖包
- 所有包引用从 `@types.`/`@const.` 统一为 `@core.`
- 创建根包入口 `owl_mbt.mbt` + `moon.pkg`
- 移除 `moon.mod` 中的 `source = "src"` 配置
- 更新申报书为 `hackathon2026_owl_mbt_proposal.md`
- 迁移旧式 `derive(...)` 为 `#derive(...)` 新语法（core/types、stats 各类型）
- 删除 12 处未使用的包导入（根包、ndarray 的 double 改为测试专用导入、neural 的 math）
- `ndarray.reshape` 改用 `Iterator::count()` 替代弃用的 `length()`
- CI 门禁升级：`moon check --deny-warn` + native/wasm/js 三后端测试矩阵
- `linalg`：提取 `_lu_decompose` 核心供 `lu`/`det`/`logdet`/`linsolve_lu` 共用（行为逐一保持，含 tiny 替换与各自错误消息语义，净减约 170 行重复代码）

### Fixed

- 修复 `algodiff/moon.pkg` 的坏损配置（MoonLang 语法解析失败导致整个模块无法构建）
- 治理全部编译警告至零（2311 → 0，`moon check --deny-warn` 通过）：
  - 2274 处黑盒测试符号显式添加 `@pkg.` 前缀（根治 `test_unqualified_package`）
  - 15 处 `implicit_impl_as_method` 以包级 `warnings = "-79"` 抑制（derive 固有行为，项目内无点语法调用）
- ndarray 边界校验补齐：concatenate/stack 形状一致性、tile/repeat reps 长度、reduce axis 越界、transpose 轴排列、draw axis、split parts 总和
- `misc`：`col_min`/`col_max` 空列改 raise（原静默返回 0.0）；`slicing` step==0 改 raise（原 abort）

### Known Limitations

- `ndarray.draw` 在 `count > 1` 时索引展开实现有缺陷（输出形状随随机值漂移）；`compute.Draw` 已通过逐次抽取拼接绕过，ndarray 层待后续修复
- `compute` 的 `infer_shape` 与 `eval_node` 实现存在部分形状推断不一致（Split/带轴归约等），源码已注明

### Removed

- 删除过时的 `PROPOSAL.md`（已被新申报书替代）
- 删除过时的 `自查报告.md`（引用旧规则和旧架构）
- 删除 `instructions/` 目录（无用指令文件）
- 删除根级 `pkg.generated.mbti`（自动生成文件）

## [0.1.1] - 2026-08-14

### Added

- 发布至 mooncakes.io (`walkzzz/owl_mbt`)

### Fixed

- 修复所有 P0/P1 自查问题
- 消除全部编译警告（137 → 0）

## [0.1.0] - 2026-08-13

### Added

- 完整移植 Owl 科学计算库的 `owl-base` 包从 OCaml 到 MoonBit
- 10 个模块：core(types+const), maths, stats, ndarray, linalg, algodiff, optimise, neural, compute, misc
- 14,801 行 MoonBit 代码，79 个源文件
- 497 个测试，全部通过
- 3 个可运行示例：ndarray_demo, neural_demo, stats_demo
- GitHub Actions CI 配置
- MIT 许可证

### 移植内容

- **core**：类型定义、OwlError suberror、17 个数学常量
- **maths**：基础数学函数、erf/erfc（Abramowitz-Stegun 近似）、特殊函数、数论函数
- **stats**：PRNG、概率分布采样（高斯/指数/柯西/伽马/Gumbel）、描述性统计、直方图、KDE
- **ndarray**：自实现 strided N 维数组，替代 OCaml Bigarray
- **linalg**：LU 分解、行列式、逆矩阵、Cholesky 分解、QR 分解（Householder）、秩、三对角求解
- **algodiff**：自动微分前向+反向模式，支持标量/数组操作，广播机制
- **optimise**：梯度下降、动量法、正则化、学习率调度
- **neural**：10 种网络层（Input/Linear/LinearNoBias/Activation/Flatten/Reshape/Dropout/Add/Concatenate/Lambda）
- **compute**：计算图 DAG，120+ 操作类型，拓扑排序，形状推断
- **misc**：Logger、泛型 Stack/Heap、CountMinSketch、DataFrame

### 修复

- 修复原项目 sigmoid 实现 bug（`log` → `exp`）
- 自行实现 Cholesky 分解、QR 分解、logdet、rank（原项目为占位符）

### 代码审查

- 6 轮代码审查，141 个问题（P0-P4）全部修复
- Warning 治理：236 → 0
- 覆盖率提升：44.8% → 81.1%+
