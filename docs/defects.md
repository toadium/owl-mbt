# 缺陷台账（compute 计算图）

> 记录已逃逸到外部验收的缺陷：现象、最小复现、代码级根因、修复与回归证据。
> 原则：每条缺陷必须有能先失败的测试，修复后该测试转为常绿回归。

## D1 · 转置形状推断错误

| 项 | 内容 |
| --- | --- |
| 来源 | MoonBit 开源大赛·十一月黑客松组委会验收意见 1 |
| 现象 | 任意维度转置后，计算图推断出的形状与输入相同（`[2,3]` 转置仍报 `[2,3]`），与 `eval` 实际结果 `[3,2]` 不一致 |
| 最小复现 | `Op::Transpose([])` 接在形状 `[2,3]` 的输入后，`infer_shapes` 得 `[2,3]` |
| 根因 | `compute/shape.mbt`：`Transpose(_) => _infer_shape_01(input_shapes)`，`_infer_shape_01` 是「原样透传第一个输入形状」；同时 `compute/eval.mbt` 的 `Transpose(_) => @ndarray.transpose(inputs[0])` 丢弃了 `Op::Transpose(axis)` 携带的排列 |
| 修复 | 新增 `_infer_shape_transpose`：空排列按维度逆序，显式排列按 `out[i] = in[perm[i]]`，并校验排列长度、越界、重复；`eval` 改为 `@ndarray.transpose(x, axis~)`；新增 `op_transpose_axis(axis)` 构造入口 |
| 回归 | `compute/regression_wbtest.mbt`：`regression transpose shape inference matches eval (2D)`、`... honours permutation`；`compute/shape_oracle_wbtest.mbt`：`Transpose([])` / `Transpose([1,0])` / `Transpose([2,0,1])` 三组「推断 == 实际」断言 |
| 状态 | 已修复，常绿 |

## D2 · 输入更新后返回旧结果（图不可可靠复用）

| 项 | 内容 |
| --- | --- |
| 来源 | 组委会验收意见 2 |
| 现象 | 第一次 `eval` 后调用 `set_node_value(input, new_v)`，再次 `eval_outputs` 仍返回旧结果 |
| 最小复现 | `y = neg(x)`；`set_node_value(x,[1,2])` → eval 得 `-1`；`set_node_value(x,[5,6])` → eval 仍得 `-1`（期望 `-5`） |
| 根因 | `compute/eval.mbt` 的 `eval_graph` 只判断 `!is_assigned(n)`：节点一旦计算过，`is_assigned` 永久为 `true`，此后全部跳过；`compute/graph.mbt` 的 `set_node_value` 只更新自身，不使下游失效；`State` 只有 `Valid/Invalid` 两态，但没有任何位置把下游改回 `Invalid` |
| 修复 | `set_node_value`：置自身 `Valid`，并以显式栈沿 `next` 边把全部后代置 `Invalid`（已失效则跳过，避免重复遍历）；`eval_graph`：只重算 `Invalid` 节点，`Valid` 节点复用缓存；新增公开 `invalidate(Node)`、`is_valid(Node)`；`get_node_value` 对「有值但 `Invalid`」抛 `InvalidArgument`，杜绝静默读到陈旧值；`eval_graph` 对未赋值输入报出节点名 |
| 回归 | `compute/regression_wbtest.mbt`：单输入更新、菱形共享子图、1000 层链、50 次连续更新、陈旧值读取报错、缺输入报错；`compute/shape_oracle_wbtest.mbt`：输入形状变化后 `infer_shapes` 不保留旧形状 |
| 状态 | 已修复，常绿 |

## 同批审计（未逃逸，但属同类风险面）

| 算子 | 原行为 | 现行为 |
| --- | --- | --- |
| `Concatenate(axis)` | 透传第一个输入形状（源码注释自认错误） | 沿 `axis` 求和，其余维必须一致 |
| `Stack(axis)` | 透传 | 在 `axis` 插入长度 = 输入个数的轴 |
| `Tile` / `Repeat(reps)` | 透传 | 逐维乘 `reps` |
| `Split(axis, parts)` | 透传 | 输出 0 的轴长为 `parts[0]`，且 `parts` 之和须等于轴长 |
| `Draw(axis, count)` | 透传 | 轴长 = `count` |
| `OneHot(depth)` | 透传 | `[n] → [n, depth]` |
| `Get` | 透传 | `[1]`（与 `eval` 的包装一致） |
| `Row` / `Rows` | 透传 | 1D→`[1,n]`；2D→`[1,cols]`；`Rows`→`[#idxs, cols]` |
| `RowNum` / `ColNum` / `Trace` / `SumReduce` | `[]` 或透传 | `[1]`（与 `eval` 返回的 shape-[1] 一致） |
| `Min/Max/Sum/LogSumExp` | 恒为 `[1]` | 按 `keep_dims`/`axis` 推导（`axis<0` 为 `[1]`） |
| `Conv1d/2d/3d`、`MaxPool/AvgPool 1d/2d/3d`、`UpSampling2d`、`TransposeConv1d/2d/3d` | 透传 | 按 `ndarray` 实际布局与 padding/stride 推导（转置卷积 3D 与 `ndarray.transpose_conv3d` 的实现保持一致） |

证据：`compute/shape_oracle_wbtest.mbt` 对每类算子断言「推断形状 == 求值形状」，并校验求值后节点自身形状与值同步。

## 0.3.4 主动审计（未逃逸，测试缺口补齐）

| 编号 | 现象 | 根因 | 修复 | 回归 |
| --- | --- | --- | --- | --- |
| A1 | `Dot(true,true)` 与 `Dot(false,false)` 结果相同；1D×1D 推断为 `[]`、求值为 `[1]` | `eval`/`infer` 均写死 `Dot(_, _)` | 按标志转置操作数；形状按 `@ndarray.dot` 的四种秩组合推导并校验内维 | `audit_wbtest.mbt` 点积用例；变异 M12 |
| A2 | `SumReduce([0])` 求和整张量并得 `[1]`，与 `ndarray.sum_reduce` 保秩语义不符 | payload 被忽略，`eval` 直接 `sum(x)` | 求值走 `sum_reduce(axis=)`；推断逐轴置 1，空轴全 1 | `audit_wbtest.mbt` 轴语义；变异 M13 |
| A3 | `[2,3] + [4,5]` 推断为 `[4,5]`，求值才报错 | 广播只取 `max`，不校验兼容性 | `_broadcast_shapes` 返回 `Option`，任一侧 `None` 也返回 `None` | `audit_wbtest.mbt` 不兼容广播；变异 M11 |
| A4 | `FMA(x,y,z)` 形状只看前两个输入 | 归入二元广播分支 | 新增 `_infer_shape_broadcast_n` 三输入折叠；`is_binary(FMA)` 改为 `false` | `audit_wbtest.mbt` FMA 用例 |
| A5 | `Reshape([-1])` 推断出字面 `-1`；错误尺寸静默保留旧缓冲区 | 无条件回填 `s` | 解析 `-1`、拒绝多 `-1`/负维/元素数不匹配 | `audit_wbtest.mbt` 重塑用例 |
| A6 | 1D 输入给 `Trace`/`Inv` 会越界 panic；`RowNum` 非 2D 推断仍报 `[1]` | 直接下标 `shape[1]` | 推断返回 `None`，求值先校验秩；conv/pool 同样加秩校验 | `audit_wbtest.mbt` 秩校验用例 |
| A7 | `ScalarPow` 实为 `v ** s`，`PowScalar` 实为 `s ** v` | 两个分支操作数写反 | 纠正为 `s ** v` / `v ** s`，与 `ScalarSub`/`ScalarDiv`/`ScalarAtan2` 一致 | `value_oracle_wbtest.mbt`；变异 M15 |
| A8 | 依赖成环时 `eval_graph` 不报错，只报“取不到父值” | 拓扑排序靠 `visited` 静默断环 | 新增 `has_cycle(graph)`，`eval_graph` 先检测并抛 `InvalidArgument` | `audit_wbtest.mbt` 环检测；变异 M14 |
| A9 | 二元节点少连一条边时 `eval_node` 越界 panic | 无输入个数校验 | `_required_inputs` 按算子返回 1/2/3 并校验 | `audit_wbtest.mbt` 欠连线报错 |

### 0.3.5 已修复：上表两条遗留与反向传播缺陷

