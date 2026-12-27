# AGENTS.md — walkzzz/owl_mbt

MoonBit 科学计算库（Owl/OCaml 的纯 MoonBit 移植，无 C FFI）。主模块 `moon.mod` v0.5.33（0.3.0–0.3.3 为 mooncakes 已发布版本；0.3.3 修复转置形状与缓存失效，0.3.4 为 compute 语义/形状审计与测试缺口补齐，0.3.5 重写转置卷积正反向并修复膨胀卷积核梯度与 reshape 严格校验，0.3.6 统一 NN 反向接口（卷积/池化/上采样）参数校验并清除死代码，0.3.7 修复 ReLU 数组梯度并补 algodiff 差分测试，0.3.8 补 compute 形状推断守卫与直方图错误契约，0.3.9 补 ndarray 复制/打印边界与 linalg 错误契约，0.3.10 补 neural 网络图 API 的参数守卫与输出节点，0.3.11 修复 scani 空操作与逐维索引校验，0.3.12 清除不可达分支并补齐边角分支覆盖，0.3.13 修复广播反向前导维崩溃并递归剥离 relu 掩码，0.3.14 修正非方阵 jacobian 的方向并清除 count-min 死分支，0.3.15 修复 linsolve_lu 一维右端与 Row 空输入崩溃、给 row/rows 加索引守卫，0.3.16 收口谓词/trace/diag 的秩 panic 并正确补齐 svd 零奇异值列，0.3.17 修掉 of_rows/of_cols 用行数当行长并锁定 0×0 契约，0.3.18 重写 draw 的块 gather 并让 one_hot 对越界索引抛错，0.3.19 给切片 spec 补边界校验并修掉零长维度的空缓冲区 panic，0.3.20 给 linalg 八个矩阵入口补秩守卫，0.3.21 给 copy_row_to/copy_col_to 补矩阵与向量秩守卫，0.3.22 给 to_rows/to_cols 补秩守卫并锁定零长形状，0.3.23 给 of_array/of_arrays 补源长度守卫，0.3.24 收口 scani/scan 的轴范围与负数轴语义，0.3.25 给 kendall_tau 补样本等长校验，0.3.26 引入控制卡与缺口台账，0.3.27 把台账里 6 个 undiagnosed 缺口全部下钻到行并补用例，0.3.28 统一 sum_slices/log_sum_exp/softmax 的轴契约并修掉轴越界 panic，0.3.29 把 sum/min/max 与 algodiff.sum 的归约轴收敛到同一套 Int32? 契约并让 compute 求值与形状推断同源，0.3.30 收口 squeeze/expand/concatenate/stack 的形状轴契约并修掉零长输入 panic，0.3.31 对齐 softmax 标量签名并让 transpose/concatenate 的轴与逆置换贯通反向，0.3.32 修掉 tile/repeat 的零负 reps 与 transpose/pad/广播在零长维度上的拷贝越界，0.3.33 修掉零长归约轴的切片数除零并让 min/max 在空轴上拒绝而非返回哨兵，0.3.34 收口隐藏的 13 个覆盖单元：jacobian_prime 的 1-D 承诺、三处不可达 adjoint 通配臂、linalg 四种朝向分支，缺口降到 2 文件 / 4 单元，0.3.35 把 hessian 从"反向套反向"换成解析梯度中心差分并支持 1-D 点，修掉 concat/轴归约体上的静默二阶错误；0.3.36 已发布，PUB1–PUB6 全绿；0.3.37 把《测试系统理论》裁成治理件——状态向量 C1–C7 合取判定 + 成熟度按文件事实自判（L4），拒绝 SLO/DORA/加权健康度；0.3.38 补 Y0/Y1（诺伊曼级数 + 渐近，x>0），并把 J0/J1 的一阶渐近换成与 Y 共用的 P/Q 级数，x=25 处误差 9.7e-8 → 8e-15）；0.3.39 引入 `sparse/`（CSR：三元组/稠密构造、matvec、转置、缩放、回写稠密），测试 903 × 4、变异 141/141）；0.3.40 给 sparse 补稀疏×稀疏 `matmul` 与稀疏×稠密 `matmul_dense`（测试 907 × 4、变异 147/147）；0.3.41 补稀疏三角求解与共轭梯度 `cg`（测试 911 × 4、变异 153/153）；0.3.42 按不可达证明删除池化空窗口的 4 个防御分支，core 覆盖率达到 5902/5902 = 100%，台账 gaps 归零；0.3.43 补稠密 BLAS 子集 `axpy` / `gemv` / `gemm`（测试 917 × 4、变异 158/158、覆盖率 5936/5936）；0.5.0 重写 `maths.erf` / `maths.erfc` 到 1 ulp，并新增正态分布 `gaussian_pdf/cdf/ppf` 等 8 个入口（测试 924 × 4、变异 166/166、覆盖率 6007/6007）；0.5.1 补均匀分布与指数分布的 pdf/cdf/ppf 各 8 个入口（测试 932 × 4、变异 175/175、覆盖率 6062/6062）；0.5.2 补正则化不完全 Gamma `gamma_p`/`gamma_q`，并在其上实现 Gamma 与卡方分布各 8 个入口（测试 945 × 4、变异 184/184、覆盖率 6164/6164）；0.5.3 补正则化不完全 Beta `beta_inc` / `beta_inc_inv`，并在其上实现 Beta 与 Student-t 分布各 8 个入口（测试 957 × 4、变异 198/198、覆盖率 6297/6297）；0.5.4 补 F 分布与对数正态分布各 8 个入口（测试 965 × 4、变异 209/209、覆盖率 6375/6375）；0.5.5 补泊松与二项分布各 8 个离散入口（测试 973 × 4、变异 221/221、覆盖率 6475/6475）；0.5.6 补几何与负二项分布各 8 个离散入口，负二项的上尾落在不完全 Beta 上、几何用 expm1/log1p 保精度（测试 981 × 4、变异 237/237、覆盖率 6576/6576）；0.5.7 补离散均匀与超几何分布各 8 个入口（测试 989 × 4、变异 255/255、覆盖率 6691/6691）；0.5.8 补离散幂律与 Beta-二项各 8 个入口，Beta-二项的支撑上界守卫由变异存活反证后补用例（测试 997 × 4、变异 273/273、覆盖率 6804/6804）；0.5.9 补 Zipf–Mandelbrot 与负超几何各 8 个入口，负超几何的支撑上界守卫同样由变异存活反证后补用例（测试 1005 × 4、变异 291/291、覆盖率 6919/6919）；0.5.10 补拉普拉斯与三角分布各 8 个入口，三角分布的左右退化众数（c=a、c=b）各走一条除法、不写宽度为零的兜底分支（测试 1014 × 4、变异 309/309、覆盖率 7006/7006）；0.5.11 补逆高斯（Wald）与逻辑分布各 8 个入口，逆高斯的 cdf 第二项不能省、logcdf 用 logaddexp 且 max 走 Double::max 不留分支（测试 1022 × 4、变异 329/329、覆盖率 7110/7110）；0.5.12 补 Pareto（I 型）与 Rayleigh 各 8 个入口，尾部量统一走 log 域的单次 exp、cdf 用 expm1 保左端精度（测试 1032 × 4、变异 350/350、覆盖率 7178/7178）；0.5.13 补 Weibull 与 Gumbel 各 8 个入口，Gumbel 的 logsf 收成单条 `ln(-expm1(-u))`、不写按 u 大小分两支的防御分支（测试 1042 × 4、变异 370/370、覆盖率 7244/7244）；0.5.14 补 Kumaraswamy 与 Fréchet 各 8 个入口，Kumaraswamy 的支撑外由钳位取端点极限、Fréchet 与 Weibull 倒置故复用同一条 expm1 通路（测试 1052 × 4、变异 391/391、覆盖率 7330/7330）；0.5.15 补 Lomax 与对数逻辑各 8 个入口，对数逻辑的 logcdf 收成 `-log1p(1/z)`、两端都不做近 1 的对数（测试 1062 × 4、变异 412/412、覆盖率 7409/7409）；0.5.16 补 Beta prime 与 Gompertz 各 8 个入口，Beta prime 的 cdf/sf 各走一侧不完全 Beta 而不写 1−cdf、Gompertz 的累积风险 `k = b/eta·expm1(eta x)` 算一次供四个入口同源（测试 1072 × 4、变异 436/436、覆盖率 7485/7485）；0.5.17 补半逻辑与对数均匀各 8 个入口，半逻辑的 `cdf` 由 `logsf` 走一次 `expm1`、对数均匀在闭支撑上按端点取值且两侧都用 `log1p` 保精度（测试 1082 × 4、变异 461/461、覆盖率 7571/7571）；0.5.18 补半正态与广义 Pareto 各 8 个入口，半正态的 ppf/isf 走「-sigma Phi^-1 上尾」形式保住 p→1 的精度、广义 Pareto 把四个尾量收在同一个 `H = -log1p(t)/xi` 上并支持 ξ>0 / ξ=0 / ξ<0 三支（测试 1093 × 4、变异 490/490、覆盖率 7668/7668）；0.5.19 补 Maxwell 与对数 Cauchy 各 8 个入口，Maxwell 的四个尾量直接委托 `Gamma(3/2, 2)`（与 `chi2(3)` 逐位同源）、对数 Cauchy 的 cdf/sf 都用 `atan` 的倒数形式避开 `0.5 ± atan(z)/pi` 的相消（测试 1103 × 4、变异 519/519、覆盖率 7745/7745）；0.5.20 补 Nakagami-m 与 Burr XII 各 8 个入口，Nakagami 把 `t = m x^2 / omega` 交给 `Gamma(m, 1)`（Maxwell 即 `Nakagami(3/2, 3 sigma^2)`，两条路径逐位同源），Burr 的 logsf 收在 `-k log1p(x^c)`、cdf 走 `-expm1`、logcdf 走 `log1mexp`，ppf/isf 两侧都用 `expm1` 保尾端精度（测试 1114 × 4、变异 551/551、覆盖率 7833/7833）；0.5.21 补广义极值 GEV 与 Logit-normal 各 8 个入口，GEV 的四个尾量共用 `-t^(-1/xi)` 一个核、`xi = 0` 单独成支并有用例逐点比对 `gumbel_*`，Logit-normal 把四个尾量整体交给 `gaussian_*` （`log(1-x)` 一律走 `log1p(-x)`，ppf/isf 用 `1/(1+exp(-·))`）（测试 1125 × 4、变异 581/581、覆盖率 7939/7939）；0.5.22 补标准 Cauchy 与幂分布各 8 个入口，Cauchy 的 cdf/sf 都用 `atan(1/z)` 倒数形式（与 log-Cauchy 同法）并有用例逐点比对 `student_*(., 1)`，幂分布把上尾收在 `-expm1(alpha ln x)` / `log1mexp(alpha ln x)` 上（测试 1136 × 4、变异 613/613、覆盖率 8026/8026）；0.5.23 补半柯西与 Lévy 各 8 个入口，半柯西的 cdf/sf 互为 atan 倒数（尾部不相减）、两端 `tan` 极点显式给 0 与 +inf，Lévy 的 cdf/sf 直接用 erfc/erf 成对、分位用 `Phi^-1(p/2)` 与 `Phi^-1((1+p)/2)` 两条无相消路径（测试 1147 × 4、变异 645/645、覆盖率 8113/8113）；0.5.24 补逆 Gamma 与逆卡方各 8 个入口，逆 Gamma 的 cdf/sf 各走一侧不完全 Gamma（`gamma_sf` / `gamma_cdf` 于 `beta/x`）、logpdf 先在对数域成型再取一次 exp、分位用 `beta / gamma_isf` 与 `beta / gamma_ppf` 两条同源路径，逆卡方整体委托`InvGamma(k/2, 1/2)`（测试 1159 × 4、变异 677/677、覆盖率 8165/8165）；0.5.25 补反正弦与 Topp–Leone 各 8 个入口，反正弦的 cdf/sf 各换一端取 `2 asin/pi`（尾部不相减）、分位用 `1 ∓ cos(pi p)` 而非 `sin²`（端点自然落到 a / b），Topp–Leone 的四个尾量共用 `t = (1-x)²` 一条 `log1p` 通路、logpdf 的 `x = 0` 按 `a⪋1` 单独成支（测试 1170 × 4、变异 709/709、覆盖率 8252/8252）；0.5.26 补卡方与折合正态各 8 个入口，卡方的 logpdf 直接在对数域成型（`(1 - k/2) ln 2 + (k - 1) ln x - x^2/2 - ln Gamma(k/2)`）、四个尾量整体委托 `chi2_*` 于 `x^2`、分位取非负根（k = 1/2/3 分别逐点比对半正态 / Rayleigh / Maxwell），折合正态的 cdf 取 `Phi((x-mu)/s) - Phi((-x-mu)/s)`、sf 两尾相加不相减、分位在 cdf / sf 上倍增 + 二分（测试 1185 × 4、变异 741/741、覆盖率 8343/8343）；0.5.27 补 Wigner 半圆与 Benford 各 8 个入口，半圆的 cdf 走`1/2 + (x√(R²−x²) + R² asin(x/R)) / (πR²)`、sf 换 `acos` 的倒数形式不相减、分位在 `[-R, R]` 上定长二分，Benford 的六条质量/尾函数去掉 `raise`（无可抛错），`logpmf = ln(ln(1 + 1/k)) − ln(ln 10)`、`ppf = ceil(10^p − 1)`、`isf = ceil(10/10^p − 1)` 闭式取整并钳到 [1, 9]（测试 1199 × 4、变异 773/773、覆盖率 8431/8431）；0.5.28 补 Erlang 与对数级数各 8 个入口，Erlang 的八个入口全部委托 `gamma_*`、只承担「形状是 ≥ 1 的整数」的契约（`k = 1` 与指数分布互校），对数级数的 `pmf = -p^k/(k ln(1-p))`、部分和按 `p^j/j` 的递推比累加并提前收束、`sf` 从上尾直接累加不相减、`ppf` 单次前向扫描、`isf` 倍增上界后整数二分（测试 1211 × 4、变异 808/808、覆盖率 8511/8511）；0.5.29 补 Yule–Simon 与 Tukey lambda 各 8 个入口，Yule–Simon 借望远镜恒等式 `αB(j,α+1) = B(j,α) - B(j+1,α)` 让上尾闭式落在 `αB(k+1,α)`、cdf 走 `-expm1(log sf)`、logcdf 走 `log1mexp`、分位在 sf 的对数域判据上倍增+二分，Tukey lambda 的 `Q(q) = (q^λ-(1-q)^λ)/λ` 闭式给出分位、cdf 在 `q∈[0,1]` 上定长二分、`sf(x) = cdf(-x)` 与 `isf(q) = -ppf(q)` 两条镜像不相减（测试 1227 × 4、变异 846/846、覆盖率 8611/8611）；0.5.30 补 Irwin–Hall 与离散 Weibull 各 8 个入口，Irwin–Hall 的 cdf/pdf 走同一条 `1/n! Σ(-1)^k C(n,k)(x-k)^n` 核（系数与幂全在对数域算），`F` 关于 `n/2` 对称故 `sf(x) = cdf(n-x)`、`isf(q) = n - ppf(q)`、cdf 反解在 `[0,n]` 上定长二分，离散 Weibull 的 `sf(k) = q^((k+1)^β)` 是闭式、cdf 走 `-expm1(logsf)`、logcdf 走 `log1mexp`、ppf/isf 闭式取 `⌈(t)^{1/β}⌉ - 1` 并钳到 0（支撑取 `{0,1,2,...}`）（测试 1243 × 4、变异 885/885、覆盖率 8716/8716）；0.5.31 补 Bates 与非中心卡方各 8 个入口，Bates 全部经 `Y = a + (b−a)Z/n` 委托 Irwin–Hall（八入口只做参数校验与线性缩放，`sf/isf` 走 Irwin–Hall 的镜像、互不相减），非中心卡方是中心卡方的 Poisson(λ/2) 混合：`cdf/sf/pdf` 共用同一族对数域递推权重 `w_j = exp(−λ/2)(λ/2)^j/j!`、截断 `⌈λ/2 + 10√(λ/2+1) + 40⌉`，`λ = 0` 单支退化为 `χ²(k)`、`ppf/isf` 倍增找上界后定长二分 80 次（测试 1258 × 4、变异 925/925、覆盖率 8826/8826）；0.5.32 补 Dagum 与非中心 F 各 8 个入口，Dagum 的四个尾量共用一个 `−p log1p(x^{−a})` 核、logpdf 在对数域成型（`x = 0` 为 −inf）、ppf/isf 闭式 `(expm1(−ln q / p))^{−1/a}`（isf 用 `−log1p(−q)`）且两端不做相减，非中心 F 是中心 F 的 Poisson(λ/2) 混合：`y = d1x/(d1x+d2)` 走 `beta_inc((d1+2j)/2, d2/2, y)` 给 cdf、`z = d2/(d1x+d2)` 走 `beta_inc(d2/2, (d1+2j)/2, z)` 给 sf（上尾直加不相减）、pdf 走 `f_pdf(x/c, d1+2j, d2)/c`，截断 `⌈λ/2 + 10√(λ/2+1) + 40⌉`、`λ = 0` 单支退化为 `F(d1, d2)`、`ppf/isf` 倍增找上界后定长二分 80 次（测试 1273 × 4、变异 964/964、覆盖率 8952/8952）；0.5.33 补截断正态与广义正态各 8 个入口，截断正态的归一化常数走 `erfc` 相减的 `_tn_interval`（同处一侧尾部用 `erfc(A/√2)−erfc(B/√2)`、跨零点用负半轴形式），cdf 与 sf 各自算段内概率差、上尾不相减，ppf/isf 在 `a > mu` 时改走 `gaussian_isf` 的上尾形式、其余走 `gaussian_ppf`，两端落到 a/b；广义正态的四个尾量共用 `Q(1/β, (|x−μ|/α)^β)` 一支（`cdf = 1 − Q/2`、`sf = Q/2`，另一侧互换），logcdf/logsf 用 `log1p(−Q/2)` 与 `ln Q − ln 2` 两支，ppf/isf 解 `gamma_ppf(·, 1/β, 1)` 后 `μ ± α t^{1/β}` 镜像（测试 1289 × 4、变异 1006/1006、覆盖率 9067/9067）；0.4.0 是 0.3.41–0.3.43 的收口版本：稀疏三角求解与 CG、池化死分支清零到 100%、稠密 BLAS 子集、Plotting 明确不移植（决策记录在 `governances/20261213_0.4.0_project/`）。

