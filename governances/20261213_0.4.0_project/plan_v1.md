# 0.4.0 立项（v1）

> 2026-12-13 · owner: maintainer · 状态：S1 已完成（0.3.41）、S2 已完成（0.3.42）、S3 已完成（0.3.43，917×4 / 158 变异 / 5936-5936 = 100%）、S4 已结项（不移植 Plotting，见 `s4_plotting_decision.md`）；版本号已切 0.4.0，`moon publish` 由维护者执行
> 依据：README「尚未移植的功能」、`docs/quality-ledger.json` 的 `review_by: 0.4.0` 缺口、
> `docs/quality-state.md` 的成熟度自判（L4）。

## 目标

把 0.3.x 的「功能块逐块加、每块过门禁」推进到一次可发布收口：0.4.0 发版时，
README 的三条「尚未移植」要么实现、要么改成有理由的边界声明；台账里两条 0.4.0 到期缺口
必须清零（补用例或重新论证并改期），不允许带着过期债务发版。

## 范围（按顺序，每块独立提交）

| 编号 | 内容 | 完成判据 |
|---|---|---|
| S1 | 稀疏求解器：CSR 三角求解（下/上、可选单位对角）+ 共轭梯度 `cg` | 与稠密 `linsolve_lu` 对拍；非方阵 / 非三角结构 / 零对角 / 不收敛 / 非正定全部抛错且有用例 |
| S2 | 池化缺口清账：`nn_pool.mbt` 63/65、`nn_backward_pool.mbt` 101/103 | 两个 `cnt==0` 分支要么补可达用例，要么在台账里重写不可达证明并改 `review_by` |
| S3 | BLAS 核心子集：`gemv` / `gemm` / `axpy` 的稀疏-稠密入口，声明与 `matvec` / `matmul_dense` 的边界 | 与现有 `matvec` / `matmul_dense` 结果一致；不复制两套实现 |
| S4 | Plotting 决策 | 结论写进 README：要么用 SVG 自绘（零依赖），要么明确不移植及理由 |

## 非目标

- **完整 BLAS/LAPACK 接口**：体量与维护成本不匹配当前单人维护节奏，S3 只做核心三件。
- **稀疏 LU / Cholesky**：无 pivoting 的稀疏 LU 在一般矩阵上不稳定，带 pivoting 的实现
  需要符号分析 + 数值分解两阶段，错误处理面远大于本库现有契约；S1 的 `cg` 覆盖
  「对称正定、只求解」的主场景。需要直接分解时用 `to_dense` + `linsolve_lu`，代价写明。
- 二阶自动微分（已记入 `docs/defects.md` 后续项，不属 0.4.0）。

## 验收（沿用现有门禁，不新增指标）

每块合并前：`moon check --deny-warn --target all` 零警告、`moon test --target all` 全绿、
`moon fmt --check`、覆盖率 ≥ 99.9%（core 11 包）、变异全 KILLED、`check_docs` 0 失败、
`check_pages` ≥ 62、`check_package` PKG1–PKG9、控制卡 PASS、状态向量 C1–C7 全过。
数字变化必须能被 `scripts/*.mjs` 复算，文档同步改，不接受只改文档不改断言。

## 风险

1. **CG 的适用边界**：只承诺对称正定；`pAp <= 0` 时抛错而不是继续迭代。非对称系统
   由调用方转 `to_dense` + `linsolve_lu`，文档写明。
2. **三角求解的结构校验**：下三角求解时若行内出现列号大于行号，说明矩阵不是下三角；
   静默忽略会给出错误结果，因此按契约抛 `InvalidArgument`，代价是每行一次列号比较。
3. **S4 与「零 C FFI / 零外部依赖」冲突**：Plotting 若做，只能是 SVG 文本输出，
   不引入图形后端；若判断收益不足，就明确写「不移植」，不留模糊表述。
4. **长任务被宿主回收**：变异全量跑已加 `RESUME=1` 断点续跑（0.3.40），后续仍以
   真实全量结果为准，不用单点结果拼凑全量结论。