| 编号 | 现象 | 根因 | 修复 | 回归 |
| --- | --- | --- | --- | --- |
| B1 | `transpose_conv1d_backward_kernel` 把 5 元素结果 reshape 成 3 元素核形状，`reshape` 一旦严格就崩 | 1D 借道 2D 反向，维度约定（cols/rows、stride 顺序）套错 | 1D/2D/3D 正向与反向全部按同一散射定义直接实现，不再借道卷积反向 | `transpose_conv_wbtest.mbt` 1D/2D/3D 中心差分 |
| B2 | `transpose_conv2d_backward_input` 返回核形状、`transpose_conv2d_backward_kernel` 返回输入形状 | 两个函数分别调用 `conv2d_backward_kernel` / `conv2d_backward_input`，语义互换 | 同上，重写为直接实现对 | 同上；`conv2d` 与 `transpose_conv2d` 伴随恒等式 |
| B3 | `transpose_conv3d` 输出长度按 `in/stride` 计算（与 1D/2D 的 `in*stride` 不一致） | 误用 `_calc_conv3d_output_shape` | 统一 `out = in*stride`（Same）/ `(in-1)*stride+k`（Valid） | 输出形状规则测试 + `shape_oracle` |
| B4 | `dilated_conv{1,2,3}d_backward_kernel` 越界 panic | 把原始核传给 `conv*_backward_kernel`，梯度形状小于下采样所需 | 先 `_upsample_kernel*` 求梯度再 `_downsample_kernel*` | `conv_grad_wbtest.mbt` 膨胀卷积差分 |
| B5 | `ndarray.reshape` 接受元素数不符的形状，产出不一致数组 | 只校验 `-1` 可整除，不校验总数 | 校验总数与负维 | `transpose_conv_wbtest.mbt` 错误路径；变异 M19 |
| B6 | `compute` 的 `TransposeConv3d` 形状推导复用 `conv3d` 规则 | `rank == 3` 特判 | 删除特判，统一转置卷积公式并校验通道/步长 | `shape_oracle_wbtest.mbt` |

证据：`ndarray/transpose_conv_wbtest.mbt`（解析值、形状规则、伴随恒等式、错误路径）、`ndarray/conv_grad_wbtest.mbt`（7 组有限差分）。此前遗留表中「未修」的两条已全部关闭，不再作为已知限制。

### 0.3.6 已修复：NN 反向接口的参数校验缺口

| 编号 | 现象 | 根因 | 修复 | 回归 |
| --- | --- | --- | --- | --- |
| C1 | `conv2d/3d_backward_{input,kernel}` 收到秩不符、`stride` 长度/符号不对、通道数不匹配的张量时越界 panic（native）或读越界内存 | 直接 `shape[0..rank+1]` 取维度，无任何前置校验，也非 `raise` 接口 | 新增 `ndarray/nn_backward_check.mbt::_check_conv_backward`（秩/空间维正数/卷积核 in_channel/batch/out_channel/stride），四个函数改 `raise` | `backward_check_wbtest.mbt` 13 条错误路径；变异 M20 |
| C2 | `max/avg_pool{2,3}d_backward` 按 `padding/kernel/stride` 重算输出形状后直接读 `output_grad`，形状不符即越界读 | 只重算形状不校验，非 `raise` 接口 | `_check_pool_backward` 要求 `output_grad` 逐维等于推断形状，并校验 kernel/stride 正数、输出尺寸为正 | `backward_check_wbtest.mbt`；变异 M21、M22 |
| C3 | `upsampling2d_backward` 对秩、`size`、梯度形状全无校验 | 直接 `shape[0..3]` 取维度 | 校验秩 4、`size` 长度 2 与正数、`output_grad` 等于 `[b, c*sc, r*sr, ch]` | `backward_check_wbtest.mbt`；`upsampling2d_backward basic` |
| C4 | `nn_backward_conv.mbt` 覆盖率恒为 79.5%，看起来像测试欠账 | `_apply_perm` / `_transpose_axis` 是旧转置卷积遗留，已无调用 | 删除死代码 | 覆盖率 70/70 = 100% |

证据：`ndarray/backward_check_wbtest.mbt`（3 项、13 条错误路径 + 正向对照）。错误断言已从「抛了 `InvalidArgument`」升级为「错误消息命中具体守卫」：M20 首轮存活就是因为它只断言类型，而越界读恰好也抛了同类错误。

### 0.3.7 已修复：algodiff 的 ReLU 数组梯度

| 编号 | 现象 | 根因 | 修复 | 回归 |
| --- | --- | --- | --- | --- |
| C5 | `algodiff.relu` 作用在数组原值上时，反向梯度全为 0（中心差分为 1），正向切向同样被清零 | 反向/正向闭包都调用 `is_positive(primal)`，而该函数只匹配 `F`，`Arr` 一律落到 `_ => false`，于是返回 `zero` | 新增 `relu_mask`：对标量返回 1/0、对数组用 `map_elem` 逐元素生成掩码，`df`/`dr` 统一为 `mul(切向, mask)` | `ad_coverage_test.mbt` 的 17 个一元算子差分（relu 列必挂）；变异 M23 |

证据：`algodiff/ad_coverage_test.mbt`（14 项）。差分断言是「相对 1e-4 逐元素对比」，ReLU 在 `0.7/1.1/1.6/2.2` 上的旧实现会给出 `fd 1.0 / ad 0`，不是靠手写常数而是靠有限差分自动暴露。

### 0.3.12 主动审计（不可达分支与死检查）

| 现象 | 结论 |
| --- | --- |
| `algodiff.shape` 的 `_ => raise "shape: not a valid node"` 永不执行 | `primal_` 递归到 `F`/`Arr` 才返回，`match` 的 `_` 恒不可达；改为按构造器递归（`DF`/`DR` 各下沉一层），`shape` / `arr_shape` 去掉 `raise`；新增反向节点 `shape` 用例 |
| `algodiff.copy_primal_` 的 `_ => primal(x)` 永不执行，且注释自承只剥一层、内部引用共享 | 改为按构造器递归剥离，返回值不再与输入数组共享引用；新增前向/反向节点 `copy_primal_` 用例（`algodiff/primal_edge_test.mbt`） |
| `ndarray.get` / `set` 在 `_check_index` 之后的 `idx < 0 || idx >= data.length()` 恒为假 | 0.3.11 引入逐维校验后遗留的死检查，删除；原有逐维越界用例仍覆盖 M31 |

### 0.3.11 已修复：累计扫描空操作与多维索引别名

| 编号 | 现象 | 根因 | 修复 | 回归 |
| --- | --- | --- | --- | --- |
| C10 | `ndarray.scani` / `ndarray.scan` 返回输入原值，累加扫描完全没发生（`scan(+, [1,2,3,4])` 得 `[1,2,3,4]`，应为 `[1,3,6,10]`） | 内层循环上界写成 `sz[ax] - stride`，而 `slice_size` 与 `calc_strides` 在轴上分量恒等，上界恒为 0；既有测试只断言 `data[0]`（未变化元素），掩盖了空操作 | 按「每条沿轴 lane 独立扫描」重写：lane 起点按 `ax_len * stride` 块铺开，每步 `data[cur] = f(j, data[idx], data[cur])`，`j` 为 1 基轴坐标；删除不再使用的私有 `slice_size` | `ndarray/scan_edge_test.mbt`（1-D / axis 0 / 末轴 / 3-D 中间轴 / 坐标参数 / 长度 1 轴，6 项）；变异 M30 |
| C11 | `ndarray.get` / `ndarray.set` 只比较扁平下标，`[0, 3, 0]` 在形状 `[2,3,4]` 上读到/写到另一个元素（静默别名） | 先 `flat_index` 再只校验 `0 <= idx < numel`，没有任何逐维校验；越界的某一维会被其他维的进位吸收 | 新增 `_check_index(shape, index)`，在扁平化之前逐维校验 `0 <= index[i] < shape[i]`，越界抛 `InvalidArgument("index out of bounds")` | `ndarray/access_edge_test.mbt` 的逐维越界用例（3-D `[0,3,0]`、`[0,0,5]`、`[2,0,0]`，1-D `[2]`）；变异 M31 |

### 0.3.11 主动审计（契约收紧与死代码）

| 现象 | 结论 |
| --- | --- |
| `algodiff.concatenate` 对全标量输入返回第一个值 | 既非拼接也无意义；改为抛 `InvalidArgument("concatenate: expects array inputs")`，单元素列表仍原样返回；变异 M32 |
| `algodiff.concatenate` 里的 `all_primal` 赋值后只被 `let _ =` 读取 | 死变量，删除 |
| `ndarray.creation` 的 `slice_size` 与 `calc_strides` 重复 | `scani` 重写后无调用者，删除（同时把该文件 10 行分母移出，真实覆盖率上升） |

### 0.3.10 已修复：网络图 API 的参数守卫与输出节点

| 编号 | 现象 | 根因 | 修复 | 回归 |
| --- | --- | --- | --- | --- |
| C8 | `neural.update_network(nn, us)` 传入的 `us` 短于拓扑长度时，`us[i]` 直接下标越界（native 即 panic）；长于拓扑时多余参数块被静默忽略 | 循环体假设调用方给足块数，无长度校验 | 前置 `us.length() != nn.topo.val.length()` 校验，抛 `InvalidArgument("update_network: expected N parameter blocks, got M")`；签名改为 `raise` | `neural/graph_wbtest.mbt` 的「validates block count」（过短/过长两路 + 正确长度正路）；变异 M28 |
| C9 | 公开的 `neural.get_outputs(nn)` 对任何构建好的网络都返回 `[]` | `Network.outputs` 只在 `make_network` 里初始化为空数组，全仓没有任何写入点；`run` 只在本地持有 sink | `run` 在算出 sink 后写入 `nn.outputs.val = [sink]`（`forward` / `backward` 均经 `run`） | `neural/graph_wbtest.mbt` 的「track entry and sink」（运行前空、运行后为 sink）；变异 M29 |