## 构建与验证（完成标准）

- `moon check --deny-warn --target all` — 四后端零警告
- `moon test --target all` — 1289 测试 × 4 后端全绿（native / wasm / wasm-gc / js）
- `moon fmt --check` — 格式门禁
- `node scripts/check_coverage.mjs` — 覆盖率门槛（core ≥ 99.9%，取自 ledger，排除 bench/examples）
- `node scripts/mutation_test.mjs` — 1006 变异点全 KILLED
- `node scripts/check_docs.mjs` — 文档数字断言
- `node scripts/check_pages.mjs` — 展示页自检（资源 / wasm 导出 / 数值一致性）
- `node scripts/control_card.mjs --coverage cov.full.txt --tests 1289 --mutation 1006/1006 --docs-failed 0 --pages-checks 63` — 控制卡（阈值 / 传感 / 证据链 / 缺口到期四项对账，见 `docs/control-loop.md`）
- `node scripts/state_vector.mjs` — 状态向量（硬约束 C1–C7 + 成熟度自判，写 `docs/state-vector.json`，见 `docs/quality-state.md`）
- `moon run bench --release --target native` — 性能基准 smoke

## 包结构

```
owl_mbt.mbt     # 门面（re-export）
core/           # 基础类型（Ndarray/OwlError/常量）
ndarray/        # N 维数组、切片、FFT、矩阵视图、CNN 算子
linalg/         # LU/Cholesky/SVD/求解器 + BLAS 子集（axpy/gemv/gemm）
maths/          # 基本数学、erf/bessel/gamma、特殊函数、数论
stats/          # 描述统计、分布、PRNG、顺序统计、直方图、KDE
algodiff/       # 自动微分（正向/反向、操作符、构建器）
neural/         # 神经网络层/图/神经元
optimise/       # 优化器
compute/        # 计算图（shape/eval/构造）
misc/           # 数据结构（堆/栈/DataFrame/CountMin/日志）
sparse/         # 稀疏矩阵（CSR：构造、matmul、三角求解、共轭梯度）
bench/          # 基准可执行包
examples/       # 可运行示例（ndarray/neural/stats）
playground/     # 浏览器 WasmGC 导出层（#export_name + pkgtype foreign_library）
governances/    # 治理记录
reviews/        # 代码审查记录
docs/           # 基准/迁移/评估文档 + GitHub Pages 展示页（index.html/app.js/style.css/playground.wasm）
```

