<div align="center">

# owl-mbt

**Owl 科学计算库的纯 MoonBit 移植**

无 C FFI · 多后端兼容 (Native/Wasm/JS) · 1388 测试全通过

[![MoonBit](https://img.shields.io/badge/MoonBit-pure%20implementation-blue)](https://www.moonbitlang.com/)
[![License: LGPL-2.1+](https://img.shields.io/badge/License-LGPL--2.1%2B-blue)](LICENSE)
[![Tests](https://img.shields.io/badge/Tests-1388%20passed-brightgreen)]()
[![Coverage](https://img.shields.io/badge/coverage-100%25%20(core)-brightgreen)](docs/assessment.md)
[![Mutation](https://img.shields.io/badge/mutation-1316%2F1316%20KILLED-brightgreen)](scripts/mutation_test.mjs)
[![No C FFI](https://img.shields.io/badge/No%20C%20FFI-pure%20MoonBit-orange)]()
[![mooncakes](https://img.shields.io/badge/mooncakes-walkzzz%2Fowl__mbt-purple)](https://mooncakes.io/docs/walkzzz/owl_mbt)
[![WebAssembly](https://img.shields.io/badge/WebAssembly-WasmGC%20live%20demo-3b82f6)](https://toadium.github.io/owl-mbt/)

</div>

---

## 概述

owl-mbt 是 OCaml 生态最重要的科学计算库 [Owl](https://github.com/owlbarn/owl) 的纯 MoonBit 移植。覆盖 N 维数组、线性代数、自动微分、神经网络、优化算法、统计分布、计算图等核心功能。**332 个 MoonBit 源文件、69,829 行（含测试与基准；库代码 155 个文件 / 28,024 行），无 C FFI 依赖，支持 Native/Wasm/WasmGC/JS 四后端。**

> **生态定位**：MoonBit 生态中唯一的科学计算库，与 moonbitstack/moondate（日期时间）、connect0459/almanac（日期时间）属完全不同领域，无功能重叠。

### 在线演示（WebAssembly GC）

**<https://toadium.github.io/owl-mbt/>** — 矩阵点积 / 2×2 行列式、描述统计 + 高斯 KDE、Γ / erf / J₀ 曲线；所有计算都在浏览器内的 **WasmGC 模块** 中实时完成（无服务器、无 CDN）。演示导出层见 `playground/`（`#export_name` + `pkgtype(kind: "foreign_library")`），页面源码见 `docs/`，CI 通过 `pages.yml` 重新构建 wasm 并部署到 GitHub Pages。

**本地预览**（无需部署）：

```sh
node scripts/serve_pages.mjs          # http://127.0.0.1:8080/
```

**部署方式**（已上线：Actions run 44709289486）：

- 当前模式：GitHub Actions（`pages.yml`）——`docs/**` 或 `playground/**` 变更时自动构建 wasm 并部署；也可手动运行 `gh workflow run pages.yml -R toadium/owl-mbt`。
- 备选：Settings → Pages → Source = *Deploy from a branch* → `main` / `/docs`（`docs/playground.wasm` 已入库，零构建）。

### 适用与不适用场景

**适用**：

- MoonBit 项目中的科学计算与数值算法实现（矩阵运算、线性代数、统计分布、特殊函数）
- 机器学习教学与算法实验（自动微分、神经网络前向/反向传播、优化器）
- 需要 wasm/js/native 跨端发布的纯 MoonBit 依赖链（零 C FFI，浏览器与 Node 可直接使用）

**不适用**：

- 高性能生产级数值计算（纯 MoonBit 实现，性能低于原生 BLAS/LAPACK 后端）
- GPU 加速场景（无设备计算后端）；稀疏矩阵只覆盖 CSR 的构造、`matvec`、转置、缩放与
  `matmul` / `matmul_dense`，不含稀疏直接分解
- 需要长期 API 冻结承诺的下游（0.x 开发阶段，见下方版本说明）

### 版本说明（0.x 阶段）

本项目处于 0.x 开发阶段，按 [SemVer](https://semver.org/) 0.x 规则 API 尚未冻结。**0.2.0 是一次性的布局与类型规整版本**（包路径迁移、`Int → Int32`、可选参数 `?→~` 语法），此后次版本升级不再引入同类破坏性变更。从 0.1.1 升级请先阅读 [迁移指南](docs/migration-0.1.1-to-0.2.0.md)。

## 项目信息

| 项目 | 说明 |
|------|------|
| 原项目 | [Owl](https://github.com/owlbarn/owl)（OCaml 科学计算库） |
| 原项目许可证 | LGPL-2.1+ |
| 移植范围 | `owl-base` 包（纯 OCaml，34,326 行），不含 C 绑定层 |
| 本项目许可证 | LGPL-2.1+（与上游一致，详见 [LICENSE](LICENSE) 与 [NOTICE](NOTICE)） |
| 代码规模 | 69,829 行 MoonBit（332 个文件；库代码 28,024 行 / 155 个文件，排除 `*_test.mbt`、`*_wbtest.mbt`、bench/examples/playground；口径为 UTF-8 解码后逐文件 `splitlines()` 计数求和，不含 `.git` 与 `_build`） |
| 测试 | 1388 个，全部通过（四后端各 1388，合计 5,552） |
| mooncakes | `walkzzz/owl_mbt` |

## 包结构

扁平多根包布局，源码直接放在根级目录下：

```
owl-mbt/
├── core/          # 零依赖核心（types + const 合并）
├── maths/         # 基础+特殊数学函数
├── stats/         # 统计与概率分布
├── ndarray/       # N 维数组核心（最大模块）
├── linalg/        # 线性代数
├── algodiff/      # 自动微分
├── optimise/      # 优化算法
├── neural/        # 神经网络层
├── compute/       # 计算图 DAG
├── misc/          # 辅助工具
├── examples/      # 可运行示例
├── owl_mbt.mbt    # 根包入口
└── docs/          # 开发文档
```

**依赖拓扑**（线性无环）：

```
core（零依赖）
  ↑
maths → stats → ndarray → ┬→ linalg ──→ compute
                           ├→ algodiff → ┬→ optimise
                           │             └→ neural
                           └→ misc
```

## 模块概览

| 包 | 功能 | 核心内容 |
|---|------|---------|
| `@core` | 类型与常量 | Number/Index/Padding 枚举 + OwlError + 17 个数学常量 |
| `@maths` | 数学函数 | 基础运算 + erf/erfc + sigmoid + signum + 数论（素数/模运算） |
| `@stats` | 统计分布 | PRNG + 5 种分布采样 + 描述性统计 + 直方图 + KDE |
| `@ndarray` | N 维数组 | strided Ndarray + 创建/切片/运算/广播/规约 + 卷积/池化 |
| `@linalg` | 线性代数 | LU/Cholesky/QR/SVD 分解 + inv/det/logdet/rank/trace + 三对角求解 |
| `@algodiff` | 自动微分 | 前向+反向模式 + diff/grad/jacobian/hessian API |
| `@optimise` | 优化算法 | 梯度下降 + 动量法 + 正则化 + 学习率调度 + 梯度裁剪 + 早停 |
| `@neural` | 神经网络 | 10 种层类型（含 inverted Dropout）+ forward/backward + Neuron 图 |
| `@compute` | 计算图 | 120+ Op 全求值（卷积/池化/标量/裁剪/索引）+ DAG + 拓扑排序 + 形状推断 |
| `@misc` | 辅助工具 | 彩色 Logger + Stack[T] + Heap[T] + CountMinSketch + DataFrame |

## 快速开始

```sh
moon add walkzzz/owl_mbt
```

```moonbit
// 创建 N 维数组
let arr = @ndarray.arange(0.0, 10.0, 1.0)

// 矩阵运算
let mat = @ndarray.zeros([3, 3])
let inv_mat = @linalg.inv(mat)

// 自动微分
let f = fn(x : @algodiff.T) -> @algodiff.T raise { @algodiff.sin(x) }
let d = @algodiff.diff(f, @algodiff.pack_flt(0.0))
```

## 示例

```sh
moon run examples/ndarray_demo   # Ndarray 基本操作
moon run examples/neural_demo    # 神经网络前向/反向传播
moon run examples/stats_demo     # 统计与分布采样
```

## 构建

```sh
moon check   # 类型检查
moon test    # 运行测试（1388 个）
moon fmt     # 格式化
moon info    # 生成接口
```

## 修改与适配

相对原项目 owl-base 的主要修改：

1. **Bigarray → 自实现 Ndarray** — 自行实现 strided N 维数组，替代 OCaml Bigarray.Genarray
2. **sigmoid bug 修复** — 原项目 `log(-x)` 疑似 bug，已修复为标准 `1/(1+exp(-x))`
3. **linalg 自实现扩展** — 原项目仅 inv/det/lu，本项目自行实现 Cholesky 分解、QR 分解（Householder）、SVD（单边 Jacobi）、logdet、rank
4. **纯后端实现** — 移除所有 C FFI 依赖，支持 Native/Wasm/WasmGC/JS 四后端
5. **错误处理** — OCaml 异常 → MoonBit checked errors（suberror + raise）
6. **可变状态** — OCaml `ref` → MoonBit `Ref[T]`
7. **原项目未实现项自行实现** — dawsn（原 NOT_IMPLEMENTED 占位）、SVD、FFT（radix-2，一维 2 的幂）、gamma/beta/J0/J1/Y0/Y1（原在 Cephes C 层，超出纯移植范围；Y0/Y1 见 `maths/bessel_y.mbt`）

## 尚未移植的功能

- 完整 BLAS/LAPACK 接口（0.3.43 只做 `axpy` / `gemv` / `gemm` 三个稠密入口，无分块、
  无 `alpha`/`beta` 组合形式；LAPACK 除 `linalg/` 现有 LU/SVD/QR/Cholesky 外不扩）
- 稀疏 LU/Cholesky 分解（`sparse/` 已有三角求解与共轭梯度 `cg`；带 pivoting 的稀疏 LU 与稀疏 Cholesky 未做，需要直接分解时用 `to_dense` + `linsolve_lu`）
- Plotting（**不移植，非待办**）：Owl 的 Plotting 依赖 Cairo/Graphics 后端，纯 MoonBit 无
  对应能力；用 SVG 文本自绘只能覆盖折线/散点，坐标轴、刻度、图例、布局的测试与变异成本
  高于收益，展示需求由 `docs/index.html` 承担。决策见
  [governances/20261213_0.4.0_project/s4_plotting_decision.md](governances/20261213_0.4.0_project/s4_plotting_decision.md)

### 已知限制（诚实标注）

- **`hessian` 是解析梯度的中心差分**（`h_j = 1e-5·(1+|x_j|)`，误差 O(h²)≈1e-9，代价 `2n` 次梯度求值），不是二阶自动微分。0.3.35 之前它是 `jacobian(grad(f))`（反向套反向），在 `concatenate`、带轴 `sum` 上会**静默丢掉二阶项**（`sum((concat(x,x))^2)` 返回零矩阵）。真正的二阶 AD 需要让所有伴随把余切保持为 AD 节点，属跨算子族重构，已记入 [docs/defects.md](docs/defects.md) 后续项。
- **池化空窗口的防御分支已在 0.3.42 删除**：Same/Valid 两种 padding 下窗口必与输入相交（`cnt >= 1`），原先的 4 个 `cnt == 0` 单元从不可达防御改成无分支除法；若将来放开显式 padding，证明与再判条件保留在 `docs/quality-ledger.json` 的 `historical_note`。
- 覆盖率口径只统计 11 个 core 包（`bench/`、`examples/`、`playground/` 不计入），见 [docs/control-loop.md](docs/control-loop.md)。

## 代码审查

经过 6 轮代码审查（141 个问题）：P0-P1 严重项全部修复；P2-P4 共 78 项中 28 项已修复，其余项以文档标注行为或记录为已知限制（详见 `reviews/` 目录）。2026-11 迭代补齐了 ndarray 边界校验、`col_min`/`col_max` 空列、`slicing` step==0 等静默错误风险项，并完成 compute 计算图全 op 求值、Dropout/梯度裁剪/早停实现、LU 分解去重与测试盲区补齐。

## FAQ 与踩坑指南

**Q1：从 0.1.1 升级后编译报包找不到 / `@types` 未定义？**
0.2.0 重构了包布局（`src/` 前缀移除、`@types`+`@const` 合并为 `@core`），按[迁移指南](docs/migration-0.1.1-to-0.2.0.md)的映射表更新 `moon.pkg` 的 import 路径。

**Q2：调用 ndarray 函数报参数类型不匹配（`Int` vs `Int32`）？**
0.2.0 将索引/形状参数统一为 `Int32`。整数字面量（`1`、`0`）按上下文自动重载无需改动，仅需修正显式类型注解；MoonBit 中 `Int` 即 `Int32`。

**Q3：可选参数传参语法报错？**
MoonBit 新语法为 `f(x~1)`（`~` 后直接跟值），旧写法 `f(x=1)` 已弃用。受影响函数清单见迁移指南第三节。

**Q4：在包内添加警告抑制的正确方式？**
`moon.pkg` 中使用 assign 语句 `warnings = "-79"`（`warn-list` 是旧 JSON 格式字段名，在新格式中会导致词法错误）。诊断编号可用 `moon explain --diagnostic 79` 查询含义。

**Q5：为什么某些函数新增了 `raise` 声明？**
0.2.0 为 ndarray 补齐了边界校验（axis 越界、形状不一致、非法步长等），这些函数从静默接受非法输入改为显式抛出 `OwlError::InvalidArgument`。若你的调用点在 `noraise` 上下文，需补 `catch` 处理。

**Q6：`derive` 写在哪里？**
使用新语法 `#derive(Debug)` 独立一行放在类型声明之前；旧式尾部 `} derive(Debug)` 已弃用。

- 测试覆盖率：核心逻辑 **100%（9616/9616，排除 bench/examples）**，由 `node scripts/check_coverage.mjs` 实测（门槛 99.9%，取自 docs/quality-ledger.json）；历史文档中的 97.4% / 97.7% / 98.1% / 99.4% / 99.7% 为旧口径，已废弃
- 变异测试：`node scripts/mutation_test.mjs` **1316/1316 KILLED**（Yule–Simon 的 alpha 下界、非整数点的零质量、ln Γ 归一化符号、pmf 的 exp 与支撑外取值、cdf 的 expm1 符号与下支撑常数、logcdf 的 log1mexp 与下支撑 -inf、sf 的 exp 与下支撑端点、logsf 的下支撑常数、ppf/isf 的两端端点与判据所对的上/下尾、二分起点，Tukey lambda 的 lambda=0 分支、两条幂的加减与除法方向、logistic 分位的第二项、支撑上界 1/lambda 与 lambda>0 判据、ppf/isf 的两端端点与镜像符号、cdf 的区间外钳位与二分方向、sf 的镜像、pdf 的端点钳位与两条斜率、logpdf/logcdf/logsf 的 ln，Erlang 的形状整数契约与 scale 下界、八处委托的上下尾/分位互换，对数级数的 p 两端守卫、归一化符号、部分和提前收束阈值、logpmf 的 ln k 与归一化符号、pmf 的 exp 与支撑外取值、cdf 的归一化乘除与 1 上钳、logcdf 的 ln 与下支撑端点、sf 的归一化乘除与下支撑端点、logsf 的 ln 与下支撑常数、上尾截断判据、ppf 的两端端点与前向扫描方向、isf 的两端端点与二分下界，Wigner 半圆的半径下界、支撑外的对数密度、1/R² 归一化的两次 ln、√ 内的半权重、pdf 的 exp、cdf 的 0.5± 与 π 归一化、asin 的 R 缩放、logcdf 的 0.5 常数与右端 -inf、sf 的加减与 acos/asin 互换、左端端点值、logsf 的加减与 ln、ppf/isf 的二分方向，Benford 的倒数丢失、ln(ln 10) 归一化常数、pmf 的 exp、cdf 的左右端点、台阶平移、floor/ceil 取整、logcdf 的 ln 与下支撑 -inf、sf 的台阶与右端端点、logsf 的 ln 与下支撑常数、ppf 的闭式偏置与端点、isf 的乘除方向，卡方的自由度下界、ln2 系数与 ln x 幂次、对数域的三项符号、ln Gamma 的 k/2、x = 0 的三支互换与半正态常数、pdf 的 exp、四处 x² 变换与上下尾互换、ppf 的 sqrt 方向，折合正态的 sigma 下界、钳位阈值与端点、pdf/logpdf 的第二项、cdf 的加减与自减、logcdf 的 ln、sf 的加与第二项、logsf 的两项、对数域加法位移方向、ppf/isf 的二分方向与端点落点，反正弦的区间退化守卫、pdf 的 √ 内乘除、开支撑端点、logpdf 的 0.5 权重分配、cdf/sf/logcdf/logsf 的 2/π 常数与两端 asin 辐角方向、ppf/isf 的余弦镜像与半权重、ppf 的负概率守卫，Topp–Leone 的 a=0 守卫、pdf 的两次幂与支撑外取值、logpdf 的 ln 2a 与 (a−1) 指数、x=0 三支、雅可比 log1p 符号、cdf 的 1/a 指数、logcdf 的 a 权重、sf/logsf 的 log1p 符号、ppf/isf 的 1/a 与端点落点，逆 Gamma 的 alpha/beta 下界、logpdf 的 ln beta 权重与 ln Γ 符号、雅可比 (alpha+1)、`beta / x` 的倒数方向、四处支撑端点值、两侧不完全 Gamma 的上下尾互换、ppf/isf 的比值方向，逆卡方的两个半自由度与 beta 0.5、八处委托的上下尾与分位互换、半柯西的 2/pi 常数与 pi 常数、钳位边界、四个尾量的 atan 辐角方向、三处支撑端点值、ppf 的无穷落点与半角因子、isf 的倒数方向，Lévy 的 z 上 2 因子、pdf 的 1.5 次幂与指数 2 因子、logpdf 的 √ 与 1.5 权重、erf/erfc 两处互换、四处支撑端点值、ppf 的 p/2 与 isf 的 (1+p)/2、Cauchy 的两条 `atan(1/z)` 倒数支与 `1 - atan` 的互补、`pi` 常数、`tan` 的辐角镜像、两个端点无穷的方向、幂分布的上/下端三支符号与 `expm1`/`log1mexp` 的配对、GEV 的支撑符号与两条外极限、`-t^(-1/xi)` 的指数符号、Gumbel 退化支的 z 符号、ppf/isf 的 `-ln p` 与 `-log1p(-p)` 互换、`expm1` 的 ÷ξ、Logit-normal 的 logit 符号与雅可比两项、`1/(1+exp(-·))` 的 ppf/isf 互换、四个尾量的正态上下尾互换、支撑端点守卫、Nakagami 的 m/omega 下界与 ln2 归一化因子、首项 x^2m−1 与 x^2/omega 的指数、四个尾量走 Gamma(m,1) 的上下尾与尺度、ppf 的 sqrt 与 Gamma 尺度、Burr 的 c/k 下界与 x^c 幂次、c=1 处密度常数、log1p 的 (k+1) 指数、cdf 的 −expm1 符号、logcdf 的 log1mexp、ppf/isf 的 ÷k 与 ln 符号、Maxwell 的 s 与 s² 换算、γ(3/2,2) 的 shape 与上下尾、ppf 的 sqrt 与尺度、对数 Cauchy 的两条 atan 倒数支与 sf 互补、1/x 雅可比、log1p 的 z²、ppf/isf 的 tan 符号与半周期平移、支撑外的端点值、半正态的 √2 缩放与 erf/erfc 两侧、logpdf 的二次项符号、ppf 与 isf 的上尾映射与符号、负输入钳位，广义 Pareto 的 H 与 expm1(log1p) 口径、ξ 的除乘与符号、短尾上界表达式、三处支撑守卫的端点值、NaN 形状拒绝、半逻辑的 pdf 分母因子与常数 2、logpdf 的 ln sigma 符号与 log1p 权重、cdf 与 logcdf 的 expm1 符号、sf 的常数 2、logsf 的 log1p 符号、ppf 的两条 log1p 方向、isf 的 ln(2−p) 端点、钳位下界，对数均匀的 pdf 的 x 与 ln(b/a) 口径、logpdf 与 cdf 和 sf 的归一化方向、logcdf 与 logsf 的 ln 符号、ppf 的 a 基点与指数形式、isf 的指数符号、三处支撑守卫的端点值、Beta prime 的 y 指数偏置、贝塔归一化方向、尾部指数符号、两支反向赔率映射与钳位下界，Gompertz 的 k 缩放、expm1 内符号、pdf 与 logpdf 的 k 符号、cdf 与 logcdf 的 expm1 符号、sf 与 logsf 的 k 符号、ppf 与 isf 的 ln 方向、Kumaraswamy 的钳位上界与 b q 的对数嵌套、Fréchet 的 r 指数与 expm1 符号、Weibull 的 k−1 指数与 1/k 幂、Gumbel 的 log1mexp 符号与 ppf/isf 的 ln 嵌套、Pareto 的支撑比方向/expm1 内符号/ppf 的 alpha 位置与 isf 上界、Rayleigh 的两处指数 2/平方与 ppf 的 log1p 符号、逆高斯的第二项符号/倍增上界/两处二分方向与 logaddexp 位移、逻辑分布的两支 cdf/sf 与对数形式、拉普拉斯的两侧互补与 ppf/isf 符号、三角分布的退化众数（c=a、c=b）与两侧平方项、Zipf–Mandelbrot 的 θ 守卫/s=0 守卫/归一化符号/双侧求和与二分、负超几何的上升阶乘项/支撑上界（r=K 的极点相消）/尾部求和与 r≤K 守卫、离散幂律的支撑域/归一化常数符号/尾部求和起点/二分方向与 s>0 守卫、Beta-二项的 beta 归一化符号/上下界守卫（整数 b 的极点相消）/尾部与二分方向、离散均匀的支撑域/闭式 cdf/sf/分位取整与参数守卫、超几何的 logpmf 组合数、cdf 自下界累加与 sf 自上界累加、二分求根与支撑上下界、几何/负二项的 pmf/尾/分位与参数守卫、stats/maths/misc、ndarray 的矩阵与卷积/池化反向、compute 的广播/点积/归约/环检测/标量幂顺序、concat 非轴维守卫、copy_/copy_row_to 的尺寸与索引守卫、linsolve_lu 右端守卫、reshape 与反向参数校验、scan 首步跳过、逐维索引越界、concatenate 标量拒绝、quantile 上界、ifft 2 的幂守卫、softplus 负饱和、广播前导维归约轴、relu 掩码前向节点、广播被拉伸轴收缩顺序、非方阵 jacobian 方向、linsolve_lu 一维右端、Row 空输入、row/rows 索引守卫、谓词与 trace/diag 的秩守卫、svd 零奇异值列补齐、of_rows/of_cols 的行长契约、draw 块 gather、one_hot 越界拒绝、切片 spec 边界与零长维度短路、linalg 八入口秩守卫、copy_row_to/copy_col_to 秩守卫、to_rows/to_cols 秩守卫、of_array/of_arrays 源长度守卫、scan 轴范围与负数轴归一化、kendall_tau 等长校验、gamma 负半轴符号奇偶、relu6 饱和上限、diag 高矩阵列钳位、sum_slices/log_sum_exp/softmax 的轴边界、sum/min/max 的归约轴归一化、algodiff.sum 的 adjoint 轴、compute eval 的负轴归约语义、squeeze 的负轴与非 1 维拒绝、expand 的插入位置、concatenate 负轴与 concatenate/stack 的零长输入、softmax 标量早返回、split 负轴归一化、transpose 逆置换 adjoint、algodiff.concatenate 的轴归一化/分派/常量切向、repeat/tile 的零 reps 与负 reps 守卫、transpose 空数组、pad 空源、广播零长结果的维度规则、零长归约轴的切片数守卫、min/max 零长轴拒绝、jacobian_prime 的 1-D 拒绝、sum adjoint 的 keep_dims 分支、trace 的 min(m,n) 选择、稀疏矩阵的重复项合并/零项丢弃/行内排序/matvec 累加/转置重排/from_dense 过滤，Irwin–Hall 的 n 下界与整数契约、阶乘归一化、交替符号的奇偶判据、`(x - k)^n` 的幂次、cdf/pdf 的钳位方向与两端端点、sf/isf 的镜像、ppf 二分方向与端点落点，离散 Weibull 的 q 与 beta 守卫、logsf 的 (k+1) 位移与 ln q 除法、sf 的支撑下界、cdf 的 expm1 符号、logcdf 的 log1mexp、pmf 的基项与两次幂、logpmf 的括号项、ppf/isf 的 1/beta 反演、ceil 减一与钳位，Bates 的 n ≥ 1 整数与 b > a 守卫、标准化的乘除方向与分母、cdf/sf/logcdf/logsf 四条委托的上下尾互换、pdf 的 n/(b−a) 雅可比与 n 因子、logpdf 的 jacobian 乘除与符号、ppf 的 1/n 与 isf 的镜像换尾与锚点，非中心卡方的 k/λ 守卫与 k 整数契约、混合截断下标、cdf/sf 权重递推的 ÷j、λ = 0 三处退化分支、原点处的 0/1 端点、cdf/sf 的 0.5 钳位、ppf/isf 的端点与二分方向、logcdf/logsf 的 ln 互换、Poisson 均值 λ 与 λ/2 的换算、pdf 混合的卡方入口，Dagum 的 x<0 钳位方向、a/p 下界、logcdf 核的符号与 -a 幂次/形状参数互换、logpdf 的 (−ap−1) 系数符号与原点取值、cdf 的 exp 与 expm1 互换、sf 的 expm1 符号、logcdf/logsf 的 log1mexp 与直接核互换、ppf 的 ln 符号与 a 指数方向、isf 的换尾与内部符号，非中心 F 的 λ 下界、Poisson 混合截断、cdf 的 y 变换与步长/权重递推、sf 的 z 变换与 beta 参数顺序/权重递推、pdf 的尺度因子与 x 缩放/雅可比乘除、λ = 0 三处退化分支、原点处的 0/1 端点、cdf 的 0.5 钳位、ppf/isf 的端点与二分方向、logcdf/logsf 的 ln 互换，截断正态的 sigma 下界与 a<b 契约、`_tn_interval` 的 erfc 相减与跨零点反射、logpdf 的端点分支与归一化符号、cdf 端点与归一化乘除、sf 端点与段选、logcdf/logsf 的 ln 互换、ppf/isf 两条分支路由（上尾差与下尾和）与端点落点，广义正态的 alpha/beta 下界、logpdf 的 Gamma 参数与 ln alpha 符号/绝对值、pdf 硬编码 beta、cdf/sf 的上下半轴互补、logcdf/logsf 的 ln 2 符号与 log1p 符号、ppf/isf 的端点无穷方向、上下半轴镜像符号与 sf 的 gamma 上下尾互换，广义逻辑分布的 s/alpha 下界、logcdf 的负号与 softplus 辐角、cdf/sf 的 exp 与 expm1 符号、sf 的 1−cdf 相消、logsf 的 log1mexp 符号、logpdf 的 +1 指数/ln s 符号/z 符号/softplus 辐角、pdf 的 exp 入口、ppf/isf 的区间守卫与端点无穷方向、ppf 的尺度符号与 ln q 符号、isf 的 log1p 辐角与 ln q 替换，对数 Student-t 的 df/sigma 下界、logpdf 的支撑外取值/ln sigma 与雅可比符号/尺度方向、pdf 的 sigma 硬编码、cdf/sf/logcdf/logsf 的支撑外取值与上下尾互换、ppf 的区间守卫与端点、ppf/isf 的对称符号与 student_isf 委托，非中心 Beta 分布的 λ 下界、cdf/sf 混合求和的权重指数符号与积分端、权重递推的对数阶乘符号、sf 混合的 beta 参数互换、pdf 混合丢掉 Poisson 平移、λ=0 退化分支的上下尾互换与 pdf→cdf、ppf/isf 二分方向、p 区间守卫与端点映射、cdf/sf 的零端点、logcdf/logsf/logpdf 对数错配，Balding–Nichols 分布的 Fst 映射乘除与形状参数互换、pdf 形状互换、cdf/sf 与 logcdf/logsf 上下尾错配、ppf/isf 委托互换，非对称拉普拉斯分布的 kappa 下界、pdf/logpdf 左右支的指数缩放与符号、logpdf 归一化 ln 的倒数、cdf/logcdf 的指数缩放与符号与 log1p 减号、sf 左支 expm1 符号与右支分母、logsf 左右支符号、ppf/isf 的 q 区间守卫与端点映射、ppf 左支 kappa 对数符号与右支乘除、isf 左右支的符号与 log1p 辐角，对数拉普拉斯分布的 logpdf 支撑外取值与雅可比符号、pdf 漏 exp、cdf/sf/logcdf/logsf 支撑外取值与 Laplace 上下尾互换、ppf/isf 区间守卫与端点映射与委托互换，Birnbaum–Saunders 分布的 alpha/beta 下界、z 的分子符号与乘加、u 的 alpha 乘除、根号内常数与两支加减号、logpdf 支撑外取值、归一化 ln 符号、二次项符号、ln(x+beta) 的乘加、ln(2 alpha) 的因子、雅可比两项符号、pdf 漏 exp、cdf/sf/logcdf/logsf 支撑外取值与 gaussian 上下尾互换、ppf/isf 的 q 区间守卫、端点映射、形状参数互换、u 的幂次与 beta 缩放与镜像符号，双曲正割分布的 logpdf 线性尾符号、cosh 修正符号与 2 倍指数、绝对值缺失、pdf 漏 exp、cdf/sf 左右支的 2/pi 因子、减号与指数符号、logcdf/logsf 的 ln(2/pi) 加减、log_atan_exp 辐角符号、log1p 减号、小参数阈值与 atan 平方、ppf/isf 的 q 区间守卫、端点无穷方向、2/pi 因子与 tan/sin 互换与镜像符号，Moyal 分布的 sigma 下界、z 的分子符号与乘除、logpdf 归一化符号/ln sigma 符号/线性项符号/指数项符号、pdf 漏 exp、cdf/logcdf/sf/logsf 的指数符号与 erfc/erf 互换、sqrt 2 缩放、ln 2 加减与 gaussian 上下尾及位移、logsf 漏 ln、ppf/isf 的 q 区间守卫、端点无穷方向、半概率缩放、上下尾互换、log 项符号、位移项与 2 倍因子，广义指数分布的 beta/lambda 下界、w 的符号与指数符号、logpdf 支撑外取值/ln lambda 符号/线性项符号/(beta-1) 移位/括号补集、pdf 漏 exp、cdf/sf/logcdf/logsf 支撑外取值与幂次/因子丢失、sf 符号、logsf 取 ln、ppf/isf 的 q 区间守卫、端点映射、外层负号、lambda 乘除、1/beta 幂次与尾部补集，广义 Gamma 分布的三参数下界（a/d/p）、logpdf 支撑外取值与 x=0 的 ap<1 / ap>1 / ap=1 三支、三支的系数与 ln p / ln d / ln Γ(a) / (ap−1) / 幂次项符号、pdf 支撑外取值与漏 exp、cdf/sf/logcdf/logsf 的零端点值、不完全 Gamma 上下尾与 x/d 与 d 乘除、logcdf/logsf 漏 ln、ppf/isf 的 q 区间守卫、端点映射、Gamma 分位上下尾互换、尺度因子乘除与 1/p 指数，exGaussian 分布的 sigma/lambda 下界、log_add 的位移符号、log_phi 远尾阈值与渐近式二次项/log z 符号、log_phi 委托上下尾、logpdf 的 ln lambda 误用 / k 乘除 / loga 交叉项符号 / phi 位移符号、pdf 漏 exp、cdf/logcdf 的 log1mexp 符号 / d 加减 / lcdf 基点 / 漏 exp、sf 委托下尾、logsf 的 gaussian 上下尾互换 / phi 项符号 / k 乘除、ppf/isf 的 q 区间守卫、端点映射、左右括号条件与二分方向、左括号起点（mu））
- 计算图可靠性：`compute/shape_oracle_wbtest.mbt` 对「推断形状 vs 实际求值形状」做差分断言（约 60 组），`compute/regression_wbtest.mbt` 锁定转置形状与输入更新后的缓存失效，`compute/audit_wbtest.mbt` 覆盖 `-1` 重塑/广播不兼容/秩校验/多输出/环检测，`compute/value_oracle_wbtest.mbt` 逐元素核对算子映射，`compute/shape_guard_wbtest.mbt` 断言畸形输入下推理必须答 `None` 且 `eval` 拒求值，`stats/histogram_edge_wbtest.mbt` 固定分箱边界与归一化的错误契约，`ndarray/extra_test.mbt` 断言复制/填充/打印的边界行为，`linalg/linalg_edge_test.mbt` 固定非方阵、奇异矩阵与零枢轴的错误契约，`ndarray/extra_test.mbt` 断言复制/填充/打印的边界行为，`linalg/linalg_edge_test.mbt` 固定非方阵、奇异矩阵与零枢轴的错误契约；缺陷台账见 [docs/defects.md](docs/defects.md)

## 维护与反馈

- **维护者**：walkzzz
- **问题反馈**：[GitHub Issues](https://github.com/toadium/owl-mbt/issues)（附最小复现 + moon 版本 + 后端）
- **响应时效承诺**：Bug 报告 48 小时内响应；安全漏洞 72 小时内评估并给出修复计划；高危问题在一个补丁版本内修复
- **贡献**：欢迎 PR，流程与质量门禁见 [CONTRIBUTING.md](CONTRIBUTING.md)；公开契约变化通过 `pkg.generated.mbti` 接口快照在 CI 中自动校验（mbti diff 未记录于 CHANGELOG 则阻断合并）
- **文档地图**：[docs/README.md](docs/README.md) —— 每份文档负责什么、当前数字（1388 测试 / 100% 覆盖 / 1316 变异）从哪来、以及一条条可复算的命令
- **质量控制回路**：指标阈值、缺口台账与四层闭环见 [docs/control-loop.md](docs/control-loop.md)；`node scripts/control_card.mjs` 把覆盖率、变异、文档断言与缺口到期做一次对账；状态向量与成熟度自判见 [docs/quality-state.md](docs/quality-state.md)（当前 L4，L5 还差的两条已逐条列明）
- **性能数据**：核心操作基准（wasm/native 两口径）见 [docs/benchmark.md](docs/benchmark.md)，基准工具为 `bench/` 可执行包（`moon run bench --release`）
- **发布节奏**：功能以次版本发布，修复以补丁版本发布；版本随 mooncakes.io 发布并打 git tag

## 许可证

本项目采用 [GNU LGPL-2.1+ 许可证](LICENSE)（`SPDX-License-Identifier: LGPL-2.1-or-later`）。

本项目是 [Owl](https://github.com/owlbarn/owl)（LGPL-2.1+）的 MoonBit 移植：由 OCaml 源码翻译而来，属改编/衍生作品，因此按 LGPL-2.1 对衍生作品的要求，整体沿用原项目许可证，而非另选宽松许可证。上游版权归属、移植声明与许可证选择说明见 [NOTICE](NOTICE)；LGPL-2.1 全文见 [LICENSE](LICENSE)。

使用方须知：以 MoonBit 库依赖方式链接使用本库（`moon add walkzzz/owl_mbt`）不要求下游项目改变自身许可证；若修改本库源码或以源码形式并入自有作品，则修改/衍生部分需按 LGPL-2.1+ 分发。