### 0.3.10 主动审计（删除不可达分支）

| 现象 | 结论 |
| --- | --- |
| `neural.run` 里 `match sink.output.val { None => raise }` 永不成立 | 循环对 `topo` 每个节点都写 `output`，sink 是其中之一；改为 `collect_output([sink])[0]`，复用已有的「无输出即 `InvalidArgument`」路径，`neural/graph.mbt` 达 129/129 = 100% |

### 0.3.9 已修复：矩阵整行/整列拷贝缺少索引守卫

| 编号 | 现象 | 根因 | 修复 | 回归 |
| --- | --- | --- | --- | --- |
| C7 | `ndarray.copy_row_to` / `copy_col_to` 收到越界 `ind` 时按 `ind * cols + j` 直接写缓冲，写到矩阵之外（native 越界 panic，语义上等同写坏缓冲） | 只校验向量长度，未校验目标行/列下标 | 按 `rows` / `cols` 校验 `0 <= ind < len`，越界抛 `InvalidArgument("copy_row_to: row index out of range")` / `copy_col_to: column index out of range` | `ndarray/extra_test.mbt`（越界 + 负索引）；变异 M27 |

### 0.3.9 主动审计（删除死分支）

| 现象 | 结论 |
| --- | --- |
| `linalg.qr` 的 `if v_norm_sqr == 0.0 { continue }` 永不成立 | `norm == 0.0` 已提前 `continue`，且 `alpha = ±norm` 使 Householder 向量非零；删除死分支并把不变量写成注释 |

### 0.3.8 已修复：直方图空数据的下标访问

| 编号 | 现象 | 根因 | 修复 | 回归 |
| --- | --- | --- | --- | --- |
| C6 | `stats.hist_sorted` / `stats.hist_weighted_sorted` 传入空 `x` 时先读 `x[0]` 决定初始箱位，空样本下是未检查的数组下标 | 初始箱位的计算依赖首元素，缺少空数据前置校验 | 前置 `InvalidArgument("hist_sorted: empty data")` / `InvalidArgument("hist_weighted_sorted: empty data")`，与其余直方图入口一致 | `stats/histogram_edge_wbtest.mbt`（7 项） |

证据：`stats/histogram_edge_wbtest.mbt` 同时固定了分箱语义——`bsearch` 的 `-1`（低于首边界）与末箱归属、均匀分箱上边界属于最后一箱、非均匀分箱上边界闭区间、排序直方图对低于/超过量程样本的处理、加权长度不匹配、`normalise` / `normalise_density` 的零总数与守恒（概率和 1、密度积分 1）。

### 0.3.8 主动审计（契约记录，未改实现）

| 现象 | 结论 |
| --- | --- |
| `compute.infer_shape` 对畸形输入返回 `None` 而非「最接近的合法形状」 | 设计如此：形状推断只做静态推理，不猜测；`None` 在图级让 `eval_graph` 明确抛 `InvalidArgument`，而不是产出错形状再静默算错 |
| `dot` 只支持 1D/2D 组合，秩 3 及以上返回 `None` | 与 `@ndarray.dot` 的实现范围一致；多维批量矩阵乘未实现，文档未宣称支持 |

### 0.3.7 主动审计（记录语义边界，未改动实现）

| 现象 | 结论 |
| --- | --- |
| 不同 tag 的两个 `DR` 求 `mul(a, b)`，只有标签较大的一侧收到梯度 | 设计如此：tag 编码嵌套深度，较浅的一侧被视为常量。测试改为显式断言「谁收梯度」，同 tag 的 `DR×DR` 才双向传播 |
| `(DR, DF)` 谁的 tag 大，结果就是哪一侧的模式；同 tag 直接抛 `InvalidArgument` | 设计如此，测试覆盖两个方向与冲突路径 |
| `sum` 默认 `axis = -1` 是**全归约**（`keep_dims` 只在显式轴下生效） | 与 `@ndarray.sum` 的 `-1` 语义一致；测试断言默认路径的梯度是全 1 |
| `hessian` 由 `jacobian(grad(f), x)` 拼成，输入必须是 2D 行向量（1D 输入会因 `jacobianTv` 形状校验抛错） | 文档已标注为实验性接口；测试按 2D 输入断言 `2I` |
| 广播场景下 `squeeze_broadcast` 只做「按目标形状求和收缩」，不做反向扩展 | 实测梯度形状本就等于结果形状（`mul(ones, a[2,1])` 广播成 `[2,2]`），扩展分支是死代码，本轮删除 |

## 0.3.13 主动审计（广播反向崩溃修复）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.13 覆盖率复算时逐条检查未覆盖行发现 |
| 现象 | 前向合法的广播，反向直接抛 `InvalidArgument("squeeze_broadcast: dimension mismatch")` |
| 最小复现 | `grad(fn(x) { sum_(add(ones([2, 2]), x)) }, pack_arr([1, 2]))` —— 前向返回 `[2, 2]` 全 3 的和，反向报错 |
| 根因 | `algodiff/ops_piso.mbt` 的私有 `squeeze_broadcast` 只会「按目标形状求和收缩」，一旦梯度秩大于操作数秩（广播增加了前导维）就当作维度不匹配抛错。0.3.7 的审计把这条路径判为「扩展分支是死代码」，但那只覆盖了「同秩、某轴为 1」的情形，漏掉了前导维扩展 |
| 修复 | 先 `while yshp.length() > dim { sum(y, axis=0, keep_dims=false) }` 消掉前导维；再从**末轴倒序**逐个收缩被拉伸的轴（`s[k] == 1 && yshp[k] != 1` 时 `sum(y, axis=k, keep_dims=true)`），倒序保证轴下标不因前一次收缩而错位，`keep_dims` 保证 `[2, 1]` 的梯度仍是 `[2, 1]` |
| 回归 | `algodiff/broadcast_bwd_test.mbt`（4 项）：`[2] → [2, 2]` 前导维、`[1, 3]` 拉伸轴、标量广播、广播减法符号；`algodiff/ad_coverage_test.mbt` 既有的 `[2, 1]` 用例继续锁定 `keep_dims` 语义 |
| 变异 | M36（前导维归约轴改成 1）、M38（收缩起点改成 0）首轮即被杀 |
| 状态 | 已修复，常绿 |

同批清理（未逃逸）：

| 现象 | 结论 |
| --- | --- |
| `relu_mask` 对 `DF`/`DR` 输入返回全零 | 原 `match primal_(x)` 的 `_` 分支不可达，嵌套节点被当未知类型。改为按构造器递归，前向/反向节点现在得到 primal 的真实子梯度；M37 锁定 |
| `compute/graph.invalidate` 的 `stack.pop()` 配 `None => ()` | 栈非空由 while 保证，`None` 恒不可达；改用 `stack.remove(len - 1)` |
| `concatenate` 前向分支对 `cp` 再 `match` | 两侧输入都是纯数组，`cp` 必为 `Arr`，分支是死代码；直接沿用最后一个前向操作数的 tag |

## 0.3.14 主动审计（非方阵 jacobian 方向错误）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.14 覆盖率排查时，发现 `algodiff/ad_coverage_test.mbt` 的 wide jacobian 断言里 `jd[2] = 3` 与 `x·w` 的行主序不符，顺藤查出实现方向错误 |
| 现象 | `jacobian(f, x)` 在输入维数与输出维数不相等时返回 J^T（形状 `[n, m]`），调用方按 `J[out][in]` 索引会整体错位；方阵时形状相同，错误被完全掩盖 |
| 最小复现 | `f(x) = x·w`，`x: [1,2]`、`w = [[1,2],[3,4],[5,6]]`（`w^T = [[1,3,5],[2,4,6]]`），期望 `[3,2]` 的 `[[1,2],[3,4],[5,6]]`；实测返回 `[2,3]` 的 `[[1,3,5],[2,4,6]]` |
| 根因 | `algodiff/api.mbt` 的 `jacobian_prime`：`m > n` 分支把 n 个 JVP（各自 `[1, m]`）直接 `concatenate(axis=0)`，得到 `[n, m]`；`m <= n` 分支把 m 个 JTV（各自 `[1, n]`）拼成 `[m, n]` 后又 `transpose` 成 `[n, m]`。两条路径都被写成“输出 J^T”，说明当初是按转置语义下的断言反向对齐的 |
| 修复 | `m > n` 改为 `transpose(concatenate(jvps, axis=0))`；`m <= n` 去掉 `transpose`，直接 `concatenate`。两分支统一返回 `[m, n]` 的 J，`jacobian_prime` 文档补「shape `[m, n]`（outputs × inputs），与 Owl 一致」 |
| 回归 | `algodiff/jacobian_shape_test.mbt`（3 项）：tall `[3,2]` 断言 `[1,4,2,5,3,6]`、wide `[1,2]` 断言 `[3,2]`、方阵非对称 `w^T = [[1,3],[2,4]]` 断言 J 为 `w^T` 且 `hessian` 仍 `2I`；`algodiff/ad_coverage_test.mbt` 的 wide 段改为 `shape == [3,2]`、`jd[1] = 4`、`jd[2] = 2`、`jd[5] = 6` |
| 变异 | M39（`m > n` 分支丢掉 `transpose`，退回 J^T）首轮即被杀 |
| 状态 | 已修复，常绿 |