## 工程纪律

- **零 C FFI**：全部纯 MoonBit；新增数值算法必须有测试与容差说明。
- **契约优先**：`pkg.generated.mbti` 入库；公开 API 变化必须更新 CHANGELOG 并（破坏性时）更新迁移指南；CI 严格阻断 drift。
- **口径可复算**：README/AGENTS/assessment 中的测试数、覆盖率、基准数字必须能被 `scripts/*.mjs` 与 `moon` 命令复算；不确定时以实测为准。
- **覆盖率门槛**：core ≥ 99.9%（当前实测 9067/9067 = 100%，排除 bench/examples/playground）；不得为过门槛而排除被测代码；无可达用例的防御分支要么删成无分支表达，要么进台账并给 `review_by`。
- **浏览器导出边界**：`playground/` 只导出 f64 → f64 纯函数（`#export_name` 仅可用于 `pkgtype(kind: "foreign_library")`）；跨语言字符串/数组 ABI 不承诺；页面与 wasm 必须通过 `scripts/check_pages.mjs`。
- **变异红线**：`scripts/mutation_test.mjs` 必须 1006/1006 KILLED；新增核心算法应同步增加变异点。
- **缺口红线**：覆盖率缺口只能进 `docs/quality-ledger.json`，且必须带 `owner` 与 `review_by`；台账过期即判失败，不允许把「已知限制」当永久豁免。
- **已知限制**：README「尚未移植的功能」与 `reviews/` 记录的 P2-P4 项是事实源；不得在文档中宣称已实现而未实现的能力。
- **发布**：`moon publish` 由维护者执行；发版前必须四目标测试 + 覆盖率 + 变异 + docs 断言全绿，并回写 `moon.mod`/README/CHANGELOG/AGENTS。

## 版本纪律

- `moon.mod` 版本 = CHANGELOG 最新条目 = README 发布说明。
- 0.x 阶段允许破坏性变更，但必须写迁移指南（`docs/migration-*.md`）。
- 发布后打 `vX.Y.Z` tag，并在 README 更新 mooncakes 徽章/版本段。