# 发布清单（owl-mbt）

> 本文件回答一件事：**怎么把一个版本安全送上 mooncakes，以及在发布前后各自该看什么数字。**
> 和 astrolabe 的 `docs/release.md` 同一套标准；差异只在包名、11 个包的目录结构与门禁脚本清单。

## 1. 一条命令的总闸

```sh
node scripts/check_release_ready.mjs            # 全量，约 1–2 小时（变异是大头）
node scripts/check_release_ready.mjs --skip-slow # 快步骤，约 3 分钟
node scripts/check_release_ready.mjs --online    # 额外验 registry（发布之后跑）
```

12 步按顺序执行，任何一步红就整体红：

| # | 步骤 | 判据 | 失败意味着 |
| --- | --- | --- | --- |
| 1 | `moon fmt --check` | 无格式 diff | 提交前没跑 `moon fmt` |
| 2 | `moon check --deny-warn --target all` | 四后端零警告 | 有未使用变量、可疑类型等 |
| 3 | `node scripts/check_docs.mjs` | A1–A7，`failed: 0` | 版本 / CHANGELOG / 徽章 / 死链不一致 |
| 4 | `node scripts/check_pages.mjs` | 62 checks | 展示页资源或 wasm 导出漂了 |
| 5 | `node scripts/check_package.mjs` | PKG1–PKG9 | 包缺文件、混进 `_build`、带 BOM、超体量 |
| 6 | `node scripts/check_coverage.mjs` | 聚合 ≥ 99.9% 且 covered ≥ baseline | 有分支没被测到 |
| 7 | `node scripts/control_card.mjs --coverage cov.full.txt` | 台账、缺口、基线三方一致 | 台账数字与实测漂移 |
| 8 | `node scripts/state_vector.mjs` | C1–C7 全过，成熟度可判 | 状态向量与台账/传感器不一致 |
| 9 | `node scripts/check_coverage_matrix.mjs` | 四后端逐文件 100%（例外须登记） | 某后端走了没测到的分支 |
| 10 | `node scripts/check_perf.mjs` | 7 条比值 + 1 条条目数 | 复杂度退化，或基准被优化掉 |
| 11 | `node scripts/mutation_test.mjs` | 129/129 KILLED | 有变异体存活 = 测试没抓住 |
| 12 | `node scripts/verify_published.mjs` | PUB1–PUB6 | registry 上没有这个版本（发布前**必然红**） |

第 12 步在发布前一定是红的——这是设计，不是故障。它红就是在提醒"这个版本还装不到"。

## 2. 发布流程

```sh
# 1) 确认版本号与变更记录一致
grep version moon.mod                 # 必须与 CHANGELOG 顶层版本相同
node scripts/check_docs.mjs           # A1 就是这条

# 2) 快步骤门禁
node scripts/check_release_ready.mjs --skip-slow

# 3) 打包门禁（同时会重打 zip，验证 registry 会收到什么）
node scripts/check_package.mjs

# 4) 发布（人工执行，脚本不代跑）
moon publish

# 5) 发布后验证：PUB1–PUB6 全过才写 docs/published.json
node scripts/verify_published.mjs
git add docs/published.json
git commit -m "chore: 记录 <version> 上架验证"
```

`moon publish` 需要 mooncakes 凭据；这一步故意不脚本化，避免 CI 或本地脚本替人按下发布键。

## 3. 发布后必须核对的四件事

1. **`latest_version` 真的指过去了**（PUB3）。上架成功但索引没更新，`moon add` 拿到的还是旧版本。
2. **`build_status = success`**（PUB4）。registry 侧编译失败时，包在册但装下来是坏的。
3. **metadata 与 `moon.mod` 逐字段一致**（PUB5）：license / readme / repository / description / keywords。
4. **端到端能装能跑**（PUB6）：临时模块 `moon add walkzzz/owl_mbt@<ver>` → 消费者包调
   `@maths` 的 sin / exp / cos / hypot → 输出 `ok`。这一条才是"用户装上能用"的唯一证据。

## 4. 失败分类（照这个顺序排）

| 现象 | 含义 | 处理 |
| --- | --- | --- |
| `Module walkzzz/owl_mbt has no version X.Y.Z` | 该版本根本没上架 | 发布它；不要改 `moon.mod` 往下溜 |
| `409 Conflict` / 版本已存在 | 同版本重发 | 提一个新版本号，不要试图覆盖 |
| `Lexing error at 0..3` | `moon.mod` / `moon.pkg` 带 UTF-8 BOM | PKG9 会先拦住；去掉 BOM 后重发新版本 |
| `error: conflicting trace metadata for file id ...` | `_build` 里多套覆盖率元数据打架 | `moon clean` 后重跑；脚本已固定"先 clean 再采" |
| PUB3 红而 PUB2 绿 | 上架了但 latest 没指过去 | 等索引刷新，必要时 `moon update` |
| PUB5 红（字段 diff） | 包内 `moon.mod` 与仓库不一致 | 检查是否发布前改过 metadata 却没提交 |

## 5. 与 astrolabe 的差异（别照抄结论）

- **规模**：owl-mbt 是 11 个包、163 个 `.mbt`、16 个 `moon.pkg`，所以 PKG5（每个源文件都进包）
  比 astrolabe 更要紧——漏一个包的 `moon.pkg`，消费者 `add` 后整块模块消失。
- **覆盖率**：owl-mbt 有 2 处 `defensive_unreachable`（池化空窗口），聚合上限是 99.93%，
  所以门槛是 99.9% + 逐文件 100% 例外登记，而不是 astrolabe 的直接 100%。
- **性能**：两边都只守同轮比值；owl-mbt 的比值来自 `bench/main.mbt` 的同族尺寸对
  （add 64/128、dot 32/64、inv 16/32、svd 8/16、gaussian 100/1000、fft 256/1024）。

## 6. 已知坑

1. **`_build` 是易失的**：跑过 `check_coverage_matrix.mjs`（四后端）之后再跑 `check_coverage.mjs`，
   必须让它先 `moon coverage clean`，否则报 trace 冲突。
2. **`.mbti` 漂移**：改公开 API 后要 `moon info` 并提交 `pkg.generated.mbti`，CI 用 `git diff --exit-code` 卡。
3. **单文件项目**：`.mbtx` 走 single-file 模式，会以文件名当包 id。别再往仓库根放
   `bench.mbtx` 这类副本——它会和 `bench/` 包争同一个 id（0.3.36 已删除）。
4. **变异要大头时间**：全量 129 个变异体约 45–50 分钟，CI 里放在周六 schedule，
   单点调试用 `ONLY=M126 node scripts/mutation_test.mjs`。