同批清理（未逃逸）：

| 现象 | 结论 |
| --- | --- |
| `misc/countmin.mbt` 的 `cms_incr`/`cms_count` 各有一条 `if raw < 0 { raw + s.w }` | `_hash31` 末尾 `& _bigprime`（2^31 - 1）已保证非负，两条分支恒假；改为直接取模并加注释，该文件覆盖率达 35/35 |
| `ndarray` 的 `get_slice` 负索引/降序步长、`diag` 越界偏移、`trace` 的 tall/wide 形状长期无用例 | 补 `ndarray/branch_arms_test.mbt`（4 项），行为与预期一致，属测试缺口而非实现缺陷 |
| `stats` 的 `gamma`/`log_gamma` 负半轴反射、单样本方差、`kendall_tau` 长度守卫无用例 | 补 `stats/branch_arms_test.mbt`（4 项），常数用 Python `math.lgamma` 独立核对 |

## 0.3.15 主动审计（三处 panic 面收口）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.15 检查 `linalg`/`compute`/`ndarray` 剩余缺口时，沿“公开函数里有没有未校验的 `shape[k]`”逐条走查 |
| 现象 | `linsolve_lu(A, b)` 传入一维 `b` 时进程直接 `PanicError` 中止，不是抛错；`eval_node(Op::Row, [zeros([0, 2])])` 同样 panic |
| 最小复现 | `linsolve_lu(of_array([1,0,0,1],[2,2]), of_array([1,2],[2]))`；`eval_node(Op::Row, [zeros([0, 2])])` |
| 根因 | `linsolve_lu` 先校验 `b.shape[0] != n`（一维恰好通过），随后读 `b.shape[1]`；`Row` 的 `2 =>` 分支无条件取第 0 行，零行输入没有第 0 行。两者都把“形状先验”当作不变量，没有在入口挡住 |
| 修复 | `linsolve_lu` 前置 `b.shape.length() != 2` 抛 `InvalidArgument("linsolve_lu: b must be a 2-D matrix")`；`Row` 在 `shape[0] == 0` 时抛 `InvalidArgument("Row requires a non-empty input")`；`_infer_shape_row` 对零行输入返回 `[None]`，不再报不可能的 `[1, cols]` |
| 回归 | `linalg/linalg_edge_test.mbt` 的「linsolve_lu rejects a 1-D right-hand side」；`compute/eval_guard_wbtest.mbt` 的「eval Row rejects a 2-D input with zero rows」（含 `infer_shape` 两态断言） |
| 变异 | M40（去掉一维右端守卫）、M41（去掉零行守卫）、M42（形状推断改回恒报 `[1, cols]`）首轮即被杀 |
| 状态 | 已修复，常绿 |

同批处理（未逃逸）：

| 项 | 内容 |
| --- | --- |
| 来源 | 同上走查中发现 `row`/`rows` 直接用调用方给的索引算偏移 |
| 现象 | `@ndarray.row(a, -1)`、`rows(a, [0, 3])` 不校验，native 越界 panic，等价于读坏内存 |
| 修复 | 先校验秩为 2（`InvalidArgument`），再逐索引 `OutOfRange`；空索引列表保持合法，返回 `[0, cols]`。签名改为 `raise`，`pkg.generated.mbti` 同步 |
| 回归 | `ndarray/matrix_guard_test.mbt`（2 项）：负索引/越界/非 2-D 全部拒绝，正例逐元素核对，空选择保留列宽 |
| 变异 | M43（`row` 丢负索引守卫）、M44（`rows` 丢负索引守卫）首轮即被杀 |
| 附带 | `_lu_decompose` 的 `m` 参数从未被真正使用（按 `n*n` 分配、按 `m*n` 拷贝，`m > n` 会写穿缓冲区），随本版删除；四个调用方均只传 `n` |

## 0.3.16 主动审计（svd 零奇异值列与秩守卫）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.16 检查 `linalg` 剩余缺口时读 `_svd_core`，发现归一化只对 `sigma > 0` 生效，与其文档的「U 列正交」矛盾 |
| 现象 | 全零矩阵 / 秩亏矩阵的 `svd` 返回的 `U` 里零奇异值列为零向量，`UᵀU` 对角线出现 0；用 `U` 的列做投影或求零空间会得到零基 |
| 最小复现 | `let (u, s, v) = svd(zeros([3, 2]))`，则 `u` 的第 0、1 列全为 0，而 `s = [0, 0]` |
| 根因 | `linalg/svd.mbt`：`for j in 0..<n { if s[j] > 0.0 { ... normalize ... } }`，零奇异值列没有进入任何补齐逻辑；文档却承诺 U 列正交 |
| 修复 | 对每个 `s[j] == 0` 的列，从标准基 `e_0..e_{m-1}` 里逐个候选做两遍 Gram–Schmidt（对除本列外的所有 U 列投影），取第一个残差范数 > 0.5 的候选归一化写入。零奇异值对 `A = U·diag(S)·Vᵀ` 无贡献，重建不变 |
| 回归 | `linalg/svd_test.mbt`：「all-zero matrix yields zero singular values and orthonormal factors」（含重建全零）、「rank-deficient matrix keeps U column-orthonormal」（`[[1,1],[1,1]]`，`S = [2, 0]`，重建全 1）、「single row and single column degenerate shapes」 |
| 变异 | M49（不做补齐）首轮被杀；M50 第一版（去掉 `/ nrm`）是等价变异，改「跳过投影」后才被杀 |
| 状态 | 已修复，常绿 |

同批收口（未逃逸）：

| 现象 | 结论 |
| --- | --- |
| `is_triu` / `is_tril` / `is_diag` / `is_symmetric` 传一维向量直接读 `shape[1]` panic | 非 2-D 返回 `false`；向量既非三角也非对角，签名不变 |
| `linalg.trace` / `ndarray.trace` 传一维向量 panic | 改 `raise InvalidArgument("trace: input must be 2-D")`，`compute` 的 `Trace` 节点本就先 `_require_rank` |
| `ndarray.diag` 传一维向量 panic | 改 `raise InvalidArgument("diag: input must be 2-D")`，与 `get`/`set`、`row`/`rows` 守卫统一 |

## 0.3.17 主动审计（of_rows/of_cols 的行长契约）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.17 走查 `ndarray/matrix.mbt` 剩余缺口时，看到 `of_rows` 用 `arrs[0].shape[0]` 当列宽 |
| 现象 | 传入的「行」不是一维时，`shape[0]` 与数据长度不一致：`of_rows([of_array([1,2],[1,2]), of_array([3],[1])])` 返回 `[2, 1]`，第二个元素被静默丢弃；长度不齐时 `of_cols` 读穿短缓冲区 panic |
| 最小复现 | 上面两行；探针在 `linalg/probe_test.mbt`（临时文件，已删）里跑出 `of_rows ragged: [2, 1]` 与 `of_cols` 的 `PanicError` |
| 根因 | `ndarray/matrix.mbt` 的 `of_rows`/`of_cols` 把「元素个数」与「元素长度」混用：列宽取 `shape[0]` 而不是数据长度，且没有校验每个元素一维、等长 |
| 修复 | 两者统一要求元素一维且长度一致，否则 `InvalidArgument`；空列表返回 `[0, 0]`；签名改 `raise`，`pkg.generated.mbti` 同步 |
| 回归 | `ndarray/matrix_guard_test.mbt` 的「of_rows and of_cols require 1-D rows of equal length」：等长正例逐元素核对、空列表、行长不齐、首个元素二维、后续元素二维五类输入 |
| 变异 | M51–M54（首元素/后续元素的秩守卫）全部 KILLED；M51/M54 首跑 SURVIVED，因为用例只把二维元素放在第二个位置，补单元素用例后才杀掉 |
| 状态 | 已修复，常绿 |

同批锁定（行为正确、此前无用例）：

| 项 | 内容 |
| --- | --- |
| 0×0 矩阵 | `det = 1`（空乘积）、`logdet = 0`、`rank = 0`、`trace = 0`、`lu`/`inv`/`chol`/`qr` 均 `[0, 0]`、`linsolve_lu(0×0, 0×1) = [0, 1]` |
| 回归 | `linalg/linalg_edge_test.mbt` 的「0x0 matrices follow the empty-product convention instead of panicking」逐条断言，避免后续重构把空输入“优化”成抛错或 panic |

## 0.3.18 主动审计（draw 的切片 spec 误用与 one_hot 静默丢标签）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.18 核查 `compute` 的 `Draw` 分支时，看到 eval 里写着「`@ndarray.draw` 把索引列表当切片范围用」的绕行注释——绕行本身是缺陷的证词 |
| 现象 | `@ndarray.draw(x, 2, axis=0)` 的返回形状与 `count` 无关：抽到 `[0, 2]` 时被 `get_slice` 读成范围 `0..2`，返回 3 行；返回的 `indices` 与真正拷贝的块不对应，重复与顺序都可能失真 |
| 最小复现 | `ndarray/probe_test.mbt`（临时，已删）打印 `draw(x, 3, axis=0).shape`；修前探针直接抛出 `InvalidArgument`（范围展开后长度/数据不一致），修后为 `[3, 2]` |
| 根因 | `get_slice` 的每维 spec 语义是 `[start]` 单点 / `[start; stop]` 范围 / `[start; stop; step]` 步长范围；`draw` 把「索引列表」整段塞进 spec，二者语义不同 |
| 修复 | 按 `outer × count × inner`（`inner = prod(dims[axis+1..])`）块直接 gather；新增 `count < 0` 守卫、`count == 0` 返回轴长 0；`compute` 的 `Draw` 删除单抽循环，直接调用一次 |
| 回归 | `ndarray/draw_test.mbt` 4 项（轴 0 行随索引、轴 1 列、三维中间轴、空/超采样与负 count）；`compute/draw_parity_wbtest.mbt` 2 项（整行/整列拷贝不变量） |
| 变异 | M55（输出轴长）、M56（外层步长）、M60（零 count 守卫）全部 KILLED |
| 状态 | 已修复，常绿 |

| 项 | 内容 |
| --- | --- |
| 现象 | `@ndarray.one_hot(3, [3.0])` 不报错，返回全零行；负索引同样静默 |
| 根因 | 越界分支只做 `if idx >= 0 && idx < depth { 写入 }`，没有 else 抛错；文档写的是「输入为整型索引」，未声明越界行为 |
| 修复 | 越界抛 `InvalidArgument`；补「输入必须 1-D」「`depth >= 0`」守卫；签名改 `raise`，`pkg.generated.mbti` 同步；`compute` 的 `_one_hot` 重复校验删除 |
| 回归 | `ndarray/one_hot_test.mbt` 2 项（高/负索引、二维输入、负 depth、空输入 `[0]`）；`compute` 既有的三条守卫断言继续通过（现由 ndarray 抛出） |
| 变异 | M57（高索引守卫）、M58（秩守卫）、M59（负 depth 守卫）全部 KILLED |
| 状态 | 已修复，常绿 |

同批收口：

| 项 | 内容 |
| --- | --- |
| `compute/eval.mbt` | `Draw` 不再循环 `count` 次单抽再 `concatenate`；`_one_hot` 整个删除（13 个覆盖单元），`eval.mbt` 保持 375/375 = 100% |
| 语义对齐 | `Op::Draw` / `Op::OneHot` 与 `@ndarray` 现在只有一层调用，形状推断 oracle（`shape_oracle_wbtest.mbt`）继续覆盖两轴 Draw 与 OneHot |

## 0.3.19 主动审计（切片 spec 的边界与零长维度）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.19 继续核对 `ndarray` 的公开入口，怀疑 `get_slice` 的 spec 展开没有做维度校验 |
| 现象 | `get_slice([[0, 5]], of_array([1, 2, 3], [3]))` 生成 `0..5` 的索引，读越界，native 抛 `PanicError` 直接中止进程；`[[5]]`、`[[-9]]`、`[[-9, 1]]`、`[[0, 2, -1]]`（步长走负）同样 |
| 最小复现 | `ndarray/probe_test.mbt`（临时，已删）逐个 case 打印；修前进程在第一个 case 处 abort |
| 根因 | `_enumerate_slice_def` 只归一化负索引，不与 `dim` 比较；`_expand_slice_indices` 也不检查 spec 数量 |
| 修复 | `start` 校验 + 生成索引逐个校验，统一抛 `InvalidArgument`；spec 数量 > 秩抛错；`numel == 0` 时 `get_slice` 返回空数组、`set_slice` 返回原数组；`set_slice` 共用展开逻辑，自动受保护 |
| 回归 | `ndarray/slice_guard_test.mbt` 4 项（6 组越界 spec 对 get/set 双查、spec 过多、零长维度两种形状、合法切片不回归） |
| 变异 | M61–M66 全部 KILLED；M63 第一版瞄准被逐索引检查覆盖的 `stop` 守卫，属于等价变异（SURVIVED），改为「负 stop 归一化」后一次杀掉——与 0.3.16 的 M50 同一类教训 |
| 状态 | 已修复，常绿 |

同批收口：

| 项 | 内容 |
| --- | --- |
| 冗余守卫 | 删除 `stop` 的独立越界检查（与逐索引检查同语义），减少一条无观测差异的分支 |
| 零长维度 | `[0, 3]` / `[3, 0]` 的切片与 `set_slice` 改为 O(1) 短路，不再进入拷贝循环 |

## 0.3.20 主动审计（linalg 矩阵入口的秩守卫）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.20 把「公开函数第一行读 `shape[1]`」的检查推到 `linalg`，一次性列出八个入口 |
| 现象 | `det([1,2,3])`、`lu`、`logdet`、`inv`、`linsolve_lu`、`chol`、`qr`、`rank` 全部 `PanicError`；`chol([2,2,2])` 不 panic，但返回只由前 4 个元素拼出的错误结果 |
| 最小复现 | `linalg/probe_test.mbt`（临时，已删）逐个打印，修前第一个 `det` 就 abort |
| 根因 | 八个入口直接 `a.shape[1]`，未先确认秩为 2；方阵检查只比较 `shape[0]` 与 `shape[1]`，三维同形时通过 |
| 修复 | 新增私有 `_require_2d(op, a)`，八个入口首行调用；错误消息带入口名便于定位 |
| 回归 | `linalg/rank_guard_test.mbt` 2 项（八个入口 × 一维/三维全抛错；二维路径的 `det`/`inv`/`chol`/`qr`/`rank` 数值不回归） |
| 变异 | M67–M73（七处守卫逐个删除）全部 KILLED；`rank` 的守卫与 `qr` 同语义，属等价变异，不设点 |
| 状态 | 已修复，常绿 |

## 0.3.21 主动审计（copy_row_to/copy_col_to 的秩契约）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.21 把 0.3.20 的扫码范围从 `linalg` 扩到 `ndarray/extra.mbt` 的矩阵拷贝函数 |
| 现象 | `copy_row_to(v, zeros([3]), 0)` 直接 `PanicError`；`copy_row_to(of_array([1,2,3],[1,3]), zeros([3,3]), 0)` 不报错并写入——`vec` 只校验 `data.length()` |
| 最小复现 | `ndarray/probe_test.mbt`（临时，已删）打印两函数的 1-D `mat` 行为，修前第一个即 abort |
| 根因 | `mat.shape[1]` 未先确认秩；`vec` 用 `numel` 代替「一维且长度一致」 |
| 修复 | 两个函数均要求 `mat` 二维、`vec` 一维，否则 `InvalidArgument` |
| 回归 | `ndarray/copy_guard_test.mbt`（一维/三维 `mat`、二维 `vec` 全抛错；合法写行/写列逐元素核对） |
| 变异 | M74–M77 全部 KILLED |
| 状态 | 已修复，常绿 |


## 0.3.22 主动审计（to_rows/to_cols 的秩契约与零长形状）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.22 把 0.3.21 的扫码范围从矩阵拷贝扩到矩阵视图拆分 `to_rows` / `to_cols` |
| 现象 | `to_rows(of_array([1,2,3],[3]))` 直接 `PanicError`；`to_rows(zeros([2,2,2]))` 不报错，返回 2 个长度 2 的行向量，第三维被静默丢弃 |
| 最小复现 | `ndarray/probe_test.mbt`（临时，已删）先打一维调用，修前第一个即 abort |
| 根因 | 两个函数首行读 `shape[1]` / `shape[0]`，未确认秩为 2；`to_*` 系列此前只有 `of_*` 侧有校验 |
| 修复 | 两者首行加 `if x.shape.length() != 2 { raise InvalidArgument(...) }`，签名带 `raise`，`pkg.generated.mbti` 同步 |
| 回归 | `ndarray/matrix_guard_test.mbt` 新增 1 项（一维/三维抛错、round-trip 逐元素还原、`[0,0]`/`[0,3]`/`[3,0]` 零长形状） |
| 变异 | M78–M79 全部 KILLED |
| 状态 | 已修复，常绿 |

## 0.3.23 主动审计（of_array/of_arrays 的源长度契约）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.23 把「取 `shape[k]` / 按形状读源」的自检扩到 ndarray 的创建函数 |
| 现象 | `of_array([1.0,2.0],[3])` → `PanicError` 进程 abort；`of_array([1.0,2.0,3.0,4.0],[3])` 静默丢第 4 个元素；`of_arrays([[1.0,2.0],[3.0]])` → `PanicError`；`of_arrays([[1.0],[2.0,3.0]])` 静默截断 |
| 最小复现 | `ndarray/probe_test.mbt`（临时，已删）两个用例分别触发 abort |
| 根因 | 创建函数把「调用者给的形状」当作源数据长度的权威来源，从不校验 `arr.length()` / 行长度 |
| 修复 | `of_array` 要求精确等长，`of_arrays` 逐行比对首行长度；均抛 `InvalidArgument`，签名带 `raise` |
| 回归 | `ndarray/creation_guard_test.mbt`（2 项，短源/长源/参差行/零元素形状） |
| 变异 | M80–M81 全部 KILLED |
| 状态 | 已修复，常绿 |

## 0.3.24 主动审计（scani/scan 的轴契约）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.24 把「索引前先校验维度」的自检从矩阵视图扩到迭代/累积函数 |
| 现象 | `scani(f, zeros([2,2]), axis=2)` → `PanicError` 进程 abort；`axis=-2` 不报错但扫描的是最后一维（按行意图被当成按列） |
| 最小复现 | `ndarray/probe_test.mbt`（临时，已删）单个用例触发 abort |
| 根因 | 只写了 `if axis < 0 { n - 1 }`，既没有上界检查，也把任意负数轴折叠成末维 |
| 修复 | `ax = if axis < 0 { n + axis } else { axis }`，`n > 0` 时校验 `0 <= ax < n`；签名带 `raise` |
| 回归 | `ndarray/scan_axis_guard_test.mbt`（3 项：越界轴、负轴等价与显式值、零长轴与 rank-0） |
| 变异 | M82–M83 全部 KILLED |
| 状态 | 已修复，常绿 |

## 0.3.25 主动审计（kendall_tau 的样本等长契约）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.25 把「成对/按形状读样本前先校验长度」的自检从 ndarray 创建扩到 stats 的成对统计量 |
| 现象 | `kendall_tau([1.0,2.0,3.0],[1.0])` → `PanicError` 进程 abort；`kendall_tau([1.0],[1.0,2.0,3.0])` 不报错，返回只基于首元素的 τ |
| 最小复现 | `stats/probe_test.mbt`（临时，已删）单个用例触发 abort |
| 根因 | 循环边界取自 `x0.length()`，`x1` 直接下标读取，既无等长检查也无长度 guard |
| 修复 | 函数开头校验 `x0.length() == x1.length()`，错误消息带两个长度 |
| 回归 | `stats/kendall_guard_test.mbt`（2 项：三种不等长组合、等长数值含 tie） |
| 变异 | M84 KILLED |
| 状态 | 已修复，常绿 |
**模式归纳**：0.3.15–0.3.25 的缺陷都属于同一族：**在按下标/形状访问之前不校验维度、长度或轴号**。具体形态包括取 `shape[k]` 前不校验秩、按形状读源前不校验长度、拿轴号直接索引维度、成对统计量不校验两个样本等长。新增公开 API 的第一行应当是守卫，而不是循环。。新增公开 API 时先写 `_require_*` 守卫，再写算法，已成为本仓库的固定自检项。

## 0.3.27 主动审计（gamma 符号 / ReLU6 饱和 / diag 列钳位 / 广播缺形状）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `maths/gamma.mbt` reflection 符号 | `sgn = +1` 分支零覆盖，符号写反不会被发现 | `x ∈ (−2,−1)`、`(−4,−3)` 等奇 n 区间 | 补 `Γ(−1.5)=4/3·√π`、`Γ(−2.5)=−8/15·√π`、`Γ(−3.5)=16/105·√π` + 递推自洽；M85 |
| 2 | `neural/neuron.mbt` `_min_scalar` | 上钳位分支零覆盖，ReLU6/HardSigmoid 饱和区未验 | 输入 > 上限（如 10.0） | 补 `relu6(10)=6`、`hard_sigmoid(±10)`；M86 |
| 3 | `ndarray/matrix.mbt` `diag` 负偏移 | 高矩阵走 `else { cols }` 分支未验，若退化为 `rows + kv` 会越界 | 行数 > 列数且 `k < 0` | 补 5×2 的 k=-1/-3；M87 |
| 4 | `stats/order.mbt` 降序比较器 | 相等元素走 `else { 0 }` 未验 | 降序输入含重复值 | 补重复值降序 + 与升序镜像断言 |
| 5 | `compute/shape.mbt` 广播形状推断 | 输入「无 shape 槽位」的两侧兜底未验，越界读 `[0]` 无法被发现 | `input_shapes[i].length() == 0` | 补 `[[], [Some]]`、`[[Some], []]`、`[[], []]` 三组 wbtest |
| 6 | `ndarray/nn_pool.mbt` avg_pool `cnt == 0` | 非缺陷：SAME padding 下几何上不可达 | 仅放开 Valid/显式 padding 时可能 | 改判 `defensive_unreachable`，写不可达证明与再判条件 |

本轮的归纳：**「覆盖率差 1 个单元」不等于「漏了一个 case」，也不等于「有缺陷」**。这 6 个缺口里 4 个是未验的分支（其中 2 个一旦写反就是真错误），1 个是未验的错误兜底，1 个是不可达防御。下钻手段是 `-f html` 报告里的 `is-miss` span，而不是 `caret` 的「无未覆盖行」。

## 0.3.28 主动审计（轴契约：log_sum_exp / softmax / sum_slices）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `ndarray/real_ops.mbt` `log_sum_exp` | 显式负轴被当成「整数组归约」，默认参数即 `-1`，故默认就是全局 | 任何多维输入 + `axis<0` | 改 `axis~ : Int32? = None`，`Some` 走归一化与校验；调用点同步 |
| 2 | `ndarray/real_ops.mbt` `softmax` | 任意负轴折成最后一维，`-2` 与 `-1` 等价且数值合法 | 二维 + `axis=-2`，或 `axis>=rank` | 统一 `_normalize_axis`；补「列和为 1」断言 |
| 3 | `ndarray/real_ops.mbt` `sum_slices` | 轴号直接索引 `shape` → native `PanicError`；负轴结果与形状不自洽 | `axis==rank`、`axis=-1` | 归一化 + 校验；文档改为「折叠前导维」 |
| 4 | `ndarray/real_ops.mbt` `sum_slices` | `num_rows == 0` 时 Int 除零中止 | `zeros([0,3])`、`axis=0` | 返回全 0 的空和结果 |

本轮的归纳：**同一个缺陷族会在不同模块以不同写法复现**。0.3.24 修的是「`if axis < 0 { n - 1 }`」，本轮三处是「`if axis < 0 { rank - 1 }`」「`if axis < 0 { 全局 }`」「轴号直接索引 shape」。修单点不够，要修到「归一化只有一个实现」为止。

## 0.3.29 主动审计（归约轴契约：sum/min/max 与 algodiff.sum）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `ndarray/reduction.mbt` `sum` | 任何负轴都被当成整数组归约，默认参数正是 `-1`，故「显式最后一维」与「不传轴」等价 | 多维 + `axis<0` | 改 `axis~ : Int32? = None`，`Some` 走 `_normalize_axis` |
| 2 | `ndarray/reduction.mbt` `min` | 同上，且默认 `-1` 使 `min(a, axis=-1)` 返回全局最小值 | 多维 + `axis<0` | 同上 |
| 3 | `ndarray/reduction.mbt` `max` | 同上 | 多维 + `axis<0` | 同上 |
| 4 | `algodiff/ops_arr.mbt` `sum` | 前向沿用 ndarray 的旧语义，adjoint 用 `captured_axis < 0` 判断全局，负轴时 `reps[ax]` 索引为负 | 反向 + 负轴 | 改 `Int32?` + `axis_index` 归一化，删掉不可达兜底 |
| 5 | `compute/eval.mbt` | `Op::Sum/Min/Max` 的负轴若被当成真轴，求值形状与 `infer_shape` 分叉 | `Op::*(*, -1)` | 新增 `_op_axis`，边界处翻译为 `None` 并补 wbtest |

本轮的归纳：**「负号」承担两种语义是这类缺陷的共同根源**——「没传」和「从后往前数」。上一轮用 `Int32?` 修掉了 `log_sum_exp`，本轮把同一模块的 `sum/min/max` 全部收口。类型一旦能区分两种意图，编译器会替你找出所有调用点，比写文档提醒可靠。

## 0.3.30 主动审计（形状轴契约：squeeze / expand / concatenate / stack）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `ndarray/shape_ops.mbt` `squeeze` | 负轴永不命中，`axis=[-1]` 静默不删任何维 | 任意负轴 | 统一 `_normalize_axis` |
| 2 | `ndarray/shape_ops.mbt` `squeeze` | 越界轴静默 no-op，调用方以为已处理 | `axis=[rank]` / `[rank+…]` | 归一化后越界抛 `InvalidArgument` |
| 3 | `ndarray/shape_ops.mbt` `squeeze` | 删掉长度不为 1 的维，形状与数据长度不再自洽 | `axis` 指向长度 >1 的维 | 显式拒绝并报出轴号与长度 |
| 4 | `ndarray/shape_ops.mbt` `expand` | 位置参数 `d` 从未使用，永远插在头或尾 | 任意 `d != 0` 且 `hi=false` | `d` 作为插入位置，支持负值，`hi` 保留简写语义 |
| 5 | `ndarray/shape_ops.mbt` `concatenate` | 拒绝负轴，与 stack/sum/softmax 不一致 | `axis<0` | 统一归一化 |
| 6 | `ndarray/shape_ops.mbt` `concatenate` / `stack` | 零长输入越界读空缓冲 → native `PanicError` | `zeros([0,n])` 参与拼接/堆叠 | 零长输入只做形状校验与偏移累加 |

本轮的归纳：**「轴」在形状函数里被当成四种不同的东西**——下标（squeeze）、禁止项（concatenate）、需自行换算的偏移（stack）、装饰性参数（expand）。归约侧已经收敛到单一归一化实现，形状侧这一轮补齐；剩下的 `transpose` 已有完整校验，`tile/repeat` 是重复次数不是轴，因此该族暂时收口。

## 0.3.31 主动审计（softmax 签名对齐 + algodiff 轴传递）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `algodiff/ops_arr2.mbt` `concatenate` | adjoint 用构造期原始轴取 `shape[axis]`，`-1` 越界 → native `PanicError`，`try` 接不住 | 反向 + `axis<0` | 构造期 `@ndarray.axis_index` 归一化后再切分 |
| 2 | `algodiff/ops_arr2.mbt` `concatenate` | 按首元素分派：常量在前时走 `Arr` 分支，返回普通数组，计算图静默消失（梯度恒 0，不报错） | `concatenate([Arr, DR])` | 扫描 `has_dr` / `has_df` 后分派（DR 优先） |
| 3 | `algodiff/ops_arr2.mbt` `concatenate` | DF 分支遇常量直接抛 `mixed types`，前向混合输入不可用 | `concatenate([Arr, DF])` | 常量补 `zeros` 切向后并入 |
| 4 | `algodiff/ops_arr2.mbt` `transpose` | 无法表达轴置换，只有「反转所有轴」；adjoint 与正向同轴，方向错误无从暴露 | 任意非自逆置换 | 新增 `axis~`，adjoint 用逆置换 `inv[perm[i]] = i` |
| 5 | `ndarray/extra.mbt` `split` | 拒绝负轴，与 `concatenate` / `stack` 不一致，负轴拼接的结果无法拆回 | `axis<0` | 统一 `_normalize_axis`，补 `-rank` 越界拒绝 |
| 6 | `ndarray/real_ops.mbt` `softmax` | 标量输入抛 `InvalidArgument`，而 `log_sum_exp` 正常 | `softmax(create([], x))` | rank-0 早返回 `{shape: [], data: [1.0]}` |

本轮的归纳：**「首元素代表全体」是这个库最常见的分派错误**——0.3.29 的 `Op` 轴语义、0.3.30 的 `concatenate` 零长守卫，到本轮的 `algodiff.concatenate`，都是拿一个样本推断整体。分派应基于「整组输入的性质」，而不是「第一个输入的形状」。另一半是**轴在跨层传递时被当成整数搬运**：`ndarray` 侧归一化后，`algodiff` 侧仍持有原始轴，于是同一语义在两层各自解释一次。修法是把归一化绑到「拿到真实形状的第一现场」。
## 0.3.32 主动审计（零长维度：tile/repeat 的 reps 与拷贝循环）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `ndarray/shape_ops.mbt` `repeat` | `out_idx[i] / reps[i]` 整数除零，native `0xc0000094`，进程直接消失 | `reps[i] == 0` | 输出元素数为 0 时提前返回空结果 |
| 2 | `ndarray/shape_ops.mbt` `tile` | `% x.shape[i]` 除零 + `data[0]` 越过空缓冲区 | `reps[i] == 0` 或源维为 0 | 同上 |
| 3 | `ndarray/shape_ops.mbt` `tile` / `repeat` | 负 reps 让 `_numel_shape` 返回负数并传给 `FixedArray::make` | `reps[i] < 0` | 按轴校验 `reps >= 0`，错误信息带轴号 |
| 4 | `ndarray/shape_ops.mbt` `transpose` | 通用路径（≥3 维）空数组写 `data[0]` → `PanicError`；2 维快路径无事 | 任一维为 0 且秩 ≥ 3 | 元素数为 0 时直接返回新形状与空缓冲 |
| 5 | `ndarray/extra.mbt` `pad` | 空源仍进拷贝循环，读 `x.data[0]` → `PanicError` | `x` 元素数为 0（输出可能非空） | 空源直接返回全填充值结果 |
| 6 | `ndarray/core.mbt` `get_broadcasted_dims` | `0 vs 1` 用「取较大值」得 1，形状算错并随后读空缓冲区 | `zeros([0,3]) + zeros([3])` | 改为标准规则：一方为 1 取另一方 |

本轮的归纳：**「循环体至少执行一次」是这个库最持久的假设**——0.3.19 修切片、0.3.30 修 concatenate/stack、本轮修 transpose/pad/tile/repeat，每次都是同一句 `while !should_stop { ...; next_index(...) }`。`next_index` 只在索引走完时才返回 false，所以「先执行、后判断」的结构在零长形状上必然越界；正确的守卫位置是「进入循环前按元素数判断」，而不是循环内部。另外广播那条提醒：**形状规则错会伪装成崩溃**，只看 panic 堆栈容易在拷贝循环里补一个 if 就算修完，实际 `[1,3]` 本身就是错的答案。

## 0.3.33 主动审计（零长轴归约：切片数除零与极值语义）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `ndarray/core.mbt` `reduce_params` | `_numel_shape(shape) / (shape[axis] * slice_size)` 分母为 0，native `0xc0000094`，进程直接消失 | `shape[axis] == 0`，例如 `sum(zeros([0,3]), axis=0)` | 零长轴按 `(m, n) = (0, 0)` 短路，不进入折叠循环 |
| 2 | `ndarray/reduction.mbt` `min` | 零长轴上一次折叠都不发生，静默返回 `max_float` 组成的数组 | `min(zeros([0,3]), axis=0)` | 零长轴抛 `InvalidArgument`（NumPy 亦无 identity） |
| 3 | `ndarray/reduction.mbt` `max` | 同上，返回 `min_float` | `max(zeros([0,3]), axis=0)` | 同上 |

本轮的归纳：**修完「循环先执行一次」之后，下一个掩体是「除法写法」**——切片数、步长、平均这类派生量都写成一行除法，分母来自用户形状，零长轴一出现就变成原生除零。这类分母在进入除法前必须按维度显式判零，而不是依赖「正常情况下不会为 0」。另一半是**折叠类算子的初值语义**：`sum` 的初值 0 是幺元，零长输入的答案天然正确；`min`/`max` 拿 ±`max_float` 当哨兵，零长输入就得到一个形状正确、数值荒谬的结果——**有初值的归约必须区分「幺元」与「哨兵」**，哨兵型归约在空集合上只能报错。

## 0.3.34 主动审计（剩余 13 个覆盖单元：2 个真缺陷、7 个死分支、4 个已证明不可达）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `algodiff/api.mbt` `jacobian_prime` | docstring 承诺 1-D 输入可用，实际构造 `[1,1]` 基向量后在 `jacobianv` 报 dimension mismatch，错误指向错误的层 | 输入 rank < 2 | rank < 2 直接抛 `InvalidArgument`，提示 `reshape([1,n])` |
| 2 | `algodiff/ops_arr.mbt` `sum_` adjoint | `F(_) => F(1.0)` / `_ => F(1.0)` 通配臂按构造不可达（DR 的 primal 必为数组） | 不变量破损时才会命中 | 改用 `unpack_arr`，不变量只在一处声明 |
| 3 | `algodiff/ops_arr.mbt` `sum(axis)` adjoint | 同上，另有 `ca.val` 的 `_ => raise` 兜底 | 同上 | 同上 |
| 4 | `linalg/linalg.mbt` `is_triu` | 高矩阵走 `else { n }`，夹具清一色方阵/宽阵，该侧从未执行 | `i >= n` 且元非零 | 补 `[3,2]` 用例 |
| 5 | `linalg/linalg.mbt` `trace` | `min(m,n)` 的 `m >= n` 侧未覆盖 | 方阵/高矩阵 | 补方/高/宽三朝向 |
| 6 | `linalg/linalg.mbt` `rank` | 默认容差里 `max(m,n)` 的 `n >= m` 侧未覆盖 | 方阵/宽矩阵 | 补三朝向 |
| 7 | `ndarray/nn_pool.mbt` ×2 / `nn_backward_pool.mbt` ×2 | `cnt == 0` 防御分支 | Same padding 下不可达（证明见台账） | 保留防御，台账记录证明与放宽条件 |

本轮的归纳：**覆盖率缺口的价值不在数字，而在分类**。13 个单元里真正是缺陷的只有 2 个（一条从未成立的文档承诺），7 个是可以用结构消除的死分支，4 个是数学上不可达但必须保留的防御。把「补测试」「删死码」「写证明」混在一起做，会让覆盖率变成刷分；分开做，缺口台账才是一份可复核的证据。

## 0.3.35 主动审计（hessian：一条自我否认的注释背后的两个静默错误）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `algodiff/api.mbt` `hessian` | `sum((concat(x,x))^2)` 返回零 Hessian，真值 `diag(4,4)`；`(sum(x,axis=0))^2` 返回 `0`，真值 `2J` | 二阶项经过 `concatenate` 或带轴 `sum` 的体 | 改为解析梯度中心差分（`h=1e-5·(1+|x|)`），误差 `O(h^2)`≈1e-9 |
| 2 | `algodiff/ops_arr2.mbt` `concatenate` 伴随 | 取 `primal_()` 剥到裸数组后 `split`，嵌套时把节点 primal 变常量，二阶项断在此处 | 反向套反向（hessian） | 记录为重构项：余切须保持 AD 节点（`mul(ca.val, mask)`） |
| 3 | `algodiff/ops_arr.mbt` `sum(axis)` 伴随 | `repeat(unpack_arr(primal_(ca.val)))` 重建常量，同上 | 同上 | 记录为重构项：`reshape + 广播 mul` 代替 `repeat` |
| 4 | `algodiff/api.mbt` `hessian` | 只接受 `[1,n]` 行向量，1-D 点抛 `jacobian_prime: expects [1, n] / [1, m] inputs` | 优化循环传入 `[n]` 点 | 接受 `[n]` 与 `[1,n]`，统一返回 `[n,n]` |
| 5 | `algodiff/jacobian_shape_test.mbt` | 用 `1e-12` 容差断言 hessian，与新方法的 `O(h^2)` 精度不匹配 | 方法变更后 | 容差放宽到 `1e-9` 并注明原因 |

本轮的归纳：**"unreliable by design" 不是文档问题，是缺陷没被测出来的伪装**。把注释里的
"可能不准"翻译成"对哪些体不准、差多少"，答案就变成了两个具体的断言；而一旦有了参照物，
"换个更准的实现"和"把注释写得更委婉"之间的取舍也就有了数据支撑。

## 0.3.35 文档审计（数字漂移：徽章与正文各说各话）

| # | 位置 | 症状 | 触发条件 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | `README.md` 徽章 | 覆盖率徽章写 99.8%，正文与 assessment 是 99.9% | 上一轮只改了正文，没改 shields 徽章 | 徽章回写 99.9%，并新增断言 A7 直接比对徽章 |
| 2 | `README.md` 徽章 | 变异徽章写 125/125，实际 129/129 | 新增 M126–M129 后未同步 | 回写 129/129；A7 用 `mutation_test.mjs` 的变异点计数对账 |
| 3 | `README.md` 规模 / 测试段 | 「101 文件 24,778 行 / 650 测试」为多版前口径 | 测试与源码增长后无人回写 | 回写实测：163 文件 32,001 行、库代码 71 文件 15,055 行、888 测试 |
| 4 | `docs/control-loop.md` | 测试地板仍写 `≥ 829`、变异写 `84/84`、覆盖写 99.6% | 数字散落在正文而非单一真相源 | 回写 888 / 129-129 / 99.9%（5690 分母） |
| 5 | `CONTRIBUTING.md`、`hackathon2026_owl_mbt_proposal.md` | 561 / 582 测试为历史口径 | 同上 | 回写 888 |
| 6 | `algodiff/README.md` | 分文件覆盖率写 93–99%，实测已 100% | 覆盖率提升后未回写 | 改为 953/953 = 100%，并列出主要文件分母 |
| 7 | `docs/index.html` 页脚 | 许可证写成 MIT，项目实为 LGPL-2.1+ | 页面文案与 LICENSE 脱节 | 改为 LGPL-2.1+，与 `moon.mod`/LICENSE 一致 |

机制收口（防再漂移）：`check_docs.mjs` 新增 **A7**，把"徽章数字 == 正文数字 == 变异点计数"
变成硬断言（负向验证：把徽章改回 99.8% 会让 `failed: 1`）；新增 `docs/README.md` 作为文档
地图，写明每份文档的职责、当前数字与逐条复算命令，避免"数字散落十处、只改一处"。

## 0.3.36 可发布性审计（用 astrolabe 的标准倒查 owl-mbt）

这一轮没有改库代码，问题全在"能不能发布"这条链上。逐条都是拿 astrolabe 已经跑通的门禁来照，
照出来的缺口。

| # | 位置 | 症状 | 根因 | 处置 |
| --- | --- | --- | --- | --- |
| 1 | registry vs `moon.mod` | `moon add walkzzz/owl_mbt` 只可能拿到 **0.3.2**，仓库已是 0.3.35 | 0.3.3 之后没有任何版本发布过；README 却在讲 0.3.35 才有的 hessian 修复 | **未修（需人工）**：新增 `verify_published.mjs`，PUB2/PUB3/PUB6 现在实测红；发布 0.3.36 后应转绿 |
| 2 | `scripts/check_coverage.mjs` | 只量 native，门槛写死 90%，而实测已 99.93% | 门槛远低于实际，等于没有门禁；其他三个后端"测试通过"被当成"代码被执行过" | 门槛改读 ledger（99.9% + baseline 绝对数）；新增 `check_coverage_matrix.mjs` 做四后端逐文件 100% |
| 3 | `docs/quality-ledger.json` gaps | 台账登记 2 文件 / 4 单元，但没有门禁核对"实测是否仍与登记一致" | 台账靠人工回写；`control_card` 的传感器参数是可选的，CI 里一直没传 | 矩阵门禁逐文件对账；CI 的 coverage job 现在传 `--coverage cov.full.txt` |
| 4 | `bench/` | 只有绝对耗时表，没有判据；bench job 跑完就算过 | 绝对时间在 CI 与本机差约 10 倍，没法当门禁 | 补同族尺寸对 + `check_perf.mjs`（同轮比值上/下界 + 10 倍上限） |
| 5 | 打包 | 没有任何一步碰过 `moon package` | zip 内容、体量、BOM 只能发布当天才暴露 | `check_package.mjs`（PKG1–PKG9） |
| 6 | `bench.mbtx` | 覆盖率报告偶发 `conflicting trace metadata for file id 'walkzzz/owl_mbt/bench$main'` | 根目录 `bench.mbtx` 是 0.2.0 的单文件副本，走 single-file 模式以文件名当包 id，与 `bench/` 包争同一个 id；`moon coverage clean` 清不掉 | 删除（`moon check bench.mbtx` 现已报 `Error [4021]`）；脚本固定"先 clean 再采" |
| 7 | `.github/workflows/ci.yml` | 5 个 job 各复制三行安装命令，没验 `~/.moon/lib/core` | 同一类故障在 astrolabe 上已经表现为"js 测试失败"，其实与代码无关 | 收成 `scripts/ci/install_moonbit.sh`，清单缺失则清装重试一次 |

本轮的归纳：**"库能跑"和"能发布"是两条链**。888 测试 × 4、129 变异、99.9% 覆盖都只能证明第一条；
0.3.2 停在 registry 上 34 个版本，证明第二条一直没人看。第二条的每一环（覆盖率口径、复杂度、
包内容、registry 状态）都必须有自己的判据，否则它只会以"发布那天才发现"的形式存在。

## 0.3.37 工具链缺陷（变异锚点被行尾静默跳过，Windows 上的 128/129 假象）

| 项 | 内容 |
| --- | --- |
| 来源 | 0.3.37 首次在 Windows 上全量跑变异：128 KILLED / 0 SURVIVED / **1 SKIPPED** |
| 现象 | 汇总打印 `skipped=1`，`129/129` 不成立；同一份代码在 CI（ubuntu）一直是 129/129，两边结论不一致而没人发现 |
| 最小复现 | `node scripts/mutation_test.mjs` → `M110: SKIPPED (occurrences=0)`；`git ls-files --eol algodiff/ops_arr2.mbt` 显示 `i/lf w/crlf` |
| 根因 | 工作区里 `algodiff/ops_arr.mbt` / `ops_arr2.mbt` 是 CRLF（`core.autocrlf=true` 签出的副本），而 M110 的锚点是跨行字符串、按 LF 书写；`original.split(old)` 因行尾不一致得到 0 次命中。脚本把「锚点找不到」计成 SKIPPED 而不是错误，于是 Windows 上长期少测一个变异体 |
| 修复 | 匹配前把文件内容按实际行尾归一化（`\r\n`→`\n`），写回时还原成原行尾；`ONLY=...` 单点调试不再写快照，避免 1/1 污染 C3 口径 |
| 回归 | `ONLY=M110` 由 SKIPPED 转 KILLED；全量重跑 129/129，快照 `docs/mutation-checks.json` 带 `version: 0.3.37` |
| 状态 | 已修复，常绿 |
| 教训 | 「被跳过」与「被杀死」在汇总里只差一个数字，含义却相反：前者意味着这条性质**根本没被检验**。锚点类工具必须把 occurrences=0 单独报成「锚点失效」，并让 CI 与本机用同一套行尾假设 |
