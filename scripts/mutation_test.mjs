#!/usr/bin/env node
// 变异测试 — 注入缺陷 → 跑全量测试 → KILLED/SURVIVED → 恢复 → 汇总。
// Mutation testing: mutate a line, run the suite, classify, restore, summarize.
//
// 用法：node scripts/mutation_test.mjs
// 红线：killed == total（100%）

import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join } from 'node:path';

const ROOT = fileURLToPath(new URL('..', import.meta.url));

const MUTATIONS = [
  { id: 'M01', file: 'stats/kde.mbt', old: 'let (mn, mx) = minmax(vs)', new: 'let (mn, mx) = (0.0, 0.0)', desc: 'kde point range collapsed' },
  { id: 'M02', file: 'stats/kde.mbt', old: 'if s <= 0.0 {', new: 'if s < 0.0 {', desc: 'kde constant-data guard removed' },
  { id: 'M03', file: 'maths/erf.mbt', old: '    -y', new: '    y', desc: 'erf sign handling dropped' },
  { id: 'M04', file: 'maths/erf.mbt', old: '  return 0.5 - (x - 0.5 + x * y)', new: '  return 0.5 + (x - 0.5 + x * y)', desc: 'erfc small-x 0.25 split inverted' },
  { id: 'M05', file: 'maths/bessel.mbt', old: 'pub fn j0(x : Double) -> Double {\n  if x.is_nan() {\n    return x\n  }\n  let ax = x.abs()\n  if ax > _bessel_asymptotic_switch {', new: 'pub fn j0(x : Double) -> Double {\n  if x.is_nan() {\n    return x\n  }\n  let ax = x.abs()\n  if ax < _bessel_asymptotic_switch {', desc: 'j0 branch flipped' },
  { id: 'M06', file: 'maths/special.mbt', old: 'if x.is_nan() {\n    0.0 / 0.0', new: 'if false {\n    0.0 / 0.0', desc: 'signum NaN passthrough dropped' },
  { id: 'M07', file: 'maths/special.mbt', old: 'if x <= -37.0 {', new: 'if x <= -1.0 {', desc: 'log1pexp small-x branch widened' },
  { id: 'M08', file: 'misc/countmin.mbt', old: 'if l <= 0 || w <= 0 {', new: 'if l < 0 || w < 0 {', desc: 'cms zero-dimension guard loosened' },
  { id: 'M09', file: 'ndarray/matrix.mbt', old: 'data[i] = x.data[r * cols + c]', new: 'data[i] = x.data[i]', desc: 'diag ignores offsets' },
  { id: 'M10', file: 'ndarray/matrix.mbt', old: 'data[j] = x.data[i * cols + j]', new: 'data[j] = x.data[j]', desc: 'row extraction ignores row index' },
  { id: 'M11', file: 'compute/shape.mbt', old: 'if d0 != d1 && d0 != 1 && d1 != 1 {', new: 'if false && d0 != 1 && d1 != 1 {', desc: 'broadcast compatibility check disabled' },
  { id: 'M12', file: 'compute/shape.mbt', old: 'if a[0] == b[0] {\n          [Some([1])]\n        } else {', new: 'if a[0] == b[0] {\n          [Some([2])]\n        } else {', desc: 'dot 1D x 1D shape changed' },
  { id: 'M13', file: 'compute/eval.mbt', old: 'SumReduce(axis) => @ndarray.sum_reduce(inputs[0], axis~)', new: 'SumReduce(_) => @ndarray.sum(inputs[0])', desc: 'sum_reduce ignores axes' },
  { id: 'M14', file: 'compute/eval.mbt', old: 'if has_cycle(graph) {', new: 'if false && has_cycle(graph) {', desc: 'cycle detection disabled' },
  { id: 'M15', file: 'compute/eval.mbt', old: '// Owl semantics: the scalar is the exponent, i.e. v ** s.\n      let s = _scalar2(inputs)\n      @ndarray.map_elem(inputs[0], fn(v) { @math.pow(v, s) })', new: '// Owl semantics: the scalar is the exponent, i.e. v ** s.\n      let s = _scalar2(inputs)\n      @ndarray.map_elem(inputs[0], fn(v) { @math.pow(s, v) })', desc: 'PowScalar operand order flipped' },
  { id: 'M16', file: 'ndarray/nn_backward_transpose.mbt', old: '@core.Padding::Same => _max0(kernel - stride) / 2', new: '@core.Padding::Same => _max0(kernel - stride) / 1', desc: 'transpose conv same-padding asymmetric' },
  { id: 'M17', file: 'ndarray/nn_backward_transpose.mbt', old: '@core.Padding::Valid => (input - 1) * stride + kernel', new: '@core.Padding::Valid => input * stride + kernel', desc: 'transpose conv valid output extent off by one stride' },
  { id: 'M18', file: 'ndarray/nn_backward_dilated.mbt', old: 'let upsampled = _upsample_kernel2d(kernel, rate)\n  let grad = conv2d_backward_kernel(input, upsampled, stride, output_grad)', new: 'let upsampled = _upsample_kernel2d(kernel, rate)\n  let grad = conv2d_backward_kernel(input, kernel, stride, output_grad)', desc: 'dilated kernel gradient taken on the original kernel' },
  { id: 'M19', file: 'ndarray/shape_ops.mbt', old: 'if total != n {', new: 'if false && total != n {', desc: 'reshape element-count check disabled' },
  { id: 'M20', file: 'ndarray/nn_backward_check.mbt', old: 'if grad_shape.length() != expected {\n    raise @core.OwlError::InvalidArgument(\n      "conv backward: output_grad must have rank', new: 'if false && grad_shape.length() != expected {\n    raise @core.OwlError::InvalidArgument(\n      "conv backward: output_grad must have rank', desc: 'conv backward grad-rank guard disabled' },
  { id: 'M21', file: 'ndarray/nn_backward_check.mbt', old: 'if grad_shape[i] != expected_shape[i] {', new: 'if false && grad_shape[i] != expected_shape[i] {', desc: 'pool backward output-shape guard disabled' },
  { id: 'M22', file: 'ndarray/nn_backward_check.mbt', old: 'if out <= 0 {', new: 'if out < 0 {', desc: 'pool backward empty-output guard loosened' },
  { id: 'M23', file: 'algodiff/ops_siso.mbt', old: 'Arr(@ndarray.map_elem(arr, fn(v) { if v > 0.0 { 1.0 } else { 0.0 } }))', new: 'Arr(@ndarray.map_elem(arr, fn(v) { if v > 0.0 { 0.0 } else { 0.0 } }))', desc: 'relu array mask zeroed' },
  { id: 'M24', file: 'compute/shape.mbt', old: '} else if s[i] != first[i] {', new: '} else if false && s[i] != first[i] {', desc: 'concat non-axis dimension guard disabled' },
  { id: 'M25', file: 'ndarray/extra.mbt', old: 'if out.data.length() != x.data.length() {', new: 'if false && out.data.length() != x.data.length() {', desc: 'copy_ size guard disabled' },
  { id: 'M26', file: 'linalg/linalg.mbt', old: 'if b.shape[0] != n {', new: 'if false && b.shape[0] != n {', desc: 'linsolve_lu rhs row guard disabled' },
  { id: 'M27', file: 'ndarray/extra.mbt', old: 'if ind < 0 || ind >= rows {', new: 'if false && (ind < 0 || ind >= rows) {', desc: 'copy_row_to index guard disabled' },
  { id: 'M28', file: 'neural/graph.mbt', old: 'if us.length() != nn.topo.val.length() {', new: 'if false && us.length() != nn.topo.val.length() {', desc: 'update_network parameter block guard disabled' },
  { id: 'M29', file: 'neural/graph.mbt', old: 'nn.outputs.val = [sink]', new: 'nn.outputs.val = []', desc: 'run does not record network outputs' },
  { id: 'M30', file: 'ndarray/iteration.mbt', old: 'for j in 1..<ax_len {', new: 'for j in 2..<ax_len {', desc: 'scan skips the first step of each lane' },
  { id: 'M31', file: 'ndarray/creation.mbt', old: 'if index[i] < 0 || index[i] >= shape[i] {', new: 'if false && (index[i] < 0 || index[i] >= shape[i]) {', desc: 'per-dimension index guard disabled' },
  { id: 'M32', file: 'ndarray/extra.mbt', old: "  if total != dims[axis] {\n", new: "  if false {\n", desc: 'split accepts parts that do not sum to the axis length' },
  { id: 'M33', file: 'stats/quantile.mbt', old: 'if p < 0.0 || p > 1.0 {', new: 'if p < 0.0 {', desc: 'quantile upper probability bound dropped' },
  { id: 'M34', file: 'ndarray/fft.mbt', old: 'if n < 1 || (n & (n - 1)) != 0 {\n    raise @core.OwlError::InvalidArgument(\n      "ifft: length', new: 'if n < 1 {\n    raise @core.OwlError::InvalidArgument(\n      "ifft: length', desc: 'ifft power-of-two guard disabled' },
  { id: 'M35', file: 'algodiff/ops_siso_ext.mbt', old: '} else if v < -20.0 {\n        F(@math.exp(v))', new: '} else if v < -20.0 {\n        F(0.0)', desc: 'softplus negative saturation zeroed' },
  { id: 'M36', file: 'algodiff/ops_piso.mbt', old: '    y = sum(y, axis=Some(0), keep_dims=false)', new: '    y = sum(y, axis=Some(1), keep_dims=false)', desc: 'broadcast leading-dim reduction uses the wrong axis' },
  { id: 'M37', file: 'algodiff/ops_siso.mbt', old: '    DF(ap, _, _) => relu_mask(ap)', new: '    DF(_, _, _) => F(0.0)', desc: 'relu mask drops forward nodes' },
  { id: 'M38', file: 'algodiff/ops_piso.mbt', old: '  let mut k = dim - 1', new: '  let mut k = 0', desc: 'stretched axes are reduced in the wrong order' },
  { id: 'M39', file: 'algodiff/api.mbt', old: '    transpose(concatenate(jvps, axis=0))', new: '    concatenate(jvps, axis=0)', desc: 'non-square jacobian keeps the transposed shape' },
  { id: 'M40', file: 'linalg/linalg.mbt', old: '  if b.shape.length() != 2 {', new: '  if false {', desc: 'linsolve_lu accepts a 1-D right-hand side (panic restored)' },
  { id: 'M41', file: 'compute/eval.mbt', old: '          if shape[0] == 0 {', new: '          if shape[0] != 0 {', desc: 'Row reads row 0 of an empty 2-D input' },
  { id: 'M42', file: 'compute/shape.mbt', old: '2 => if s[0] > 0 { [Some([1, s[1]])] } else { [None] }', new: '2 => if s[0] >= 0 { [Some([1, s[1]])] } else { [None] }', desc: 'Row infers [1, cols] for a zero-row input' },
  { id: 'M43', file: 'ndarray/matrix.mbt', old: '  if i < 0 || i >= r {', new: '  if i >= r {', desc: 'row() loses the negative-index guard' },
  { id: 'M44', file: 'ndarray/matrix.mbt', old: '    if idx < 0 || idx >= r {', new: '    if idx >= r {', desc: 'rows() loses the negative-index guard' },
  { id: 'M45', file: 'linalg/linalg.mbt', old: 'pub fn is_triu(x : @ndarray.Ndarray) -> Bool {\n  if x.shape.length() != 2 {', new: 'pub fn is_triu(x : @ndarray.Ndarray) -> Bool {\n  if false {', desc: 'is_triu panics on a vector again' },
  { id: 'M46', file: 'linalg/linalg.mbt', old: 'pub fn is_diag(x : @ndarray.Ndarray) -> Bool {\n  if x.shape.length() != 2 {', new: 'pub fn is_diag(x : @ndarray.Ndarray) -> Bool {\n  if false {', desc: 'is_diag panics on a vector again' },
  { id: 'M47', file: 'linalg/linalg.mbt', old: '  if x.shape.length() != 2 {\n    raise @core.OwlError::InvalidArgument("trace: input must be 2-D")', new: '  if false {\n    raise @core.OwlError::InvalidArgument("trace: input must be 2-D")', desc: 'linalg.trace reads shape[1] of a vector' },
  { id: 'M48', file: 'ndarray/matrix.mbt', old: '  if x.shape.length() != 2 {\n    raise @core.OwlError::InvalidArgument("diag: input must be 2-D")', new: '  if false {\n    raise @core.OwlError::InvalidArgument("diag: input must be 2-D")', desc: 'diag reads shape[1] of a vector' },
  { id: 'M49', file: 'linalg/svd.mbt', old: '    if s[j] == 0.0 {', new: '    if false {', desc: 'zero singular values leave zero U columns' },
  { id: 'M50', file: 'linalg/svd.mbt', old: '          if jj != j {', new: '          if false {', desc: 'fallback U column skips the Gram-Schmidt projection' },
  { id: 'M51', file: 'ndarray/matrix.mbt', old: '  if arrs[0].shape.length() != 1 {\n    raise @core.OwlError::InvalidArgument("of_rows: rows must be 1-D")', new: '  if false {\n    raise @core.OwlError::InvalidArgument("of_rows: rows must be 1-D")', desc: 'of_rows accepts a 2-D row' },
  { id: 'M52', file: 'ndarray/matrix.mbt', old: '    if arrs[i].shape.length() != 1 || arrs[i].shape[0] != c {', new: '    if arrs[i].shape[0] != c {', desc: 'of_rows skips the rank check on later rows' },
  { id: 'M53', file: 'ndarray/matrix.mbt', old: '    if arrs[j].shape.length() != 1 || arrs[j].shape[0] != r {', new: '    if arrs[j].shape[0] != r {', desc: 'of_cols skips the rank check on later columns' },
  { id: 'M54', file: 'ndarray/matrix.mbt', old: '  if arrs[0].shape.length() != 1 {\n    raise @core.OwlError::InvalidArgument("of_cols: columns must be 1-D")', new: '  if false {\n    raise @core.OwlError::InvalidArgument("of_cols: columns must be 1-D")', desc: 'of_cols accepts a 2-D column' },
  { id: 'M55', file: 'ndarray/extra.mbt', old: "  out_shape[axis] = count\n", new: "  out_shape[axis] = dims[axis]\n", desc: 'draw output keeps the source axis length' },
  { id: 'M56', file: 'ndarray/extra.mbt', old: "let src_base = (o * dim_axis + indices[i]) * inner", new: "let src_base = (o * count + indices[i]) * inner", desc: 'draw outer stride uses count instead of the source axis' },
  { id: 'M57', file: 'ndarray/extra.mbt', old: "    if idx < 0 || idx >= depth {", new: "    if idx < 0 {", desc: 'one_hot high-index guard removed' },
  { id: 'M58', file: 'ndarray/extra.mbt', old: "  if x.shape.length() != 1 {\n    raise @core.OwlError::InvalidArgument(\"one_hot: input must be 1-D\")", new: "  if false {\n    raise @core.OwlError::InvalidArgument(\"one_hot: input must be 1-D\")", desc: 'one_hot rank guard removed' },
  { id: 'M59', file: 'ndarray/extra.mbt', old: "  if depth < 0 {\n    raise @core.OwlError::InvalidArgument(\"one_hot: depth must be non-negative\")", new: "  if false {\n    raise @core.OwlError::InvalidArgument(\"one_hot: depth must be non-negative\")", desc: 'one_hot negative-depth guard removed' },
  { id: 'M60', file: 'compute/eval.mbt', old: "if count < 1 {", new: "if count < 0 {", desc: 'Draw accepts a zero count' },
  { id: 'M61', file: 'ndarray/slicing.mbt', old: "  if index_list.length() > rank {", new: "  if false {", desc: 'slice accepts more axis specs than the rank' },
  { id: 'M62', file: 'ndarray/slicing.mbt', old: "  if start < 0 || start >= dim {", new: "  if start < 0 {", desc: 'slice start above the dimension accepted' },
  { id: 'M63', file: 'ndarray/slicing.mbt', old: 'let stop = if spec[1] < 0 { dim + spec[1] } else { spec[1] }', new: 'let stop = if spec[1] < 0 { dim - spec[1] } else { spec[1] }', desc: 'slice normalises a negative stop wrongly' },
  { id: 'M64', file: 'ndarray/slicing.mbt', old: "    if idx < 0 || idx >= dim {", new: "    if false {", desc: 'slice step walking off the dimension accepted' },
  { id: 'M65', file: 'ndarray/slicing.mbt', old: "  if total == 0 {\n    return { shape: slice_dims, data, }", new: "  if false {\n    return { shape: slice_dims, data, }", desc: 'get_slice loops on an empty buffer' },
  { id: 'M66', file: 'ndarray/slicing.mbt', old: "  if _numel_shape(slice_dims) == 0 {\n    return x", new: "  if false {\n    return x", desc: 'set_slice loops on an empty buffer' },
  { id: 'M67', file: 'linalg/linalg.mbt', old: "  _require_2d(\"lu\", a)\n", new: "", desc: 'lu accepts a non-2-D input' },
  { id: 'M68', file: 'linalg/linalg.mbt', old: "  _require_2d(\"det\", a)\n", new: "", desc: 'det accepts a non-2-D input' },
  { id: 'M69', file: 'linalg/linalg.mbt', old: "  _require_2d(\"logdet\", a)\n", new: "", desc: 'logdet accepts a non-2-D input' },
  { id: 'M70', file: 'linalg/linalg.mbt', old: "  _require_2d(\"inv\", a)\n", new: "", desc: 'inv accepts a non-2-D input' },
  { id: 'M71', file: 'linalg/linalg.mbt', old: "  _require_2d(\"linsolve_lu\", a)\n", new: "", desc: 'linsolve_lu accepts a non-2-D input' },
  { id: 'M72', file: 'linalg/linalg.mbt', old: "  _require_2d(\"chol\", a)\n", new: "", desc: 'chol accepts a non-2-D input' },
  { id: 'M73', file: 'linalg/linalg.mbt', old: "  _require_2d(\"qr\", a)\n", new: "", desc: 'qr accepts a non-2-D input' },
  { id: 'M74', file: 'ndarray/extra.mbt', old: "  if mat.shape.length() != 2 {\n    raise @core.OwlError::InvalidArgument(\"copy_row_to: mat must be 2-D\")", new: "  if false {\n    raise @core.OwlError::InvalidArgument(\"copy_row_to: mat must be 2-D\")", desc: 'copy_row_to accepts a non-2-D matrix' },
  { id: 'M75', file: 'ndarray/extra.mbt', old: "  if vec.shape.length() != 1 {\n    raise @core.OwlError::InvalidArgument(\"copy_row_to: vec must be 1-D\")", new: "  if false {\n    raise @core.OwlError::InvalidArgument(\"copy_row_to: vec must be 1-D\")", desc: 'copy_row_to accepts a 2-D vector' },
  { id: 'M76', file: 'ndarray/extra.mbt', old: "  if mat.shape.length() != 2 {\n    raise @core.OwlError::InvalidArgument(\"copy_col_to: mat must be 2-D\")", new: "  if false {\n    raise @core.OwlError::InvalidArgument(\"copy_col_to: mat must be 2-D\")", desc: 'copy_col_to accepts a non-2-D matrix' },
  { id: 'M77', file: 'ndarray/extra.mbt', old: "  if vec.shape.length() != 1 {\n    raise @core.OwlError::InvalidArgument(\"copy_col_to: vec must be 1-D\")", new: "  if false {\n    raise @core.OwlError::InvalidArgument(\"copy_col_to: vec must be 1-D\")", desc: 'copy_col_to accepts a 2-D vector' },
  { id: 'M78', file: 'ndarray/matrix.mbt', old: "  if x.shape.length() != 2 {\n    raise @core.OwlError::InvalidArgument(\"to_rows: input must be 2-D\")", new: "  if false {\n    raise @core.OwlError::InvalidArgument(\"to_rows: input must be 2-D\")", desc: 'to_rows accepts any rank' },
  { id: 'M79', file: 'ndarray/matrix.mbt', old: "  if x.shape.length() != 2 {\n    raise @core.OwlError::InvalidArgument(\"to_cols: input must be 2-D\")", new: "  if false {\n    raise @core.OwlError::InvalidArgument(\"to_cols: input must be 2-D\")", desc: 'to_cols accepts any rank' },
  { id: 'M80', file: 'ndarray/creation.mbt', old: "  if arr.length() != n {\n    raise @core.OwlError::InvalidArgument(", new: "  if false {\n    raise @core.OwlError::InvalidArgument(", desc: 'of_array trusts the source length' },
  { id: 'M81', file: 'ndarray/creation.mbt', old: "    if arrays[i].length() != cols {\n      raise @core.OwlError::InvalidArgument(", new: "    if false {\n      raise @core.OwlError::InvalidArgument(", desc: 'of_arrays accepts ragged rows' },
  { id: 'M82', file: 'ndarray/iteration.mbt', old: "  if n > 0 && (ax < 0 || ax >= n) {", new: "  if false {", desc: 'scani skips the axis range check' },
  { id: 'M83', file: 'ndarray/iteration.mbt', old: "  let ax = if axis < 0 { n + axis } else { axis }", new: "  let ax = if axis < 0 { n - 1 } else { axis }", desc: 'scani folds every negative axis to the last dimension' },
  { id: 'M84', file: 'stats/order.mbt', old: "  if x0.length() != x1.length() {", new: "  if false {", desc: 'kendall_tau pairs samples of different lengths' },
  { id: 'M85', file: 'maths/gamma.mbt', old: "    let sgn = if n % 2.0 == 0.0 { -1.0 } else { 1.0 }", new: "    let sgn = if n % 2.0 == 0.0 { 1.0 } else { -1.0 }", desc: 'gamma sign recovery is inverted on the negative axis' },
  { id: 'M86', file: 'neural/neuron.mbt', old: "  _min_scalar(@algodiff.relu(x), 6.0)", new: "  _min_scalar(@algodiff.relu(x), 5.0)", desc: 'relu6 saturates at 5 instead of 6' },
  { id: 'M87', file: 'ndarray/matrix.mbt', old: "    n = if rows + kv < cols { rows + kv } else { cols }", new: "    n = if rows + kv < cols { rows + kv } else { rows + kv }", desc: 'diag ignores the column clamp on tall matrices' },
  { id: 'M88', file: 'ndarray/real_ops.mbt', old: "  if ax < 0 || ax >= rank {", new: "  if false {", desc: 'axis normalization skips the bounds check' },
  { id: 'M89', file: 'ndarray/real_ops.mbt', old: "  let ax = if axis < 0 { rank + axis } else { axis }", new: "  let ax = if axis < 0 { rank - 1 } else { axis }", desc: 'negative axes fold to the last axis instead of counting back' },
  { id: 'M90', file: 'ndarray/real_ops.mbt', old: "  if num_rows == 0 {", new: "  if false {", desc: 'sum_slices divides by a zero-length leading block' },
  { id: 'M91', file: 'ndarray/real_ops.mbt', old: "  let ax = _normalize_axis(\"softmax\", axis, x.shape.length())", new: "  let ax = x.shape.length() - 1", desc: 'softmax ignores its axis argument' },
  { id: 'M92', file: 'ndarray/reduction.mbt', old: "let ax = _normalize_axis(\"sum\", axis, x.shape.length())", new: "let ax = 0", desc: 'sum ignores the requested axis and reduces axis 0' },
  { id: 'M93', file: 'ndarray/reduction.mbt', old: "let ax = _normalize_axis(\"min\", axis, x.shape.length())", new: "let ax = 0", desc: 'min ignores the requested axis and reduces axis 0' },
  { id: 'M94', file: 'ndarray/reduction.mbt', old: "let ax = _normalize_axis(\"max\", axis, x.shape.length())", new: "let ax = x.shape.length() - 1", desc: 'max ignores the requested axis and reduces the last axis' },
  { id: 'M95', file: 'ndarray/real_ops.mbt', old: "if ax < 0 || ax >= rank {", new: "if ax < 0 || ax > rank {", desc: 'axis normalizer lets axis == rank slip past the bounds check' },
  { id: 'M96', file: 'algodiff/ops_arr.mbt', old: "let ax = @ndarray.axis_index(\"sum\", raw_ax, orig_shape.length())", new: "let ax = raw_ax", desc: 'ad sum keeps a raw negative axis in the adjoint instead of normalizing it' },
  { id: 'M97', file: 'compute/eval.mbt', old: "  if axis < 0 {\n    None\n  } else {", new: "  if axis < 0 {\n    Some(axis)\n  } else {", desc: 'compute eval treats a negative op axis as a real axis reduction' },
  { id: 'M98', file: 'algodiff/ops_arr.mbt', old: "None => _prepend((mul(ca.val, F(1.0)), captured_x), t)", new: "None => _prepend((mul(ca.val, F(2.0)), captured_x), t)", desc: 'ad sum scales the whole-array adjoint by 2' },
  { id: 'M99', file: 'ndarray/shape_ops.mbt', old: 'let ax = _normalize_axis("squeeze", a, rank)', new: 'let ax = a', desc: 'squeeze indexes the shape array with a raw (possibly negative) axis' },
  { id: 'M100', file: 'ndarray/shape_ops.mbt', old: '      if x.shape[ax] != 1 {', new: '      if false {', desc: 'squeeze silently drops a dimension whose length is not 1' },
  { id: 'M101', file: 'ndarray/shape_ops.mbt', old: 'let pos = if hi { rank } else { _normalize_axis("expand", d, rank + 1) }', new: 'let pos = 0', desc: 'expand always inserts at the head and ignores d' },
  { id: 'M102', file: 'ndarray/shape_ops.mbt', old: 'let ax = _normalize_axis("concatenate", axis, n_dims)', new: 'let ax = axis', desc: 'concatenate keeps a raw negative axis' },
  { id: 'M103', file: 'ndarray/shape_ops.mbt', old: '    if arr.data.length() > 0 {', new: '    if true {', desc: 'concatenate copies zero-length inputs and reads past the buffer' },
  { id: 'M104', file: 'ndarray/shape_ops.mbt', old: '    if arr.data.length() == 0 {\n      continue\n    }', new: '    if false {\n      continue\n    }', desc: 'stack copies zero-length inputs and reads past the buffer' },
  { id: 'M105', file: 'ndarray/shape_ops.mbt', old: 'let insert_pos = _normalize_axis("stack", axis, n_dims + 1)', new: 'let insert_pos = axis', desc: 'stack keeps a raw negative insertion position' },
  { id: 'M106', file: 'ndarray/real_ops.mbt', old: "if x.shape.length() == 0 {", new: "if false {", desc: 'softmax(scalar) raises from the axis normalizer again' },
  { id: 'M107', file: 'ndarray/extra.mbt', old: "let axis = _normalize_axis(\"split\", axis, rank)", new: "let axis = axis", desc: 'split rejects negative axes again' },
  { id: 'M108', file: 'algodiff/ops_arr2.mbt', old: "inv[perm[i]] = i", new: "inv[i] = perm[i]", desc: 'transpose adjoint applies the permutation instead of its inverse' },
  { id: 'M109', file: 'algodiff/ops_arr2.mbt', old: "transpose(ca.val, axis=inv)", new: "transpose(ca.val, axis=perm)", desc: 'transpose adjoint reuses the forward permutation' },
  { id: 'M110', file: 'algodiff/ops_arr2.mbt', old: "let captured_axis = @ndarray.axis_index(\n      \"concatenate\",\n      axis,\n      shape(arrs[0]).length(),\n    )", new: "let captured_axis = axis", desc: 'concatenate adjoint keeps a raw negative axis and panics natively' },
  { id: 'M111', file: 'algodiff/ops_arr2.mbt', old: "  if has_dr {", new: "  if match arrs[0] {\n    DR(_, _, _, _, _, _) => true\n    _ => false\n  } {", desc: 'concatenate dispatches on the first element and drops the graph' },
  { id: 'M112', file: 'algodiff/ops_arr2.mbt', old: "tangent_arrs.push(Arr(@ndarray.zeros(arr.shape)))", new: "tangent_arrs.push(Arr(@ndarray.ones(arr.shape)))", desc: 'constant concatenate inputs get a non-zero tangent' },
  { id: 'M113', file: 'ndarray/core.mbt', old: "dims_c[i] = if val_a == 1 { val_b } else { val_a }", new: "dims_c[i] = if val_a > val_b { val_a } else { val_b }", desc: 'broadcast picks the larger dim, so 0 vs 1 becomes 1 and reads out of bounds' },
  { id: 'M114', file: 'ndarray/shape_ops.mbt', old: "  if total == 0 {\n    // Zero-length output (a zero rep, or an empty source dimension): the copy", new: "  if false {\n    // Zero-length output (a zero rep, or an empty source dimension): the copy", desc: 'tile copies into an empty buffer' },
  { id: 'M115', file: 'ndarray/shape_ops.mbt', old: "  if total == 0 {\n    // Same guard as `tile`: with a zero rep the index mapping below divides by", new: "  if false {\n    // Same guard as `tile`: with a zero rep the index mapping below divides by", desc: 'repeat divides by a zero rep' },
  { id: 'M116', file: 'ndarray/shape_ops.mbt', old: "      raise @core.OwlError::InvalidArgument(\n        \"tile: reps must be non-negative, got \\{reps[i]} at axis \\{i}\",\n      )", new: "      ignore(0)", desc: 'tile accepts negative reps' },
  { id: 'M117', file: 'ndarray/shape_ops.mbt', old: "      raise @core.OwlError::InvalidArgument(\n        \"repeat: reps must be non-negative, got \\{reps[i]} at axis \\{i}\",\n      )", new: "      ignore(0)", desc: 'repeat accepts negative reps' },
  { id: 'M118', file: 'ndarray/extra.mbt', old: "  if x.data.length() == 0 {\n    return { shape: s1, data, }\n  }", new: "  if false {\n    return { shape: s1, data, }\n  }", desc: 'pad copies from an empty source and reads out of bounds' },
  { id: 'M119', file: 'ndarray/shape_ops.mbt', old: "  if total == 0 {\n    return { shape: new_shape, data, }\n  }", new: "  if false {\n    return { shape: new_shape, data, }\n  }", desc: 'transpose writes into an empty buffer' },
  { id: 'M120', file: 'ndarray/core.mbt', old: "  let (m, n_slice) = if shape[axis] == 0 {", new: "  let (m, n_slice) = if false {", desc: 'reduce_params divides by a zero-length axis' },
  { id: 'M121', file: 'ndarray/reduction.mbt', old: "      if x.shape[ax] == 0 {\n        raise @core.OwlError::InvalidArgument(\n          \"min: cannot reduce a zero-length axis\",", new: "      if false {\n        raise @core.OwlError::InvalidArgument(\n          \"min: cannot reduce a zero-length axis\",", desc: 'min hands back max_float on an empty axis' },
  { id: 'M122', file: 'ndarray/reduction.mbt', old: "      if x.shape[ax] == 0 {\n        raise @core.OwlError::InvalidArgument(\n          \"max: cannot reduce a zero-length axis\",", new: "      if false {\n        raise @core.OwlError::InvalidArgument(\n          \"max: cannot reduce a zero-length axis\",", desc: 'max hands back min_float on an empty axis' },
  { id: 'M123', file: 'algodiff/api.mbt', old: "  if y_shape.length() < 2 || x_shape.length() < 2 {", new: "  if false {", desc: 'jacobian_prime silently accepts 1-D points' },
  { id: 'M124', file: 'algodiff/ops_arr.mbt', old: "              let grad = if captured_keep_dims {", new: "              let grad = if false {", desc: 'sum adjoint ignores keep_dims and squeezes the cotangent' },
  { id: 'M125', file: 'linalg/linalg.mbt', old: "  let k = if m < n { m } else { n }\n  let mut s = 0.0", new: "  let k = m\n  let mut s = 0.0", desc: 'trace reads past the last row on tall matrices' },
  { id: 'M126', file: 'algodiff/api.mbt', old: "    cols.push(reshape(mul_scalar(sub(gp, gm), 1.0 / (2.0 * h)), [n, 1]))", new: "    cols.push(reshape(mul_scalar(sub(gp, gm), 1.0 / h), [n, 1]))", desc: "hessian forgets the 1/2 of the central difference and doubles every entry" },
  { id: 'M127', file: 'algodiff/api.mbt', old: "  let n = if xs.length() == 1 {", new: "  let n = if false {", desc: "hessian stops accepting 1-D points" },
  { id: 'M128', file: 'algodiff/api.mbt', old: "  for j in 0..<n {\n    let h = 1.0e-5 * (1.0 + flat[j].abs())", new: "  for j in 0..<n - 1 {\n    let h = 1.0e-5 * (1.0 + flat[j].abs())", desc: "hessian drops the last column of the matrix" },
  { id: 'M129', file: 'algodiff/api.mbt', old: "  } else if xs.length() == 2 {\n    xs[1]", new: "  } else if xs.length() == 2 {\n    xs[0]", desc: "hessian reads the row-vector size from the wrong dimension" },
  { id: 'M130', file: 'maths/bessel_y.mbt', old: "  let mut s = -@core.euler", new: "  let mut s = 0.0", desc: "Y0 Neumann series drops the k = 0 term -gamma" },
  { id: 'M131', file: 'maths/bessel_y.mbt', old: "2.0 / (@core.pi * x) -\n  hx / @core.pi * s", new: "2.0 / (@core.pi * x) +\n  hx / @core.pi * s", desc: "Y1 series third term sign flipped" },
  { id: 'M132', file: 'maths/bessel_y.mbt', old: "    let chi = x - @core.pi_4\n    let amp = (2.0 / (@core.pi * x)).sqrt()\n    return amp * (@math.sin(chi) * p + @math.cos(chi) * q)", new: "    let chi = x - @core.pi_4\n    let amp = (2.0 / (@core.pi * x)).sqrt()\n    return amp * (@math.sin(chi) * p - @math.cos(chi) * q)", desc: "Y0 asymptotic drops the cos chi * Q branch" },
  { id: 'M133', file: 'maths/bessel_y.mbt', old: "    if mag >= prev {", new: "    if mag > 1.0e30 {", desc: "P/Q series runs into the divergent tail instead of stopping at the least term" },
  { id: 'M134', file: 'maths/bessel_y.mbt', old: "let _bessel_y_series_switch : Double = 12.0", new: "let _bessel_y_series_switch : Double = 8.0", desc: "Y switches to the asymptotic branch while it is still at 4e-9" },
  { id: 'M135', file: 'maths/bessel.mbt', old: "let (p, q) = _bessel_pq(ax, 0.0)", new: "let (p, q) = _bessel_pq(ax, 4.0)", desc: "J0 asymptotic uses the nu = 1 coefficients" },
  { id: 'M136', file: 'sparse/sparse.mbt', old: "      while p < end && idx[p] == col {\n        sum = sum + val[p]", new: "      while p < end && idx[p] == col {\n        sum = val[p]", desc: "duplicate triplets overwrite instead of summing" },
  { id: 'M137', file: 'sparse/sparse.mbt', old: "      if sum != 0.0 {", new: "      if true {", desc: "cancelled entries stay in the structure as stored zeros" },
  { id: 'M138', file: 'sparse/sparse.mbt', old: "        while b > start && idx[b - 1] > col {", new: "        while b > start && idx[b - 1] < col {", desc: "row insertion sort orders columns descending" },
  { id: 'M139', file: 'sparse/sparse.mbt', old: "      acc = acc + self.values[k] * v.data[self.indices[k]]", new: "      acc = self.values[k] * v.data[self.indices[k]]", desc: "matvec keeps only the last term of each row" },
  { id: 'M140', file: 'sparse/sparse.mbt', old: "      ri.push(self.indices[k])\n      ci.push(i)", new: "      ri.push(i)\n      ci.push(self.indices[k])", desc: "transpose rebuilds the same matrix instead of the transpose" },
  { id: 'M141', file: 'sparse/sparse.mbt', old: "      let v = x.data[i * cols + j]\n      if v != 0.0 {", new: "      let v = x.data[i * cols + j]\n      if v == 0.0 {", desc: "from_dense keeps only the zeros and drops every non-zero" },
  { id: 'M142', file: 'sparse/sparse.mbt', old: "        acc[j] = acc[j] + a_ik * other.values[m]", new: "        acc[j] = a_ik * other.values[m]", desc: "matmul keeps only the last product of each output entry" },
  { id: 'M143', file: 'sparse/sparse.mbt', old: "  if self.cols != other.rows {", new: "  if self.rows != other.rows {", desc: "matmul checks rows instead of cols and rejects valid 2x3 times 3x2" },
  { id: 'M144', file: 'sparse/sparse.mbt', old: "        if stamp[j] != i {", new: "        if stamp[j] == i {", desc: "matmul records the touched columns backwards and emits nothing" },
  { id: 'M145', file: 'sparse/sparse.mbt', old: "      let v = acc[j]\n      if v != 0.0 {", new: "      let v = acc[j]\n      if v == 0.0 {", desc: "matmul keeps only the cancelled entries, so the product comes back empty" },
  { id: 'M146', file: 'sparse/sparse.mbt', old: "  let k = shape[1].to_int()", new: "  let k = shape[0].to_int()", desc: "matmul_dense reads the width from the row count" },
  { id: 'M147', file: 'sparse/sparse.mbt', old: "      for j in 0..<k {\n        out[i * k + j]", new: "      for j in 0..<k - 1 {\n        out[i * k + j]", desc: "matmul_dense drops the last column of the product" },
  { id: 'M148', file: 'sparse/solve.mbt', old: "        if j > i {", new: "        if j > i + 1 {", desc: "lower triangular solve accepts entries one column above the diagonal" },
  { id: 'M149', file: 'sparse/solve.mbt', old: "      let i = n - 1 - step", new: "      let i = step", desc: "upper triangular solve walks rows forward" },
  { id: 'M150', file: 'sparse/solve.mbt', old: "    let alpha = rs / pap", new: "    let alpha = rs * pap", desc: "cg step length multiplies instead of divides" },
  { id: 'M151', file: 'sparse/solve.mbt', old: "    let beta = rs_new / rs", new: "    let beta = rs_new * rs", desc: "cg direction update uses the wrong ratio" },
  { id: 'M152', file: 'sparse/solve.mbt', old: "      p[i] = r[i] + beta * p[i]", new: "      p[i] = r[i] - beta * p[i]", desc: "cg flips the search direction update" },
  { id: 'M153', file: 'sparse/solve.mbt', old: "    if rs_new.sqrt() <= target {", new: "    if rs_new.sqrt() <= 0.0 {", desc: "cg never takes the converged early exit" },
  { id: 'M154', file: 'linalg/blas.mbt', old: "    out[i] = y.data[i] + alpha * x.data[i]", new: "    out[i] = y.data[i]", desc: "axpy drops the scaled x term" },
  { id: 'M155', file: 'linalg/blas.mbt', old: "  if xs[0] != ys[0] {", new: "  if false {", desc: "axpy accepts mismatched vector lengths" },
  { id: 'M156', file: 'linalg/blas.mbt', old: "      s = s + a.data[i * n + j] * x.data[j]", new: "      s = s + a.data[i * n + j] * x.data[i]", desc: "gemv indexes x by the row instead of the column" },
  { id: 'M157', file: 'linalg/blas.mbt', old: "        out[i * n + j] = out[i * n + j] + av * b.data[l * n + j]", new: "        out[i * n + j] = av * b.data[l * n + j]", desc: "gemm keeps only the last inner term" },
  { id: 'M158', file: 'linalg/blas.mbt', old: "  if k != k2 {", new: "  if false {", desc: "gemm accepts disagreeing inner dimensions" },
  { id: 'M159', file: 'maths/erf.mbt', old: "  1.0 - _erf_erx - p / q", new: "  1.0 - p / q", desc: "erfc1 drops the erx constant" },
  { id: 'M160', file: 'maths/erf.mbt', old: "      return 2.0 - _erf_erfc2(ax)", new: "      return 2.0 + _erf_erfc2(ax)", desc: "erfc negative branch adds instead of subtracts" },
  { id: 'M161', file: 'maths/erf.mbt', old: "    return x + x * (r / q)", new: "    return x - x * (r / q)", desc: "erf small-argument series sign flipped" },
  { id: 'M162', file: 'stats/dist_gaussian.mbt', old: "  _gauss_inv_sqrt_2pi * @math.exp(-0.5 * z * z) / sigma", new: "  _gauss_inv_sqrt_2pi * @math.exp(-0.5 * z * z)", desc: "gaussian_pdf forgets to divide by sigma" },
  { id: 'M163', file: 'stats/dist_gaussian.mbt', old: "  -0.5 * z * z - @math.ln(sigma) - _gauss_ln_sqrt_2pi", new: "  0.5 * z * z - @math.ln(sigma) - _gauss_ln_sqrt_2pi", desc: "gaussian_logpdf flips the quadratic sign" },
  { id: 'M164', file: 'stats/dist_gaussian.mbt', old: "  0.5 * @maths.erfc(-z / _gauss_sqrt2)", new: "  0.5 * @maths.erfc(z / _gauss_sqrt2)", desc: "gaussian_cdf loses the reflection" },
  { id: 'M165', file: 'stats/dist_gaussian.mbt', old: "  let z0 = if p < 0.02425 {", new: "  let z0 = if p < 0.0 {", desc: "gaussian_ppf drops the lower-tail branch" },
  { id: 'M166', file: 'stats/dist_gaussian.mbt', old: "  mu + sigma * _gauss_ppf_std(1.0 - p)", new: "  mu + sigma * _gauss_ppf_std(p)", desc: "gaussian_isf forgets the complement" },

  // --- 0.5.1 uniform / exponential ---
  { id: 'M167', file: 'stats/dist_uniform.mbt', old: "  if x < a || x > b {\n    return 0.0\n  }\n  1.0 / (b - a)", new: "  if x < a {\n    return 0.0\n  }\n  1.0 / (b - a)", desc: "uniform_pdf keeps density above the right edge" },
  { id: 'M168', file: 'stats/dist_uniform.mbt', old: "  @math.ln((x - a) / (b - a))", new: "  @math.ln((x - a) / b)", desc: "uniform_logcdf normalises by b instead of the width" },
  { id: 'M169', file: 'stats/dist_uniform.mbt', old: "  (b - x) / (b - a)", new: "  (x - b) / (b - a)", desc: "uniform_sf flips the numerator sign" },
  { id: 'M170', file: 'stats/dist_uniform.mbt', old: "  a + p * (b - a)", new: "  a + p * b", desc: "uniform_ppf drops the left offset" },
  { id: 'M171', file: 'stats/dist_exponential.mbt', old: "  lambda * @math.exp(-lambda * x)", new: "  lambda * @math.exp(lambda * x)", desc: "exponential_pdf loses the decay sign" },
  { id: 'M172', file: 'stats/dist_exponential.mbt', old: "  -@maths.expm1(-lambda * x)", new: "  @maths.expm1(-lambda * x)", desc: "exponential_cdf flips the expm1 sign" },
  { id: 'M173', file: 'stats/dist_exponential.mbt', old: "    @maths.log1p(-@math.exp(-lx))", new: "    @maths.log1p(@math.exp(-lx))", desc: "exponential_logcdf upper branch flips the sign" },
  { id: 'M174', file: 'stats/dist_exponential.mbt', old: "  -@maths.log1p(-p) / lambda", new: "  -@maths.log1p(p) / lambda", desc: "exponential_ppf drops the complement in log1p" },
  { id: 'M175', file: 'stats/dist_uniform.mbt', old: "  -@math.ln(b - a)", new: "  @math.ln(b - a)", desc: "uniform_logpdf loses the negative sign" },

  // --- 0.5.2 incomplete gamma / gamma / chi2 ---
  { id: 'M176', file: 'maths/incomplete_gamma.mbt', old: "  if x == 0.0 {\n    return 0.0\n  }", new: "  if x == 0.0 {\n    return 1.0\n  }", desc: "gamma_p(0) returns 1 instead of 0" },
  { id: 'M177', file: 'maths/incomplete_gamma.mbt', old: "  if x == 0.0 {\n    return 1.0\n  }", new: "  if x == 0.0 {\n    return 0.0\n  }", desc: "gamma_q(0) returns 0 instead of 1" },
  { id: 'M178', file: 'maths/incomplete_gamma.mbt', old: "  let mut sum = 1.0 / a", new: "  let mut sum = 1.0", desc: "gamma series drops the 1/a seed" },
  { id: 'M179', file: 'maths/incomplete_gamma.mbt', old: "    let an = -fi * (fi - a)", new: "    let an = fi * (fi - a)", desc: "gamma continued fraction flips the sign" },
  { id: 'M180', file: 'stats/dist_gamma.mbt', old: "  x / scale -\n", new: "  -x / scale -\n", desc: "gamma_logpdf flips the decay sign" },
  { id: 'M181', file: 'stats/dist_gamma.mbt', old: "  @maths.gamma_p(shape, x / scale)", new: "  @maths.gamma_p(shape, x * scale)", desc: "gamma_cdf divides by scale instead of multiplying" },
  { id: 'M182', file: 'stats/dist_gamma.mbt', old: "  _gamma_quantile(p, shape, scale, true)", new: "  _gamma_quantile(p, shape, scale, false)", desc: "gamma_isf solves the lower tail" },
  { id: 'M183', file: 'stats/dist_chi2.mbt', old: "  gamma_cdf(x, 0.5 * k, 2.0)", new: "  gamma_cdf(x, k, 2.0)", desc: "chi2_cdf forgets the k/2 shape conversion" },
  { id: 'M184', file: 'stats/dist_chi2.mbt', old: "  gamma_pdf(x, 0.5 * k, 2.0)", new: "  gamma_pdf(x, 0.5 * k, 1.0)", desc: "chi2_pdf uses scale 1 instead of 2" },
  { id: 'M185', file: 'maths/incomplete_beta.mbt', old: "let _beta_eps : Double = 1.0e-15", new: "let _beta_eps : Double = 1.0e-9", desc: "incomplete beta stops the fraction at 1e-9 instead of 1e-15" },
  { id: 'M186', file: 'maths/incomplete_beta.mbt', old: "    bt * _betacf(a, b, x, _beta_itmax) / a", new: "    bt * _betacf(a, b, x, _beta_itmax) / b", desc: "beta_inc divides the forward branch by b" },
  { id: 'M187', file: 'maths/incomplete_beta.mbt', old: "    1.0 - bt * _betacf(b, a, 1.0 - x, _beta_itmax) / b", new: "    1.0 - bt * _betacf(b, a, x, _beta_itmax) / b", desc: "beta_inc feeds the mirrored fraction x instead of 1-x" },
  { id: 'M188', file: 'maths/incomplete_beta.mbt', old: "  beta_inc(a, b, x) * beta(a, b)", new: "  beta_inc(a, b, x) * beta(a + 1.0, b)", desc: "beta_lower scales by the wrong Beta constant" },
  { id: 'M189', file: 'maths/incomplete_beta.mbt', old: "    if beta_inc(a, b, mid) < p {", new: "    if beta_inc(a, b, mid) > p {", desc: "beta_inc_inv bisects in the wrong direction" },
  { id: 'M190', file: 'stats/dist_beta.mbt', old: "  if x >= 1.0 {\n    return 1.0\n  }\n  @maths.beta_inc(a, b, x)", new: "  if x >= 1.0 {\n    return 1.0\n  }\n  @maths.beta_inc(b, a, x)", desc: "beta_cdf swaps the shape parameters" },
  { id: 'M191', file: 'stats/dist_beta.mbt', old: "  @maths.beta_inc(b, a, 1.0 - x)\n}", new: "  @maths.beta_inc(b, a, x)\n}", desc: "beta_sf forgets to mirror x" },
  { id: 'M192', file: 'stats/dist_beta.mbt', old: "  (a - 1.0) * @math.ln(x) +", new: "  (a - 2.0) * @math.ln(x) +", desc: "beta_logpdf shifts the a exponent" },
  { id: 'M193', file: 'stats/dist_beta.mbt', old: "    if beta_sf(mid, a, b) > p {", new: "    if beta_sf(mid, a, b) < p {", desc: "beta_isf bisects the upper tail in the wrong direction" },
  { id: 'M194', file: 'stats/dist_student.mbt', old: "  let tail = 0.5 * @maths.beta_inc(0.5 * df, 0.5, x)\n  if t > 0.0 {\n    1.0 - tail", new: "  let tail = 0.5 * @maths.beta_inc(df, 0.5, x)\n  if t > 0.0 {\n    1.0 - tail", desc: "student_cdf uses df instead of df/2 as the shape" },
  { id: 'M195', file: 'stats/dist_student.mbt', old: "  0.5 * (df + 1.0) * @math.ln(1.0 + t * t / df)", new: "  0.5 * df * @math.ln(1.0 + t * t / df)", desc: "student_logpdf drops the +1 in the exponent" },
  { id: 'M196', file: 'stats/dist_student.mbt', old: "    if student_sf(mid, df) > p {", new: "    if student_sf(mid, df) < p {", desc: "student_isf bisects the upper tail in the wrong direction" },
  { id: 'M197', file: 'stats/dist_student.mbt', old: "  if p < 0.5 {\n    -q", new: "  if p < 0.5 {\n    q", desc: "student_ppf drops the sign flip on the lower half" },
  { id: 'M198', file: 'stats/dist_beta.mbt', old: "    if a > 1.0 {\n      return -1.0 / 0.0\n    }\n    return @math.ln(b)", new: "    if a > 1.0 {\n      return 0.0\n    }\n    return @math.ln(b)", desc: "beta_logpdf returns 0 instead of -inf at x=0 with a>1" },
  { id: 'M199', file: 'stats/dist_f.mbt', old: "  @maths.beta_inc(0.5 * d1, 0.5 * d2, y)", new: "  @maths.beta_inc(0.5 * d2, 0.5 * d1, y)", desc: "f_cdf swaps the two shape parameters" },
  { id: 'M200', file: 'stats/dist_f.mbt', old: "  @maths.beta_inc(0.5 * d2, 0.5 * d1, d2 / (d1 * x + d2))", new: "  @maths.beta_inc(0.5 * d2, 0.5 * d1, d2 / (d1 * x + d1))", desc: "f_sf uses a wrong denominator in the beta argument" },
  { id: 'M201', file: 'stats/dist_f.mbt', old: "  (a + b) * @math.ln(d2 + d1 * x) -", new: "  (a + b) * @math.ln(d1 + d1 * x) -", desc: "f_logpdf drops d2 from the log denominator" },
  { id: 'M202', file: 'stats/dist_f.mbt', old: "  d2 * y / (d1 * (1.0 - y))", new: "  d2 * y / (d1 * y)", desc: "f_ppf forgets the 1-y in the denominator" },
  { id: 'M203', file: 'stats/dist_f.mbt', old: "  d2 * (1.0 - z) / (d1 * z)", new: "  d2 * (1.0 - z) / (d1 * (1.0 - z))", desc: "f_isf cancels z in the denominator" },
  { id: 'M204', file: 'stats/dist_lognormal.mbt', old: "  let z = (@math.ln(x) - mu) / sigma", new: "  let z = (@math.ln(x) + mu) / sigma", desc: "lognormal_logpdf flips the location sign" },
  { id: 'M205', file: 'stats/dist_lognormal.mbt', old: "  gaussian_cdf((@math.ln(x) - mu) / sigma, 0.0, 1.0)", new: "  gaussian_cdf((@math.ln(x) - mu) / sigma, 0.0, 2.0)", desc: "lognormal_cdf doubles the gaussian scale" },
  { id: 'M206', file: 'stats/dist_lognormal.mbt', old: "  @math.exp(mu + sigma * gaussian_ppf(p, 0.0, 1.0))", new: "  @math.exp(mu + gaussian_ppf(p, 0.0, 1.0))", desc: "lognormal_ppf drops the sigma scaling" },
  { id: 'M207', file: 'stats/dist_lognormal.mbt', old: "  @math.exp(mu + sigma * gaussian_isf(p, 0.0, 1.0))", new: "  @math.exp(mu + sigma * gaussian_ppf(p, 0.0, 1.0))", desc: "lognormal_isf uses the lower-tail quantile" },
  { id: 'M208', file: 'stats/dist_lognormal.mbt', old: "  if x <= 0.0 {\n    return 0.0\n  }\n  @math.exp(lognormal_logpdf(x, mu, sigma))", new: "  if x <= 0.0 {\n    return 1.0\n  }\n  @math.exp(lognormal_logpdf(x, mu, sigma))", desc: "lognormal_pdf returns 1 outside the support" },
  { id: 'M209', file: 'stats/dist_lognormal.mbt', old: "  gaussian_sf((@math.ln(x) - mu) / sigma, 0.0, 1.0)", new: "  gaussian_cdf((@math.ln(x) - mu) / sigma, 0.0, 1.0)", desc: "lognormal_sf returns the lower tail" },
  { id: 'M210', file: 'stats/dist_poisson.mbt', old: "  -lambda_ + k * @math.ln(lambda_) - @maths.log_gamma(k + 1.0)", new: "  lambda_ + k * @math.ln(lambda_) - @maths.log_gamma(k + 1.0)", desc: "poisson_logpmf flips the lambda sign" },
  { id: 'M211', file: 'stats/dist_poisson.mbt', old: "  @maths.gamma_q(x.floor() + 1.0, lambda_)", new: "  @maths.gamma_p(x.floor() + 1.0, lambda_)", desc: "poisson_cdf returns the lower incomplete gamma" },
  { id: 'M212', file: 'stats/dist_poisson.mbt', old: "  @maths.gamma_p(x.floor() + 1.0, lambda_)", new: "  @maths.gamma_q(x.floor() + 1.0, lambda_)", desc: "poisson_sf returns the upper incomplete gamma" },
  { id: 'M214', file: 'stats/dist_poisson.mbt', old: "    if poisson_sf(k, lambda_) <= p {", new: "    if poisson_sf(k, lambda_) >= p {", desc: "poisson_isf bisects the tail in the wrong direction" },
  { id: 'M215', file: 'stats/dist_poisson.mbt', old: "  _poisson_isf_search(1.0 - p, lambda_)", new: "  _poisson_isf_search(p, lambda_)", desc: "poisson_ppf forgets the complement" },
  { id: 'M216', file: 'stats/dist_poisson.mbt', old: "  @maths.gamma_q(x.floor() + 1.0, lambda_)", new: "  @maths.gamma_q(x + 1.0, lambda_)", desc: "poisson_cdf ignores the floor" },
  { id: 'M217', file: 'stats/dist_binomial.mbt', old: "  k * @math.ln(p) +\n  (n - k) * @math.ln(1.0 - p)", new: "  (n - k) * @math.ln(p) +\n  k * @math.ln(1.0 - p)", desc: "binomial_logpmf swaps the success and failure counts" },
  { id: 'M218', file: 'stats/dist_binomial.mbt', old: "  @maths.beta_inc(n - k, k + 1.0, 1.0 - p)", new: "  @maths.beta_inc(k + 1.0, n - k, 1.0 - p)", desc: "binomial_cdf swaps the beta arguments" },
  { id: 'M219', file: 'stats/dist_binomial.mbt', old: "  @maths.beta_inc(k + 1.0, n - k, p)", new: "  @maths.beta_inc(k + 1.0, n - k, 1.0 - p)", desc: "binomial_sf forgets to mirror p" },
  { id: 'M220', file: 'stats/dist_binomial.mbt', old: "  if k >= n {\n    return 1.0\n  }\n  @maths.beta_inc(n - k, k + 1.0, 1.0 - p)", new: "  if k >= n {\n    return 0.0\n  }\n  @maths.beta_inc(n - k, k + 1.0, 1.0 - p)", desc: "binomial_cdf returns 0 at the top of the support" },
  { id: 'M221', file: 'stats/dist_binomial.mbt', old: "  if p == 0.0 {\n    if k == 0.0 {\n      return 0.0\n    }\n    return -1.0 / 0.0\n  }", new: "  if p == 0.0 {\n    if k == 0.0 {\n      return -1.0 / 0.0\n    }\n    return -1.0 / 0.0\n  }", desc: "binomial_logpmf kills the degenerate mass at p=0" },
  { id: 'M222', file: 'stats/dist_binomial.mbt', old: "    if binomial_cdf(k, n, p_param) >= p {", new: "    if binomial_cdf(k, n, p_param) <= p {", desc: "binomial_ppf bisects in the wrong direction" },
  { id: 'M223', file: 'stats/dist_geometric.mbt', old: "  k * @maths.log1p(-p) + @math.ln(p)", new: "  k * @maths.log1p(-p) - @math.ln(p)", desc: "geometric_logpmf flips the ln p sign" },
  { id: 'M224', file: 'stats/dist_geometric.mbt', old: "  -@maths.expm1((x.floor() + 1.0) * @maths.log1p(-p))", new: "  @maths.expm1((x.floor() + 1.0) * @maths.log1p(-p))", desc: "geometric_cdf drops the expm1 sign" },
  { id: 'M225', file: 'stats/dist_geometric.mbt', old: "  @math.exp((x.floor() + 1.0) * @maths.log1p(-p))", new: "  @math.exp((x.floor()) * @maths.log1p(-p))", desc: "geometric_sf exponent off by one" },
  { id: 'M226', file: 'stats/dist_geometric.mbt', old: "    if geometric_sf(k, p_param) <= p {", new: "    if geometric_sf(k, p_param) >= p {", desc: "geometric_isf bisects the tail in the wrong direction" },
  { id: 'M227', file: 'stats/dist_geometric.mbt', old: "  _geometric_isf_search(1.0 - p, p_param)", new: "  _geometric_isf_search(p, p_param)", desc: "geometric_ppf forgets the complement" },
  { id: 'M228', file: 'stats/dist_geometric.mbt', old: "@maths.expm1((x.floor() + 1.0) * @maths.log1p(-p))", new: "@maths.expm1((x + 1.0) * @maths.log1p(-p))", desc: "geometric_cdf ignores the floor" },
  { id: 'M229', file: 'stats/dist_geometric.mbt', old: "  if !(p > 0.0) || p > 1.0 {", new: "  if !(p > 0.0) {", desc: "geometric parameter guard drops p <= 1" },
  { id: 'M230', file: 'stats/dist_negbinomial.mbt', old: "  r * @math.ln(p) +\n  k * @maths.log1p(-p)", new: "  k * @math.ln(p) +\n  r * @maths.log1p(-p)", desc: "negbinomial_logpmf swaps the success rate and the failure count" },
  { id: 'M231', file: 'stats/dist_negbinomial.mbt', old: "  @maths.beta_inc(r, x.floor() + 1.0, p)", new: "  @maths.beta_inc(x.floor() + 1.0, r, p)", desc: "negbinomial_cdf swaps the beta arguments" },
  { id: 'M232', file: 'stats/dist_negbinomial.mbt', old: "  @maths.beta_inc(x.floor() + 1.0, r, 1.0 - p)", new: "  @maths.beta_inc(x.floor() + 1.0, r, p)", desc: "negbinomial_sf forgets to mirror p" },
  { id: 'M233', file: 'stats/dist_negbinomial.mbt', old: "    if negbinomial_sf(k, r, p_param) <= p {", new: "    if negbinomial_sf(k, r, p_param) >= p {", desc: "negbinomial_isf bisects the tail in the wrong direction" },
  { id: 'M234', file: 'stats/dist_negbinomial.mbt', old: "  _negbinomial_isf_search(1.0 - p, r, p_param)", new: "  _negbinomial_isf_search(p, r, p_param)", desc: "negbinomial_ppf forgets the complement" },
  { id: 'M235', file: 'stats/dist_negbinomial.mbt', old: "  @maths.beta_inc(r, x.floor() + 1.0, p)", new: "  @maths.beta_inc(r, x + 1.0, p)", desc: "negbinomial_cdf ignores the floor" },
  { id: 'M236', file: 'stats/dist_negbinomial.mbt', old: "  if p == 1.0 {\n    if k == 0.0 {\n      return 0.0\n    }\n    return -1.0 / 0.0\n  }\n  @maths.log_gamma(k + r) -", new: "  if p == 1.0 {\n    if k == 0.0 {\n      return -1.0 / 0.0\n    }\n    return -1.0 / 0.0\n  }\n  @maths.log_gamma(k + r) -", desc: "negbinomial_logpmf kills the degenerate mass at p=1" },
  { id: 'M237', file: 'stats/dist_negbinomial.mbt', old: "  if !(r > 0.0) || !(p > 0.0) || p > 1.0 {", new: "  if !(r > 0.0) || !(p > 0.0) {", desc: "negbinomial parameter guard drops p <= 1" },
  { id: 'M238', file: 'stats/dist_geometric.mbt', old: "  if p == 1.0 {\n    if k == 0.0 {\n      return 0.0\n    }\n    return -1.0 / 0.0\n  }\n  k * @maths.log1p(-p)", new: "  if p == 1.0 {\n    if k == 0.0 {\n      return -1.0 / 0.0\n    }\n    return -1.0 / 0.0\n  }\n  k * @maths.log1p(-p)", desc: "geometric_logpmf kills the degenerate mass at p=1" },
  { id: 'M239', file: 'stats/dist_discrete_uniform.mbt', old: "  if k < a || k > b || k != k.floor() {", new: "  if k < a || k != k.floor() {", desc: "discrete_uniform_logpmf accepts values above b" },
  { id: 'M240', file: 'stats/dist_discrete_uniform.mbt', old: "  -@math.ln(b - a + 1.0)", new: "  @math.ln(b - a + 1.0)", desc: "discrete_uniform_logpmf drops the minus sign" },
  { id: 'M241', file: 'stats/dist_discrete_uniform.mbt', old: "  (k - a + 1.0) / (b - a + 1.0)", new: "  (k - a) / (b - a + 1.0)", desc: "discrete_uniform_cdf counts from a instead of a - 1" },
  { id: 'M242', file: 'stats/dist_discrete_uniform.mbt', old: "  if k >= b {\n    return 1.0\n  }", new: "  if k >= b {\n    return 0.0\n  }", desc: "discrete_uniform_cdf returns 0 at the top of the support" },
  { id: 'M243', file: 'stats/dist_discrete_uniform.mbt', old: "  (b - k) / (b - a + 1.0)", new: "  (b - k + 1.0) / (b - a + 1.0)", desc: "discrete_uniform_sf off by one in the numerator" },
  { id: 'M244', file: 'stats/dist_discrete_uniform.mbt', old: "  a + (p * (b - a + 1.0)).ceil() - 1.0", new: "  a + (p * (b - a + 1.0)).ceil()", desc: "discrete_uniform_ppf forgets the -1" },
  { id: 'M245', file: 'stats/dist_discrete_uniform.mbt', old: "  (b - p * (b - a + 1.0)).ceil()", new: "  (b - p * (b - a + 1.0)).floor()", desc: "discrete_uniform_isf rounds the wrong way" },
  { id: 'M246', file: 'stats/dist_discrete_uniform.mbt', old: "  if a != a.floor() || b != b.floor() || a > b {", new: "  if a != a.floor() || b != b.floor() {", desc: "discrete_uniform guard drops a <= b" },
  { id: 'M247', file: 'stats/dist_hypergeometric.mbt', old: "  @maths.log_gamma(k_succ + 1.0) -\n  @maths.log_gamma(k + 1.0) -", new: "  @maths.log_gamma(k_succ + 1.0) +\n  @maths.log_gamma(k + 1.0) -", desc: "hypergeometric_logpmf flips the success-count term" },
  { id: 'M248', file: 'stats/dist_hypergeometric.mbt', old: "  @maths.log_gamma(n_draw - k + 1.0) -\n  @maths.log_gamma(n_pop - k_succ - n_draw + k + 1.0) -", new: "  @maths.log_gamma(n_draw + k + 1.0) -\n  @maths.log_gamma(n_pop - k_succ - n_draw + k + 1.0) -", desc: "hypergeometric_logpmf flips the draw-count sign" },
  { id: 'M249', file: 'stats/dist_hypergeometric.mbt', old: "  let k = x.floor()\n  if k >= hi {\n    return 1.0\n  }", new: "  let k = x.floor()\n  if k >= hi {\n    return 0.0\n  }", desc: "hypergeometric_cdf returns 0 at the top of the support" },
  { id: 'M250', file: 'stats/dist_hypergeometric.mbt', old: "  while j <= k {", new: "  while j < k {", desc: "hypergeometric_cdf drops the last term of the sum" },
  { id: 'M251', file: 'stats/dist_hypergeometric.mbt', old: "  while j > k {", new: "  while j >= k {", desc: "hypergeometric_sf includes the boundary term" },
  { id: 'M252', file: 'stats/dist_hypergeometric.mbt', old: "  if x < lo {\n    return 1.0\n  }", new: "  if x < lo {\n    return 0.0\n  }", desc: "hypergeometric_sf returns 0 below the support" },
  { id: 'M253', file: 'stats/dist_hypergeometric.mbt', old: "    if hypergeometric_cdf(k, n_pop, k_succ, n_draw) >= p {", new: "    if hypergeometric_cdf(k, n_pop, k_succ, n_draw) <= p {", desc: "hypergeometric_ppf bisects in the wrong direction" },
  { id: 'M254', file: 'stats/dist_hypergeometric.mbt', old: "    if hypergeometric_sf(k, n_pop, k_succ, n_draw) <= p {", new: "    if hypergeometric_sf(k, n_pop, k_succ, n_draw) >= p {", desc: "hypergeometric_isf bisects in the wrong direction" },
  { id: 'M255', file: 'stats/dist_hypergeometric.mbt', old: "  let v = n_draw - (n_pop - k_succ)\n  if v > 0.0 {\n    v\n  } else {\n    0.0\n  }", new: "  let v = n_draw - (n_pop - k_succ)\n  if v > 0.0 {\n    0.0\n  } else {\n    v\n  }", desc: "hypergeometric support lower bound inverted" },
  { id: 'M256', file: 'stats/dist_hypergeometric.mbt', old: "  if n_draw < k_succ {\n    n_draw\n  } else {\n    k_succ\n  }", new: "  if n_draw < k_succ {\n    k_succ\n  } else {\n    n_draw\n  }", desc: "hypergeometric support upper bound takes the max" },
  { id: 'M257', file: 'stats/dist_zipf.mbt', old: "  if k < 1.0 || k > n || k != k.floor() {", new: "  if k < 1.0 || k != k.floor() {", desc: "zipf_logpmf accepts values above N" },
  { id: 'M258', file: 'stats/dist_zipf.mbt', old: "  -s * @math.ln(k) - @math.ln(_zipf_norm(n, s))", new: "  -s * @math.ln(k) + @math.ln(_zipf_norm(n, s))", desc: "zipf_logpmf adds the normalizer instead of subtracting it" },
  { id: 'M259', file: 'stats/dist_zipf.mbt', old: "  _zipf_check(n, s, \"zipf_cdf\")\n  if x < 1.0 {\n    return 0.0\n  }", new: "  _zipf_check(n, s, \"zipf_cdf\")\n  if x < 1.0 {\n    return 1.0\n  }", desc: "zipf_cdf returns 1 below the support" },
  { id: 'M260', file: 'stats/dist_zipf.mbt', old: "  if k >= n {\n    return 1.0\n  }", new: "  if k >= n {\n    return 0.0\n  }", desc: "zipf_cdf returns 0 at the top of the support" },
  { id: 'M261', file: 'stats/dist_zipf.mbt', old: "  let mut j = k + 1.0\n  while j <= n {", new: "  let mut j = k\n  while j <= n {", desc: "zipf_sf includes the boundary term" },
  { id: 'M262', file: 'stats/dist_zipf.mbt', old: "  if k >= n {\n    return 0.0\n  }", new: "  if k >= n {\n    return 1.0\n  }", desc: "zipf_sf returns 1 at the top of the support" },
  { id: 'M263', file: 'stats/dist_zipf.mbt', old: "    if zipf_cdf(k, n, s) >= p {", new: "    if zipf_cdf(k, n, s) <= p {", desc: "zipf_ppf bisects in the wrong direction" },
  { id: 'M264', file: 'stats/dist_zipf.mbt', old: "    if zipf_sf(k, n, s) <= p {", new: "    if zipf_sf(k, n, s) >= p {", desc: "zipf_isf bisects in the wrong direction" },
  { id: 'M265', file: 'stats/dist_zipf.mbt', old: "  if n < 1.0 || n != n.floor() || !(s > 0.0) {", new: "  if n < 1.0 || n != n.floor() {", desc: "zipf guard drops s > 0" },
  { id: 'M266', file: 'stats/dist_beta_binomial.mbt', old: "  if k < 0.0 || k > n || k != k.floor() {", new: "  if k < 0.0 || k != k.floor() {", desc: "beta_binomial_logpmf accepts values above n" },
  { id: 'M267', file: 'stats/dist_beta_binomial.mbt', old: "  (@maths.log_gamma(a) + @maths.log_gamma(b) - @maths.log_gamma(a + b))", new: "  (@maths.log_gamma(a) + @maths.log_gamma(b) + @maths.log_gamma(a + b))", desc: "beta_binomial_logpmf flips the beta normalizer" },
  { id: 'M268', file: 'stats/dist_beta_binomial.mbt', old: "  _beta_binomial_check(n, a, b, \"beta_binomial_cdf\")\n  if x < 0.0 {\n    return 0.0\n  }", new: "  _beta_binomial_check(n, a, b, \"beta_binomial_cdf\")\n  if x < 0.0 {\n    return 1.0\n  }", desc: "beta_binomial_cdf returns 1 below the support" },
  { id: 'M269', file: 'stats/dist_beta_binomial.mbt', old: "  if k >= n {\n    return 1.0\n  }", new: "  if k >= n {\n    return 0.0\n  }", desc: "beta_binomial_cdf returns 0 at n" },
  { id: 'M270', file: 'stats/dist_beta_binomial.mbt', old: "  let mut j = n\n  while j > k {", new: "  let mut j = n - 1.0\n  while j > k {", desc: "beta_binomial_sf drops the last term of the tail" },
  { id: 'M271', file: 'stats/dist_beta_binomial.mbt', old: "  if k >= n {\n    return 0.0\n  }", new: "  if k >= n {\n    return 1.0\n  }", desc: "beta_binomial_sf returns 1 at n" },
  { id: 'M272', file: 'stats/dist_beta_binomial.mbt', old: "    if beta_binomial_cdf(k, n, a, b) >= p {", new: "    if beta_binomial_cdf(k, n, a, b) <= p {", desc: "beta_binomial_ppf bisects in the wrong direction" },
  { id: 'M273', file: 'stats/dist_beta_binomial.mbt', old: "    if beta_binomial_sf(k, n, a, b) <= p {", new: "    if beta_binomial_sf(k, n, a, b) >= p {", desc: "beta_binomial_isf bisects in the wrong direction" },
  { id: 'M274', file: 'stats/dist_beta_binomial.mbt', old: "  if n < 0.0 || n != n.floor() || !(a > 0.0) || !(b > 0.0) {", new: "  if n < 0.0 || n != n.floor() || !(b > 0.0) {", desc: "beta_binomial guard drops a > 0" },
  { id: 'M275', file: 'stats/dist_zipf_mandelbrot.mbt', old: "  if k < 1.0 || k > n || k != k.floor() {", new: "  if k < 1.0 || k != k.floor() {", desc: "zipf_mandelbrot_logpmf accepts values above N" },
  { id: 'M276', file: 'stats/dist_zipf_mandelbrot.mbt', old: "  -s * @math.ln(k + theta) - @math.ln(_zm_norm(n, s, theta))", new: "  -s * @math.ln(k + theta) + @math.ln(_zm_norm(n, s, theta))", desc: "zipf_mandelbrot_logpmf adds the normalizer" },
  { id: 'M277', file: 'stats/dist_zipf_mandelbrot.mbt', old: "  _zipf_mandelbrot_check(n, s, theta, \"zipf_mandelbrot_cdf\")\n  if x < 1.0 {\n    return 0.0\n  }", new: "  _zipf_mandelbrot_check(n, s, theta, \"zipf_mandelbrot_cdf\")\n  if x < 1.0 {\n    return 1.0\n  }", desc: "zipf_mandelbrot_cdf returns 1 below the support" },
  { id: 'M278', file: 'stats/dist_zipf_mandelbrot.mbt', old: "  if k >= n {\n    return 1.0\n  }", new: "  if k >= n {\n    return 0.0\n  }", desc: "zipf_mandelbrot_cdf returns 0 at N" },
  { id: 'M279', file: 'stats/dist_zipf_mandelbrot.mbt', old: "  let mut j = k + 1.0\n  while j <= n {", new: "  let mut j = k\n  while j <= n {", desc: "zipf_mandelbrot_sf includes the boundary term" },
  { id: 'M280', file: 'stats/dist_zipf_mandelbrot.mbt', old: "  if k >= n {\n    return 0.0\n  }", new: "  if k >= n {\n    return 1.0\n  }", desc: "zipf_mandelbrot_sf returns 1 at N" },
  { id: 'M281', file: 'stats/dist_zipf_mandelbrot.mbt', old: "    if zipf_mandelbrot_cdf(k, n, s, theta) >= p {", new: "    if zipf_mandelbrot_cdf(k, n, s, theta) <= p {", desc: "zipf_mandelbrot_ppf bisects in the wrong direction" },
  { id: 'M282', file: 'stats/dist_zipf_mandelbrot.mbt', old: "    if zipf_mandelbrot_sf(k, n, s, theta) <= p {", new: "    if zipf_mandelbrot_sf(k, n, s, theta) >= p {", desc: "zipf_mandelbrot_isf bisects in the wrong direction" },
  { id: 'M283', file: 'stats/dist_zipf_mandelbrot.mbt', old: "  if n < 1.0 || n != n.floor() || !(s > 0.0) || theta < 0.0 {", new: "  if n < 1.0 || n != n.floor() || !(s > 0.0) {", desc: "zipf_mandelbrot guard drops theta >= 0" },
  { id: 'M284', file: 'stats/dist_neg_hypergeometric.mbt', old: "  if k < 0.0 || k > hi || k != k.floor() {", new: "  if k < 0.0 || k != k.floor() {", desc: "neg_hypergeometric_logpmf accepts values above N - K" },
  { id: 'M285', file: 'stats/dist_neg_hypergeometric.mbt', old: "  @maths.log_gamma(k + r_stop) -\n  @maths.log_gamma(k + 1.0) -", new: "  @maths.log_gamma(k + r_stop) +\n  @maths.log_gamma(k + 1.0) -", desc: "neg_hypergeometric_logpmf flips the rising-factorial term" },
  { id: 'M286', file: 'stats/dist_neg_hypergeometric.mbt', old: "  _neg_hyper_check(n_pop, k_succ, r_stop, \"neg_hypergeometric_cdf\")\n  if x < 0.0 {\n    return 0.0\n  }", new: "  _neg_hyper_check(n_pop, k_succ, r_stop, \"neg_hypergeometric_cdf\")\n  if x < 0.0 {\n    return 1.0\n  }", desc: "neg_hypergeometric_cdf returns 1 below the support" },
  { id: 'M287', file: 'stats/dist_neg_hypergeometric.mbt', old: "  if k >= hi {\n    return 1.0\n  }", new: "  if k >= hi {\n    return 0.0\n  }", desc: "neg_hypergeometric_cdf returns 0 at N - K" },
  { id: 'M288', file: 'stats/dist_neg_hypergeometric.mbt', old: "  let mut j = hi\n  while j > k {", new: "  let mut j = hi - 1.0\n  while j > k {", desc: "neg_hypergeometric_sf drops the last term of the tail" },
  { id: 'M289', file: 'stats/dist_neg_hypergeometric.mbt', old: "  if k >= hi {\n    return 0.0\n  }", new: "  if k >= hi {\n    return 1.0\n  }", desc: "neg_hypergeometric_sf returns 1 at N - K" },
  { id: 'M290', file: 'stats/dist_neg_hypergeometric.mbt', old: "    if neg_hypergeometric_cdf(k, n_pop, k_succ, r_stop) >= p {", new: "    if neg_hypergeometric_cdf(k, n_pop, k_succ, r_stop) <= p {", desc: "neg_hypergeometric_ppf bisects in the wrong direction" },
  { id: 'M291', file: 'stats/dist_neg_hypergeometric.mbt', old: "    if neg_hypergeometric_sf(k, n_pop, k_succ, r_stop) <= p {", new: "    if neg_hypergeometric_sf(k, n_pop, k_succ, r_stop) >= p {", desc: "neg_hypergeometric_isf bisects in the wrong direction" },
  { id: 'M292', file: 'stats/dist_neg_hypergeometric.mbt', old: "    r_stop > k_succ ||\n    r_stop != r_stop.floor() {", new: "    r_stop != r_stop.floor() {", desc: "neg_hypergeometric guard drops r <= K" },
  { id: 'M293', file: 'stats/dist_laplace.mbt', old: "  if !(b > 0.0) {", new: "  if !(b >= 0.0) {", desc: "laplace guard accepts b = 0" },
  { id: 'M294', file: 'stats/dist_laplace.mbt', old: "  @math.exp(-(x - mu).abs() / b) / (2.0 * b)", new: "  @math.exp(-(x - mu).abs() / b) / b", desc: "laplace pdf drops the 1/2 normalizer" },
  { id: 'M295', file: 'stats/dist_laplace.mbt', old: "  -(x - mu).abs() / b - @math.ln(2.0 * b)", new: "  -(x - mu).abs() / b + @math.ln(2.0 * b)", desc: "laplace logpdf flips the normalizer sign" },
  { id: 'M296', file: 'stats/dist_laplace.mbt', old: "    1.0 - 0.5 * @math.exp(-u)", new: "    1.0 + 0.5 * @math.exp(-u)", desc: "laplace cdf right branch adds instead of subtracts" },
  { id: 'M297', file: 'stats/dist_laplace.mbt', old: "    -@math.ln(2.0) + u", new: "    -@math.ln(2.0) - u", desc: "laplace logcdf left branch flips u" },
  { id: 'M298', file: 'stats/dist_laplace.mbt', old: "    @maths.log1p(-0.5 * @math.exp(-u))", new: "    @maths.log1p(-@math.exp(-u))", desc: "laplace logcdf right branch drops the 1/2" },
  { id: 'M299', file: 'stats/dist_laplace.mbt', old: "    mu + b * @math.ln(2.0 * p)\n  } else {\n    mu - b * @math.ln(2.0 * (1.0 - p))", new: "    mu - b * @math.ln(2.0 * p)\n  } else {\n    mu - b * @math.ln(2.0 * (1.0 - p))", desc: "laplace ppf left branch flips the sign" },
  { id: 'M300', file: 'stats/dist_laplace.mbt', old: "    mu - b * @math.ln(2.0 * (1.0 - p))", new: "    mu - b * @math.ln(2.0 * p)", desc: "laplace ppf right branch drops 1 - p" },
  { id: 'M301', file: 'stats/dist_laplace.mbt', old: "  } else {\n    mu - b * @math.ln(2.0 * p)\n  }", new: "  } else {\n    mu + b * @math.ln(2.0 * p)\n  }", desc: "laplace isf left branch flips the sign" },
  { id: 'M302', file: 'stats/dist_triangular.mbt', old: "  if !(b > a) {", new: "  if !(b >= a) {", desc: "triangular guard accepts b = a" },
  { id: 'M303', file: 'stats/dist_triangular.mbt', old: "  if c < a || c > b {", new: "  if c < a {", desc: "triangular guard drops c <= b" },
  { id: 'M304', file: 'stats/dist_triangular.mbt', old: "      return 2.0 * (x - a) / (w * (c - a))", new: "      return (x - a) / (w * (c - a))", desc: "triangular pdf rising branch drops the 2" },
  { id: 'M305', file: 'stats/dist_triangular.mbt', old: "  2.0 * (b - x) / (w * (b - c))", new: "  2.0 * (b - x) / (w * (b - a))", desc: "triangular pdf falling branch uses the wrong width" },
  { id: 'M306', file: 'stats/dist_triangular.mbt', old: "    u * u / (w * (c - a))\n  } else {", new: "    u / (w * (c - a))\n  } else {", desc: "triangular cdf rising branch drops the square" },
  { id: 'M307', file: 'stats/dist_triangular.mbt', old: "    1.0 - u * u / (w * (b - c))\n  }\n}", new: "    1.0 + u * u / (w * (b - c))\n  }\n}", desc: "triangular cdf falling branch adds instead of subtracts" },
  { id: 'M308', file: 'stats/dist_triangular.mbt', old: "    u * u / (w * (b - c))\n  }\n}", new: "    u / (w * (b - c))\n  }\n}", desc: "triangular sf falling branch drops the square" },
  { id: 'M309', file: 'stats/dist_triangular.mbt', old: "    a + @maths.sqrt(p * w * (c - a))", new: "    b - @maths.sqrt(p * w * (c - a))", desc: "triangular ppf rising branch starts from b" },
  { id: 'M310', file: 'stats/dist_triangular.mbt', old: "    b - @maths.sqrt(p * w * (b - c))", new: "    b + @maths.sqrt(p * w * (b - c))", desc: "triangular isf falling branch adds the root" },
  { id: 'M311', file: 'stats/dist_inverse_gaussian.mbt', old: "  if !(mu > 0.0) {", new: "  if !(mu >= 0.0) {", desc: "inverse gaussian guard accepts mu = 0" },
  { id: 'M312', file: 'stats/dist_inverse_gaussian.mbt', old: "  if !(lambda > 0.0) {", new: "  if !(lambda >= 0.0) {", desc: "inverse gaussian guard accepts lambda = 0" },
  { id: 'M313', file: 'stats/dist_inverse_gaussian.mbt', old: "  _inverse_gaussian_check(mu, lambda, \"inverse_gaussian_pdf\")\n  if x <= 0.0 {", new: "  _inverse_gaussian_check(mu, lambda, \"inverse_gaussian_pdf\")\n  if x < 0.0 {", desc: "inverse gaussian pdf accepts x = 0" },
  { id: 'M314', file: 'stats/dist_inverse_gaussian.mbt', old: "@maths.sqrt(lambda / (2.0 * @core.pi * x * x * x)) *", new: "@maths.sqrt(lambda / (2.0 * @core.pi * x * x)) *", desc: "inverse gaussian pdf uses x^2 instead of x^3" },
  { id: 'M315', file: 'stats/dist_inverse_gaussian.mbt', old: "@math.exp(-lambda * d * d / (2.0 * mu * mu * x))", new: "@math.exp(-lambda * d * d / (mu * mu * x))", desc: "inverse gaussian pdf drops the 1/2 in the exponent" },
  { id: 'M316', file: 'stats/dist_inverse_gaussian.mbt', old: "0.5 * (@math.ln(lambda) - @math.ln(2.0 * @core.pi) - 3.0 * @math.ln(x)) -", new: "(@math.ln(lambda) - @math.ln(2.0 * @core.pi) - 3.0 * @math.ln(x)) -", desc: "inverse gaussian logpdf drops the 1/2 factor" },
  { id: 'M317', file: 'stats/dist_inverse_gaussian.mbt', old: "  gaussian_cdf(u, 0.0, 1.0) + _ig_second_term(x, mu, lambda)", new: "  gaussian_cdf(u, 0.0, 1.0) - _ig_second_term(x, mu, lambda)", desc: "inverse gaussian cdf subtracts the second term" },
  { id: 'M318', file: 'stats/dist_inverse_gaussian.mbt', old: "  gaussian_sf(u, 0.0, 1.0) - _ig_second_term(x, mu, lambda)", new: "  gaussian_sf(u, 0.0, 1.0) + _ig_second_term(x, mu, lambda)", desc: "inverse gaussian sf adds the second term" },
  { id: 'M319', file: 'stats/dist_inverse_gaussian.mbt', old: "    2.0 * lambda / mu + gaussian_logcdf(-v, 0.0, 1.0),", new: "    2.0 * lambda / mu + gaussian_logcdf(v, 0.0, 1.0),", desc: "inverse gaussian logcdf flips the second-term sign" },
  { id: 'M320', file: 'stats/dist_inverse_gaussian.mbt', old: "  m + @maths.log1p(@math.exp(-(a - b).abs()))", new: "  m - @maths.log1p(@math.exp(-(a - b).abs()))", desc: "inverse gaussian log-add subtracts the offset" },
  { id: 'M321', file: 'stats/dist_inverse_gaussian.mbt', old: "  let v = @maths.sqrt(lambda / x) * (x / mu + 1.0)\n  @math.exp(2.0 * lambda / mu + gaussian_logcdf(-v, 0.0, 1.0))", new: "  let v = @maths.sqrt(lambda / x) * (x / mu - 1.0)\n  @math.exp(2.0 * lambda / mu + gaussian_logcdf(-v, 0.0, 1.0))", desc: "inverse gaussian second term uses u instead of v" },
  { id: 'M322', file: 'stats/dist_inverse_gaussian.mbt', old: "  while k < 64 && inverse_gaussian_cdf(hi, mu, lambda) < p {", new: "  while k < 64 && inverse_gaussian_cdf(hi, mu, lambda) > p {", desc: "inverse gaussian ppf never widens the bracket" },
  { id: 'M323', file: 'stats/dist_inverse_gaussian.mbt', old: "    if inverse_gaussian_cdf(mid, mu, lambda) < p {", new: "    if inverse_gaussian_cdf(mid, mu, lambda) > p {", desc: "inverse gaussian ppf bisects in the wrong direction" },
  { id: 'M324', file: 'stats/dist_inverse_gaussian.mbt', old: "    if inverse_gaussian_sf(mid, mu, lambda) > p {", new: "    if inverse_gaussian_sf(mid, mu, lambda) < p {", desc: "inverse gaussian isf bisects in the wrong direction" },
  { id: 'M325', file: 'stats/dist_logistic.mbt', old: "  if !(s > 0.0) {", new: "  if !(s >= 0.0) {", desc: "logistic guard accepts s = 0" },
  { id: 'M326', file: 'stats/dist_logistic.mbt', old: "  e / (s * (1.0 + e) * (1.0 + e))", new: "  e / (s * (1.0 + e))", desc: "logistic pdf drops one denominator factor" },
  { id: 'M327', file: 'stats/dist_logistic.mbt', old: "  -z - @math.ln(s) - 2.0 * @maths.log1p(@math.exp(-z))", new: "  -z - @math.ln(s) - @maths.log1p(@math.exp(-z))", desc: "logistic logpdf drops the 2 multiplier" },
  { id: 'M328', file: 'stats/dist_logistic.mbt', old: "    let e = @math.exp(z)\n    e / (1.0 + e)", new: "    let e = @math.exp(z)\n    e / (1.0 - e)", desc: "logistic cdf left branch subtracts the denominator" },
  { id: 'M329', file: 'stats/dist_logistic.mbt', old: "    1.0 / (1.0 + @math.exp(-z))", new: "    1.0 / (1.0 + @math.exp(z))", desc: "logistic cdf right branch flips the exponent" },
  { id: 'M330', file: 'stats/dist_logistic.mbt', old: "    let e = @math.exp(-z)\n    e / (1.0 + e)", new: "    let e = @math.exp(-z)\n    e", desc: "logistic sf right branch drops the denominator" },
  { id: 'M331', file: 'stats/dist_pareto.mbt', old: '  if !(alpha > 0.0) {', new: '  if !(alpha >= 0.0) {', desc: 'pareto guard accepts alpha = 0' },
  { id: 'M332', file: 'stats/dist_pareto.mbt', old: '  if !(xm > 0.0) {', new: '  if !(xm >= 0.0) {', desc: 'pareto guard accepts xm = 0' },
  { id: 'M333', file: 'stats/dist_pareto.mbt', old: '    alpha * @maths.pow(xm / x, alpha) / x', new: '    alpha * @maths.pow(x / xm, alpha) / x', desc: 'pareto pdf inverts the support ratio' },
  { id: 'M334', file: 'stats/dist_pareto.mbt', old: '    @math.ln(alpha) + alpha * (@math.ln(xm) - @math.ln(x)) - @math.ln(x)', new: '    @math.ln(alpha) + alpha * (@math.ln(xm) - @math.ln(x)) + @math.ln(x)', desc: 'pareto logpdf flips the sign of the last term' },
  { id: 'M335', file: 'stats/dist_pareto.mbt', old: '    -@maths.expm1(-alpha * @math.ln(x / xm))', new: '    -@maths.expm1(alpha * @math.ln(x / xm))', desc: 'pareto cdf drops the minus inside expm1' },
  { id: 'M336', file: 'stats/dist_pareto.mbt', old: '    @maths.log1p(-@math.exp(-alpha * @math.ln(x / xm)))', new: '    @maths.log1p(@math.exp(-alpha * @math.ln(x / xm)))', desc: 'pareto logcdf adds the exponential instead of subtracting' },
  { id: 'M337', file: 'stats/dist_pareto.mbt', old: '    @math.exp(-alpha * @math.ln(x / xm))', new: '    @math.exp(-alpha * @math.ln(xm / x))', desc: 'pareto sf inverts the support ratio' },
  { id: 'M338', file: 'stats/dist_pareto.mbt', old: '    -alpha * @math.ln(x / xm)', new: '    -alpha * @math.ln(xm / x)', desc: 'pareto logsf inverts the support ratio' },
  { id: 'M339', file: 'stats/dist_pareto.mbt', old: '  xm * @math.exp(-@maths.log1p(-p) / alpha)', new: '  xm * @math.exp(-@maths.log1p(-p) * alpha)', desc: 'pareto ppf multiplies by alpha instead of dividing' },
  { id: 'M340', file: 'stats/dist_pareto.mbt', old: '  xm * @math.exp(-@math.ln(p) / alpha)', new: '  xm * @math.exp(@math.ln(p) / alpha)', desc: 'pareto isf flips the sign of ln p' },
  { id: 'M341', file: 'stats/dist_pareto.mbt', old: '  if p < 0.0 || p > 1.0 {\n    raise @core.OwlError::InvalidArgument("pareto_isf: p must be inside [0, 1]")', new: '  if p < 0.0 {\n    raise @core.OwlError::InvalidArgument("pareto_isf: p must be inside [0, 1]")', desc: 'pareto isf upper probability bound dropped' },
  { id: 'M342', file: 'stats/dist_rayleigh.mbt', old: '  if !(sigma > 0.0) {', new: '  if !(sigma >= 0.0) {', desc: 'rayleigh guard accepts sigma = 0' },
  { id: 'M343', file: 'stats/dist_rayleigh.mbt', old: '  x / s2 * @math.exp(-(x * x) / (2.0 * s2))', new: '  x / s2 * @math.exp(-(x * x) / s2)', desc: 'rayleigh pdf drops the 2 in the exponent' },
  { id: 'M344', file: 'stats/dist_rayleigh.mbt', old: '  x / s2 * @math.exp(-(x * x) / (2.0 * s2))', new: '  x / sigma * @math.exp(-(x * x) / (2.0 * s2))', desc: 'rayleigh pdf divides by sigma instead of sigma squared' },
  { id: 'M345', file: 'stats/dist_rayleigh.mbt', old: '  @math.ln(x) - 2.0 * @math.ln(sigma) - x * x / (2.0 * sigma * sigma)', new: '  @math.ln(x) - @math.ln(sigma) - (x * x) / (2.0 * sigma * sigma)', desc: 'rayleigh logpdf drops the 2 on ln sigma' },
  { id: 'M346', file: 'stats/dist_rayleigh.mbt', old: '  @math.ln(x) - 2.0 * @math.ln(sigma) - x * x / (2.0 * sigma * sigma)', new: '  @math.ln(x) - 2.0 * @math.ln(sigma) - (x * x) / (sigma * sigma)', desc: 'rayleigh logpdf drops the 2 in the exponent' },
  { id: 'M347', file: 'stats/dist_rayleigh.mbt', old: '  -@maths.expm1(-(x * x) / (2.0 * sigma * sigma))', new: '  -@maths.expm1((x * x) / (2.0 * sigma * sigma))', desc: 'rayleigh cdf drops the minus inside expm1' },
  { id: 'M348', file: 'stats/dist_rayleigh.mbt', old: '  @math.exp(-(x * x) / (2.0 * sigma * sigma))', new: '  @math.exp(-(x * x) / (sigma * sigma))', desc: 'rayleigh sf drops the 2 in the exponent' },
  { id: 'M349', file: 'stats/dist_rayleigh.mbt', old: '  sigma * @maths.sqrt(-2.0 * @maths.log1p(-p))', new: '  sigma * @maths.sqrt(-2.0 * @maths.log1p(p))', desc: 'rayleigh ppf passes p instead of -p to log1p' },
  { id: 'M350', file: 'stats/dist_rayleigh.mbt', old: '  sigma * @maths.sqrt(-2.0 * @math.ln(p))', new: '  sigma * @maths.sqrt(2.0 * @math.ln(p))', desc: 'rayleigh isf drops the minus on ln p' },
  { id: 'M351', file: 'stats/dist_rayleigh.mbt', old: '  if p < 0.0 || p > 1.0 {\n    raise @core.OwlError::InvalidArgument(\n      "rayleigh_isf: p must be inside [0, 1]",\n    )', new: '  if p < 0.0 {\n    raise @core.OwlError::InvalidArgument(\n      "rayleigh_isf: p must be inside [0, 1]",\n    )', desc: 'rayleigh isf upper probability bound dropped' },
  { id: 'M352', file: 'stats/dist_weibull.mbt', old: '  if !(k > 0.0) {', new: '  if !(k >= 0.0) {', desc: 'weibull guard accepts k = 0' },
  { id: 'M353', file: 'stats/dist_weibull.mbt', old: '  if !(lambda > 0.0) {', new: '  if !(lambda >= 0.0) {', desc: 'weibull guard accepts lambda = 0' },
  { id: 'M354', file: 'stats/dist_weibull.mbt', old: '  k / lambda * @maths.pow(r, k - 1.0) * @math.exp(-@maths.pow(r, k))', new: '  k / lambda * @maths.pow(r, k) * @math.exp(-@maths.pow(r, k))', desc: 'weibull pdf drops the k - 1 exponent' },
  { id: 'M355', file: 'stats/dist_weibull.mbt', old: '  @math.ln(k / lambda) + (k - 1.0) * @math.ln(r) - @maths.pow(r, k)', new: '  @math.ln(k / lambda) + k * @math.ln(r) - @maths.pow(r, k)', desc: 'weibull logpdf uses k instead of k - 1' },
  { id: 'M356', file: 'stats/dist_weibull.mbt', old: '  -@maths.expm1(-@maths.pow(x / lambda, k))', new: '  -@maths.expm1(@maths.pow(x / lambda, k))', desc: 'weibull cdf drops the minus inside expm1' },
  { id: 'M357', file: 'stats/dist_weibull.mbt', old: '  @maths.log1p(-@math.exp(-@maths.pow(x / lambda, k)))', new: '  @maths.log1p(@math.exp(-@maths.pow(x / lambda, k)))', desc: 'weibull logcdf adds the exponential instead of subtracting' },
  { id: 'M358', file: 'stats/dist_weibull.mbt', old: '  @math.exp(-@maths.pow(x / lambda, k))', new: '  @math.exp(-@maths.pow(x / lambda, k - 1.0))', desc: 'weibull sf uses the k - 1 power' },
  { id: 'M359', file: 'stats/dist_weibull.mbt', old: '  -@maths.pow(x / lambda, k)', new: '  -@maths.pow(x / lambda, k - 1.0)', desc: 'weibull logsf uses the k - 1 power' },
  { id: 'M360', file: 'stats/dist_weibull.mbt', old: '  lambda * @maths.pow(-@maths.log1p(-p), 1.0 / k)', new: '  lambda * @maths.pow(-@maths.log1p(-p), k)', desc: 'weibull ppf multiplies by k instead of taking the 1 / k power' },
  { id: 'M361', file: 'stats/dist_weibull.mbt', old: '  lambda * @maths.pow(-@math.ln(p), 1.0 / k)', new: '  lambda * @maths.pow(@math.ln(p), 1.0 / k)', desc: 'weibull isf drops the minus on ln p' },
  { id: 'M362', file: 'stats/dist_weibull.mbt', old: '  if p < 0.0 || p > 1.0 {\n    raise @core.OwlError::InvalidArgument(\n      "weibull_isf: p must be inside [0, 1]",\n    )', new: '  if p < 0.0 {\n    raise @core.OwlError::InvalidArgument(\n      "weibull_isf: p must be inside [0, 1]",\n    )', desc: 'weibull isf upper probability bound dropped' },
  { id: 'M363', file: 'stats/dist_gumbel.mbt', old: '  @math.ln(-@maths.expm1(-u))', new: '  @math.ln(@maths.expm1(-u))', desc: 'gumbel log1mexp drops the sign flip' },
  { id: 'M364', file: 'stats/dist_gumbel.mbt', old: '  if !(beta > 0.0) {', new: '  if !(beta >= 0.0) {', desc: 'gumbel guard accepts beta = 0' },
  { id: 'M365', file: 'stats/dist_gumbel.mbt', old: '  u * @math.exp(-u) / beta', new: '  u * @math.exp(-u)', desc: 'gumbel pdf drops the scale division' },
  { id: 'M366', file: 'stats/dist_gumbel.mbt', old: '  -(z + @math.exp(-z)) - @math.ln(beta)', new: '  -(z + @math.exp(-z)) + @math.ln(beta)', desc: 'gumbel logpdf flips the scale term' },
  { id: 'M367', file: 'stats/dist_gumbel.mbt', old: '  @math.exp(-@math.exp(-(x - mu) / beta))', new: '  @math.exp(@math.exp(-(x - mu) / beta))', desc: 'gumbel cdf flips the inner exponent sign' },
  { id: 'M368', file: 'stats/dist_gumbel.mbt', old: '  -@math.exp(-(x - mu) / beta)', new: '  @math.exp(-(x - mu) / beta)', desc: 'gumbel logcdf drops the minus on u' },
  { id: 'M369', file: 'stats/dist_gumbel.mbt', old: '  -@maths.expm1(-@math.exp(-(x - mu) / beta))', new: '  -@maths.expm1(@math.exp(-(x - mu) / beta))', desc: 'gumbel sf drops the minus inside expm1' },
  { id: 'M370', file: 'stats/dist_gumbel.mbt', old: '  mu - beta * @math.ln(-@math.ln(p))', new: '  mu + beta * @math.ln(-@math.ln(p))', desc: 'gumbel ppf flips the location offset' },
  { id: 'M371', file: 'stats/dist_gumbel.mbt', old: '  mu - beta * @math.ln(-@maths.log1p(-p))', new: '  mu - beta * @math.ln(-@maths.log1p(p))', desc: 'gumbel isf passes p instead of -p to log1p' },
  { id: 'M372', file: 'stats/dist_kumaraswamy.mbt', old: '@maths.pow(t, a - 1.0)', new: '@maths.pow(t, a + 1.0)', desc: 'kumaraswamy pdf shifts the density exponent' },
  { id: 'M373', file: 'stats/dist_kumaraswamy.mbt', old: '  (a - 1.0) * @math.ln(t) +', new: '  (a + 1.0) * @math.ln(t) +', desc: 'kumaraswamy logpdf shifts the ln x coefficient' },
  { id: 'M374', file: 'stats/dist_kumaraswamy.mbt', old: '  (b - 1.0) * @maths.log1p(-@maths.pow(t, a))', new: '  (b - 1.0) * @maths.log1p(@maths.pow(t, a))', desc: 'kumaraswamy logpdf drops the minus inside log1p' },
  { id: 'M375', file: 'stats/dist_kumaraswamy.mbt', old: '  -@maths.expm1(b * @maths.log1p(-@maths.pow(t, a)))', new: '  @maths.expm1(b * @maths.log1p(-@maths.pow(t, a)))', desc: 'kumaraswamy cdf drops the leading minus' },
  { id: 'M376', file: 'stats/dist_kumaraswamy.mbt', old: '  @maths.log1p(-@math.exp(b * @maths.log1p(-@maths.pow(t, a))))', new: '  @maths.log1p(@math.exp(b * @maths.log1p(-@maths.pow(t, a))))', desc: 'kumaraswamy logcdf drops the minus inside log1p' },
  { id: 'M377', file: 'stats/dist_kumaraswamy.mbt', old: '\n  @math.exp(b * @maths.log1p(-@maths.pow(t, a)))', new: '\n  @math.exp(b * @maths.log1p(@maths.pow(t, a)))', desc: 'kumaraswamy sf drops the minus inside log1p' },
  { id: 'M378', file: 'stats/dist_kumaraswamy.mbt', old: '\n  b * @maths.log1p(-@maths.pow(t, a))', new: '\n  b * @maths.log1p(@maths.pow(t, a))', desc: 'kumaraswamy logsf drops the minus inside log1p' },
  { id: 'M379', file: 'stats/dist_kumaraswamy.mbt', old: '@maths.log1p(-p) / b), 1.0 / a)', new: '@maths.log1p(-p) / b), 1.0 * a)', desc: 'kumaraswamy ppf multiplies by a instead of dividing' },
  { id: 'M380', file: 'stats/dist_kumaraswamy.mbt', old: '@maths.pow(-@maths.expm1(@maths.log1p(-p) / b), 1.0 / a)', new: '@maths.pow(-@maths.expm1(@maths.log1p(p) / b), 1.0 / a)', desc: 'kumaraswamy ppf passes p instead of -p to log1p' },
  { id: 'M381', file: 'stats/dist_kumaraswamy.mbt', old: '@maths.pow(-@maths.expm1(@math.ln(p) / b), 1.0 / a)', new: '@maths.pow(-@maths.expm1(@math.ln(p) / b), 1.0 * a)', desc: 'kumaraswamy isf multiplies by a instead of dividing' },
  { id: 'M382', file: 'stats/dist_kumaraswamy.mbt', old: '  } else if x > 1.0 {', new: '  } else if x > 2.0 {', desc: 'kumaraswamy clamp stops clipping above one' },
  { id: 'M383', file: 'stats/dist_frechet.mbt', old: '  alpha / s * @maths.pow(r, -1.0 - alpha)', new: '  alpha / s * @maths.pow(r, -1.0 + alpha)', desc: 'frechet pdf flips the r exponent' },
  { id: 'M384', file: 'stats/dist_frechet.mbt', old: '@math.exp(-@maths.pow(r, -alpha))', new: '@math.exp(@maths.pow(r, -alpha))', desc: 'frechet pdf drops the minus inside exp' },
  { id: 'M385', file: 'stats/dist_frechet.mbt', old: '  @math.ln(alpha / s) - (1.0 + alpha) * @math.ln(r)', new: '  @math.ln(alpha / s) - (1.0 - alpha) * @math.ln(r)', desc: 'frechet logpdf flips the ln x coefficient' },
  { id: 'M386', file: 'stats/dist_frechet.mbt', old: '  @math.exp(-@maths.pow(x / s, -alpha))', new: '  @math.exp(-@maths.pow(x / s, alpha))', desc: 'frechet cdf drops the exponent minus' },
  { id: 'M387', file: 'stats/dist_frechet.mbt', old: '  -@maths.pow(x / s, -alpha)', new: '  @maths.pow(x / s, -alpha)', desc: 'frechet logcdf drops the leading minus' },
  { id: 'M388', file: 'stats/dist_frechet.mbt', old: '  -@maths.expm1(-@maths.pow(x / s, -alpha))', new: '  -@maths.expm1(@maths.pow(x / s, -alpha))', desc: 'frechet sf drops the minus inside expm1' },
  { id: 'M389', file: 'stats/dist_frechet.mbt', old: '  @math.ln(-@maths.expm1(-@maths.pow(x / s, -alpha)))', new: '  @math.ln(-@maths.expm1(@maths.pow(x / s, -alpha)))', desc: 'frechet logsf drops the minus inside expm1' },
  { id: 'M390', file: 'stats/dist_frechet.mbt', old: '  s * @maths.pow(-@math.ln(p), -1.0 / alpha)', new: '  s * @maths.pow(@math.ln(p), -1.0 / alpha)', desc: 'frechet ppf drops the minus on ln p' },
  { id: 'M391', file: 'stats/dist_frechet.mbt', old: '  s * @maths.pow(-@maths.log1p(-p), -1.0 / alpha)', new: '  s * @maths.pow(-@maths.log1p(p), -1.0 / alpha)', desc: 'frechet isf passes p instead of -p to log1p' },
  { id: 'M392', file: 'stats/dist_frechet.mbt', old: '  alpha / s * @maths.pow', new: '  alpha * s * @maths.pow', desc: 'frechet pdf multiplies by s instead of dividing' },
  { id: 'M393', file: 'stats/dist_lomax.mbt', old: '  alpha / lambda * @math.exp(-(alpha + 1.0) * l)', new: '  alpha / lambda * @math.exp((alpha + 1.0) * l)', desc: 'lomax pdf drops the minus on the exponent' },
  { id: 'M394', file: 'stats/dist_lomax.mbt', old: '  alpha / lambda * @math.exp', new: '  alpha * lambda * @math.exp', desc: 'lomax pdf multiplies by lambda instead of dividing' },
  { id: 'M395', file: 'stats/dist_lomax.mbt', old: '@math.ln(alpha / lambda) - (alpha + 1.0) * l', new: '@math.ln(alpha / lambda) + (alpha + 1.0) * l', desc: 'lomax logpdf flips the log1p coefficient' },
  { id: 'M396', file: 'stats/dist_lomax.mbt', old: '  -@maths.expm1(-alpha * @maths.log1p(_lomax_clamp(x) / lambda))', new: '  @maths.expm1(-alpha * @maths.log1p(_lomax_clamp(x) / lambda))', desc: 'lomax cdf drops the leading minus' },
  { id: 'M397', file: 'stats/dist_lomax.mbt', old: '  @math.ln(-@maths.expm1(-alpha * @maths.log1p(_lomax_clamp(x) / lambda)))', new: '  @math.ln(@maths.expm1(-alpha * @maths.log1p(_lomax_clamp(x) / lambda)))', desc: 'lomax logcdf drops the minus inside ln' },
  { id: 'M398', file: 'stats/dist_lomax.mbt', old: '  @math.exp(-alpha * @maths.log1p(_lomax_clamp(x) / lambda))', new: '  @math.exp(alpha * @maths.log1p(_lomax_clamp(x) / lambda))', desc: 'lomax sf drops the minus on the exponent' },
  { id: 'M399', file: 'stats/dist_lomax.mbt', old: '  -alpha * @maths.log1p(_lomax_clamp(x) / lambda)', new: '  alpha * @maths.log1p(_lomax_clamp(x) / lambda)', desc: 'lomax logsf drops the leading minus' },
  { id: 'M400', file: 'stats/dist_lomax.mbt', old: 'lambda * @maths.expm1(-@maths.log1p(-p) / alpha)', new: 'lambda * @maths.expm1(-@maths.log1p(p) / alpha)', desc: 'lomax ppf passes p instead of -p to log1p' },
  { id: 'M401', file: 'stats/dist_lomax.mbt', old: 'expm1(-@maths.log1p(-p) / alpha)', new: 'expm1(-@maths.log1p(-p) * alpha)', desc: 'lomax ppf multiplies by alpha instead of dividing' },
  { id: 'M402', file: 'stats/dist_lomax.mbt', old: 'lambda * @maths.expm1(-@math.ln(p) / alpha)', new: 'lambda * @maths.expm1(-@math.ln(p) * alpha)', desc: 'lomax isf multiplies by alpha instead of dividing' },
  { id: 'M403', file: 'stats/dist_lomax.mbt', old: '  if x < 0.0 {', new: '  if x < -1.0 {', desc: 'lomax clamp stops clipping below zero' },
  { id: 'M404', file: 'stats/dist_log_logistic.mbt', old: 'beta / alpha * @maths.pow(r, beta - 1.0)', new: 'beta / alpha * @maths.pow(r, beta + 1.0)', desc: 'log-logistic pdf shifts the density exponent' },
  { id: 'M405', file: 'stats/dist_log_logistic.mbt', old: '@maths.pow(1.0 + z, 2.0)', new: '@maths.pow(1.0 + z, 1.0)', desc: 'log-logistic pdf squares the denominator only once' },
  { id: 'M406', file: 'stats/dist_log_logistic.mbt', old: '(beta - 1.0) * @math.ln(r)', new: '(beta + 1.0) * @math.ln(r)', desc: 'log-logistic logpdf flips the ln r coefficient' },
  { id: 'M407', file: 'stats/dist_log_logistic.mbt', old: '- 2.0 * @maths.log1p(z)', new: '- 1.0 * @maths.log1p(z)', desc: 'log-logistic logpdf counts the log1p term once' },
  { id: 'M408', file: 'stats/dist_log_logistic.mbt', old: '  -@maths.expm1(-@maths.log1p(@maths.pow(r, beta)))', new: '  @maths.expm1(-@maths.log1p(@maths.pow(r, beta)))', desc: 'log-logistic cdf drops the leading minus' },
  { id: 'M409', file: 'stats/dist_log_logistic.mbt', old: '  -@maths.log1p(1.0 / @maths.pow(r, beta))', new: '  @maths.log1p(1.0 / @maths.pow(r, beta))', desc: 'log-logistic logcdf drops the leading minus' },
  { id: 'M410', file: 'stats/dist_log_logistic.mbt', old: '  @math.exp(-@maths.log1p(@maths.pow(r, beta)))', new: '  @math.exp(@maths.log1p(@maths.pow(r, beta)))', desc: 'log-logistic sf drops the minus on the exponent' },
  { id: 'M411', file: 'stats/dist_log_logistic.mbt', old: '  -@maths.log1p(@maths.pow(r, beta))', new: '  @maths.log1p(@maths.pow(r, beta))', desc: 'log-logistic logsf drops the leading minus' },
  { id: 'M412', file: 'stats/dist_log_logistic.mbt', old: '  alpha * @maths.pow(p / (1.0 - p), 1.0 / beta)', new: '  alpha * @maths.pow(p / (1.0 + p), 1.0 / beta)', desc: 'log-logistic ppf adds instead of subtracting in the odds' },
  { id: 'M413', file: 'stats/dist_log_logistic.mbt', old: '  alpha * @maths.pow((1.0 - p) / p, 1.0 / beta)', new: '  alpha * @maths.pow((1.0 - p) / p, 1.0 * beta)', desc: 'log-logistic isf multiplies by beta instead of dividing' },
  { id: 'M414', file: 'stats/dist_beta_prime.mbt', old: '@maths.pow(t, a - 1.0) * @maths.pow(1.0 + t, -(a + b))', new: '@maths.pow(t, a) * @maths.pow(1.0 + t, -(a + b))', desc: 'beta prime pdf drops the exponent offset' },
  { id: 'M415', file: 'stats/dist_beta_prime.mbt', old: '/ @maths.beta(a, b)', new: '* @maths.beta(a, b)', desc: 'beta prime pdf multiplies by the beta normaliser' },
  { id: 'M416', file: 'stats/dist_beta_prime.mbt', old: '@maths.pow(1.0 + t, -(a + b)) / @maths.beta(a, b)', new: '@maths.pow(1.0 + t, a + b) / @maths.beta(a, b)', desc: 'beta prime pdf flips the tail exponent sign' },
  { id: 'M417', file: 'stats/dist_beta_prime.mbt', old: '  (a + b) * @maths.log1p(t) -', new: '  (a + b) * @maths.log1p(t) +', desc: 'beta prime logpdf adds instead of subtracting the tail term' },
  { id: 'M418', file: 'stats/dist_beta_prime.mbt', old: '-\n  _beta_prime_log_beta(a, b)', new: '+\n  _beta_prime_log_beta(a, b)', desc: 'beta prime logpdf adds instead of subtracting ln B' },
  { id: 'M419', file: 'stats/dist_beta_prime.mbt', old: '  @maths.beta_inc(a, b, t / (1.0 + t))', new: '  @maths.beta_inc(a, b, t / (2.0 + t))', desc: 'beta prime cdf uses the wrong odds map' },
  { id: 'M420', file: 'stats/dist_beta_prime.mbt', old: '  @maths.beta_inc(b, a, 1.0 / (1.0 + t))', new: '  @maths.beta_inc(b, a, 1.0 / (1.0 + 2.0 * t))', desc: 'beta prime sf uses the wrong odds map' },
  { id: 'M421', file: 'stats/dist_beta_prime.mbt', old: '  y / (1.0 - y)', new: '  y / (1.0 + y)', desc: 'beta prime ppf uses the wrong odds direction' },
  { id: 'M422', file: 'stats/dist_beta_prime.mbt', old: '  (1.0 - y) / y', new: '  (1.0 + y) / y', desc: 'beta prime isf uses the wrong odds direction' },
  { id: 'M423', file: 'stats/dist_beta_prime.mbt', old: '  @math.ln(@maths.beta_inc(a, b, t / (1.0 + t)))', new: '  -@math.ln(@maths.beta_inc(a, b, t / (1.0 + t)))', desc: 'beta prime logcdf drops the sign' },
  { id: 'M424', file: 'stats/dist_beta_prime.mbt', old: '  if x < 0.0 {', new: '  if x < -10.0 {', desc: 'beta prime clamp lets negative support through' },
  { id: 'M425', file: 'stats/dist_gompertz.mbt', old: '  b / eta * @maths.expm1(', new: '  b * eta * @maths.expm1(', desc: 'gompertz k multiplies instead of dividing by eta' },
  { id: 'M426', file: 'stats/dist_gompertz.mbt', old: '@maths.expm1(eta * _gompertz_clamp(x))', new: '@maths.expm1(eta + _gompertz_clamp(x))', desc: 'gompertz k adds eta instead of scaling x' },
  { id: 'M427', file: 'stats/dist_gompertz.mbt', old: '  b * @math.exp(eta * t - _gompertz_k(t, eta, b))', new: '  b * @math.exp(eta * t + _gompertz_k(t, eta, b))', desc: 'gompertz pdf adds the cumulative hazard' },
  { id: 'M428', file: 'stats/dist_gompertz.mbt', old: '  b * @math.exp(eta * t - _gompertz_k(t, eta, b))', new: '  @math.exp(eta * t - _gompertz_k(t, eta, b))', desc: 'gompertz pdf drops the scale factor b' },
  { id: 'M429', file: 'stats/dist_gompertz.mbt', old: '  @math.ln(b) + eta * t - _gompertz_k(t, eta, b)', new: '  @math.ln(eta) + eta * t - _gompertz_k(t, eta, b)', desc: 'gompertz logpdf takes ln eta instead of ln b' },
  { id: 'M430', file: 'stats/dist_gompertz.mbt', old: '  @math.ln(b) + eta * t - _gompertz_k(t, eta, b)', new: '  @math.ln(b) + eta * t + _gompertz_k(t, eta, b)', desc: 'gompertz logpdf adds the cumulative hazard' },
  { id: 'M431', file: 'stats/dist_gompertz.mbt', old: '  -@maths.expm1(-_gompertz_k(x, eta, b))', new: '  @maths.expm1(-_gompertz_k(x, eta, b))', desc: 'gompertz cdf drops the leading minus' },
  { id: 'M432', file: 'stats/dist_gompertz.mbt', old: '  @math.ln(-@maths.expm1(-_gompertz_k(x, eta, b)))', new: '  @math.ln(@maths.expm1(-_gompertz_k(x, eta, b)))', desc: 'gompertz logcdf drops the inner minus' },
  { id: 'M433', file: 'stats/dist_gompertz.mbt', old: '  @math.exp(-_gompertz_k(x, eta, b))', new: '  @math.exp(_gompertz_k(x, eta, b))', desc: 'gompertz sf drops the minus on the hazard' },
  { id: 'M434', file: 'stats/dist_gompertz.mbt', old: '  -_gompertz_k(x, eta, b)', new: '  _gompertz_k(x, eta, b)', desc: 'gompertz logsf drops the minus on the hazard' },
  { id: 'M435', file: 'stats/dist_gompertz.mbt', old: '  @maths.log1p(-eta / b * @maths.log1p(-p)) / eta', new: '  @maths.log1p(eta / b * @maths.log1p(-p)) / eta', desc: 'gompertz ppf flips the eta / b sign' },
  { id: 'M436', file: 'stats/dist_gompertz.mbt', old: '  @maths.log1p(-eta / b * @math.ln(p)) / eta', new: '  @maths.log1p(-eta / b * @math.ln(1.0 - p)) / eta', desc: 'gompertz isf takes ln(1 - p) instead of ln p' },
  { id: 'M437', file: 'stats/dist_gompertz.mbt', old: '  if x < 0.0 {', new: '  if x < -5.0 {', desc: 'gompertz clamp lets negative support through' },
  { id: 'M438', file: 'stats/dist_half_logistic.mbt', old: '  2.0 * e / (sigma * (1.0 + e) * (1.0 + e))', new: '  2.0 * e / (sigma * (1.0 + e))', desc: 'half-logistic pdf keeps only one denominator factor' },
  { id: 'M439', file: 'stats/dist_half_logistic.mbt', old: '  2.0 * e / (sigma * (1.0 + e) * (1.0 + e))', new: '  e / (sigma * (1.0 + e) * (1.0 + e))', desc: 'half-logistic pdf drops the normalising 2' },
  { id: 'M440', file: 'stats/dist_half_logistic.mbt', old: '  @math.ln(2.0) - @math.ln(sigma) - u - 2.0 * @maths.log1p', new: '  @math.ln(2.0) + @math.ln(sigma) - u - 2.0 * @maths.log1p', desc: 'half-logistic logpdf adds ln sigma instead of subtracting' },
  { id: 'M441', file: 'stats/dist_half_logistic.mbt', old: '  @math.ln(2.0) - @math.ln(sigma) - u - 2.0 * @maths.log1p', new: '  @math.ln(2.0) - @math.ln(sigma) - u - @maths.log1p', desc: 'half-logistic logpdf halves the log1p weight' },
  { id: 'M442', file: 'stats/dist_half_logistic.mbt', old: '  -@maths.expm1(@math.ln(2.0) - u - @maths.log1p(@math.exp(-u)))', new: '  -@maths.expm1(@math.ln(2.0) - u + @maths.log1p(@math.exp(-u)))', desc: 'half-logistic cdf adds instead of subtracting log1p' },
  { id: 'M443', file: 'stats/dist_half_logistic.mbt', old: '  @math.ln(-@maths.expm1(@math.ln(2.0) - u - @maths.log1p(@math.exp(-u))))', new: '  @math.ln(@maths.expm1(@math.ln(2.0) - u - @maths.log1p(@math.exp(-u))))', desc: 'half-logistic logcdf drops the inner minus' },
  { id: 'M444', file: 'stats/dist_half_logistic.mbt', old: '  2.0 * e / (1.0 + e)', new: '  e / (1.0 + e)', desc: 'half-logistic sf drops the normalising 2' },
  { id: 'M445', file: 'stats/dist_half_logistic.mbt', old: '  @math.ln(2.0) - u - @maths.log1p(@math.exp(-u))', new: '  @math.ln(2.0) - u + @maths.log1p(@math.exp(-u))', desc: 'half-logistic logsf adds instead of subtracting log1p' },
  { id: 'M446', file: 'stats/dist_half_logistic.mbt', old: '  sigma * (@maths.log1p(p) - @maths.log1p(-p))', new: '  sigma * (@maths.log1p(p) + @maths.log1p(-p))', desc: 'half-logistic ppf adds instead of subtracting the two log1p' },
  { id: 'M447', file: 'stats/dist_half_logistic.mbt', old: '  sigma * (@math.ln(2.0 - p) - @math.ln(p))', new: '  sigma * (@math.ln(1.0 - p) - @math.ln(p))', desc: 'half-logistic isf reads ln(1 - p) instead of ln(2 - p)' },
  { id: 'M448', file: 'stats/dist_half_logistic.mbt', old: '  if x < 0.0 {', new: '  if x < -1.0 {', desc: 'half-logistic clamp lets negative support through' },
  { id: 'M449', file: 'stats/dist_half_logistic.mbt', old: 'sigma * (1.0 + e) * (1.0 + e)', new: '(1.0 + e) * (1.0 + e)', desc: 'half-logistic pdf drops the scale from the denominator' },
  { id: 'M450', file: 'stats/dist_log_uniform.mbt', old: '  1.0 / (x * @math.ln(b / a))', new: '  1.0 / @math.ln(b / a)', desc: 'log-uniform pdf drops the x in the denominator' },
  { id: 'M451', file: 'stats/dist_log_uniform.mbt', old: '  1.0 / (x * @math.ln(b / a))', new: '  1.0 / (x * @math.ln(b - a))', desc: 'log-uniform pdf uses ln(b - a) instead of ln(b / a)' },
  { id: 'M452', file: 'stats/dist_log_uniform.mbt', old: '  -@math.ln(x) - @math.ln(@math.ln(b / a))', new: '  -@math.ln(x) + @math.ln(@math.ln(b / a))', desc: 'log-uniform logpdf adds the normaliser' },
  { id: 'M453', file: 'stats/dist_log_uniform.mbt', old: '  @maths.log1p((x - a) / a) / @math.ln(b / a)', new: '  @maths.log1p((x - a) / a) * @math.ln(b / a)', desc: 'log-uniform cdf multiplies by ln(b / a)' },
  { id: 'M454', file: 'stats/dist_log_uniform.mbt', old: '  @math.ln(@maths.log1p((x - a) / a)) - @math.ln(@math.ln(b / a))', new: '  @math.ln(@maths.log1p((x - a) / a)) + @math.ln(@math.ln(b / a))', desc: 'log-uniform logcdf adds the normaliser' },
  { id: 'M455', file: 'stats/dist_log_uniform.mbt', old: '  @maths.log1p((b - x) / x) / @math.ln(b / a)', new: '  @maths.log1p((b - x) / b) / @math.ln(b / a)', desc: 'log-uniform sf normalises the gap by b' },
  { id: 'M456', file: 'stats/dist_log_uniform.mbt', old: '  @math.ln(@maths.log1p((b - x) / x)) - @math.ln(@math.ln(b / a))', new: '  @math.ln(@maths.log1p((b - x) / x)) + @math.ln(@math.ln(b / a))', desc: 'log-uniform logsf adds the normaliser' },
  { id: 'M457', file: 'stats/dist_log_uniform.mbt', old: '  a * @math.exp(p * @math.ln(b / a))', new: '  a * @math.exp(p + @math.ln(b / a))', desc: 'log-uniform ppf adds the log-ratio instead of scaling' },
  { id: 'M458', file: 'stats/dist_log_uniform.mbt', old: '  a * @math.exp(p * @math.ln(b / a))', new: '  b * @math.exp(p * @math.ln(b / a))', desc: 'log-uniform ppf anchors at b instead of a' },
  { id: 'M459', file: 'stats/dist_log_uniform.mbt', old: '  b * @math.exp(-p * @math.ln(b / a))', new: '  b * @math.exp(p * @math.ln(b / a))', desc: 'log-uniform isf drops the minus on the log-ratio' },
  { id: 'M460', file: 'stats/dist_log_uniform.mbt', old: '  if x <= a {\n    return -1.0 / 0.0\n  }', new: '  if x <= a {\n    return 0.0\n  }', desc: 'log-uniform logcdf returns 0 instead of -inf at the lower bound' },
  { id: 'M461', file: 'stats/dist_log_uniform.mbt', old: '  if x <= a {\n    return 1.0\n  }\n  if x >= b {\n    return 0.0\n  }', new: '  if x <= a {\n    return 1.0\n  }\n  if x >= b {\n    return 1.0\n  }', desc: 'log-uniform sf returns 1 at the upper bound' },
{ id: 'M463', file: 'stats/dist_half_normal.mbt', old: '  if x < 0.0 {\n    0.0\n  } else {\n    x\n  }', new: '  if x < 0.0 {\n    x\n  } else {\n    x\n  }', desc: 'half-normal clamp leaves negative inputs unchanged' },
{ id: 'M464', file: 'stats/dist_half_normal.mbt', old: '  _half_normal_sqrt_2pi_inv * @math.exp(-0.5 * u * u) / sigma', new: '  _half_normal_sqrt_2pi_inv * @math.exp(-0.5 * u * u)', desc: 'half-normal pdf drops the scale in the normaliser' },
{ id: 'M465', file: 'stats/dist_half_normal.mbt', old: '@math.exp(-0.5 * u * u) / sigma', new: '@math.exp(0.5 * u * u) / sigma', desc: 'half-normal pdf flips the sign of the exponent' },
{ id: 'M466', file: 'stats/dist_half_normal.mbt', old: '  _half_normal_ln_2pi_half - @math.ln(sigma) - 0.5 * u * u', new: '  _half_normal_ln_2pi_half - @math.ln(sigma) + 0.5 * u * u', desc: 'half-normal logpdf flips the sign of the quadratic term' },
{ id: 'M467', file: 'stats/dist_half_normal.mbt', old: '  @maths.erf(u / _half_normal_sqrt2)', new: '  @maths.erf(u)', desc: 'half-normal cdf drops the sqrt(2) scaling' },
{ id: 'M468', file: 'stats/dist_half_normal.mbt', old: '  @math.ln(@maths.erf(u / _half_normal_sqrt2))', new: '  @math.ln(@maths.erfc(u / _half_normal_sqrt2))', desc: 'half-normal logcdf uses the upper tail instead of the lower' },
{ id: 'M469', file: 'stats/dist_half_normal.mbt', old: '  @maths.erfc(u / _half_normal_sqrt2)', new: '  @maths.erfc(u)', desc: 'half-normal sf drops the sqrt(2) scaling' },
{ id: 'M470', file: 'stats/dist_half_normal.mbt', old: '  @math.ln(@maths.erfc(u / _half_normal_sqrt2))', new: '  @math.ln(@maths.erf(u / _half_normal_sqrt2))', desc: 'half-normal logsf uses the lower tail instead of the upper' },
{ id: 'M471', file: 'stats/dist_half_normal.mbt', old: '  -sigma * _gauss_ppf_std(0.5 * (1.0 - p))', new: '  sigma * _gauss_ppf_std(0.5 * (1.0 - p))', desc: 'half-normal ppf drops the sign flip of the lower quantile' },
{ id: 'M472', file: 'stats/dist_half_normal.mbt', old: '(0.5 * (1.0 - p))', new: '(0.5 * (1.0 + p))', desc: 'half-normal ppf feeds the wrong tail probability to the gaussian quantile' },
{ id: 'M473', file: 'stats/dist_half_normal.mbt', old: '  -sigma * _gauss_ppf_std(0.5 * p)', new: '  -sigma * _gauss_ppf_std(p)', desc: 'half-normal isf halves nothing before the gaussian quantile' },
{ id: 'M474', file: 'stats/dist_half_normal.mbt', old: '(0.5 * p)', new: '(0.5 * (1.0 - p))', desc: 'half-normal isf swaps its tail probability' },
{ id: 'M475', file: 'stats/dist_genpareto.mbt', old: '  x < 0.0\n}', new: '  x <= 0.0\n}', desc: 'genpareto treats the lower endpoint as outside the support' },
{ id: 'M476', file: 'stats/dist_genpareto.mbt', old: '    x > -sigma / xi', new: '    x > -sigma * xi', desc: 'genpareto computes the short-tail upper bound by multiplication' },
{ id: 'M477', file: 'stats/dist_genpareto.mbt', old: '  if xi == 0.0 {\n    -x / sigma', new: '  if xi == 0.0 {\n    x / sigma', desc: 'genpareto flips the sign of the exponential limit of H' },
{ id: 'M478', file: 'stats/dist_genpareto.mbt', old: '    -@maths.log1p(xi * x / sigma) / xi', new: '    -@maths.log1p(xi * x / sigma) * xi', desc: 'genpareto multiplies by xi instead of dividing in H' },
{ id: 'M479', file: 'stats/dist_genpareto.mbt', old: '    -@math.ln(u)', new: '    @math.ln(u)', desc: 'genpareto flips the sign of the exponential-limit quantile' },
{ id: 'M480', file: 'stats/dist_genpareto.mbt', old: '    @maths.expm1(-xi * @math.ln(u)) / xi', new: '    @maths.expm1(-xi * @math.ln(u)) * xi', desc: 'genpareto multiplies by xi instead of dividing in the quantile' },
{ id: 'M481', file: 'stats/dist_genpareto.mbt', old: '  @math.exp((xi + 1.0) * _genpareto_h(x, xi, sigma)) / sigma', new: '  @math.exp(xi * _genpareto_h(x, xi, sigma)) / sigma', desc: 'genpareto pdf drops the +1 in the tail exponent' },
{ id: 'M482', file: 'stats/dist_genpareto.mbt', old: '  (xi + 1.0) * _genpareto_h(x, xi, sigma) - @math.ln(sigma)', new: '  (xi + 1.0) * _genpareto_h(x, xi, sigma) + @math.ln(sigma)', desc: 'genpareto logpdf adds the log scale instead of subtracting it' },
{ id: 'M483', file: 'stats/dist_genpareto.mbt', old: '  -@maths.expm1(_genpareto_h(x, xi, sigma))', new: '  @maths.expm1(_genpareto_h(x, xi, sigma))', desc: 'genpareto cdf drops the sign flip of expm1' },
{ id: 'M484', file: 'stats/dist_genpareto.mbt', old: '  @math.ln(-@maths.expm1(_genpareto_h(x, xi, sigma)))', new: '  @math.ln(@maths.expm1(_genpareto_h(x, xi, sigma)))', desc: 'genpareto logcdf drops the sign flip before the log' },
{ id: 'M485', file: 'stats/dist_genpareto.mbt', old: '  @math.exp(_genpareto_h(x, xi, sigma))\n}', new: '  @math.exp(-_genpareto_h(x, xi, sigma))\n}', desc: 'genpareto sf uses the lower tail instead of the upper' },
{ id: 'M486', file: 'stats/dist_genpareto.mbt', old: '  _genpareto_h(x, xi, sigma)\n}', new: '  -_genpareto_h(x, xi, sigma)\n}', desc: 'genpareto logsf flips the sign of the log survival' },
{ id: 'M487', file: 'stats/dist_genpareto.mbt', old: '  if _genpareto_above(x, xi, sigma) {\n    return 1.0\n  }', new: '  if _genpareto_above(x, xi, sigma) {\n    return 0.0\n  }', desc: 'genpareto cdf returns 0 above the short-tail upper bound' },
{ id: 'M488', file: 'stats/dist_genpareto.mbt', old: '  if _genpareto_above(x, xi, sigma) {\n    return 0.0\n  }\n  @math.exp(_genpareto_h(x, xi, sigma))', new: '  if _genpareto_above(x, xi, sigma) {\n    return 1.0\n  }\n  @math.exp(_genpareto_h(x, xi, sigma))', desc: 'genpareto sf returns 1 above the short-tail upper bound' },
{ id: 'M489', file: 'stats/dist_genpareto.mbt', old: '  if _genpareto_above(x, xi, sigma) {\n    return -1.0 / 0.0\n  }\n  _genpareto_h(x, xi, sigma)', new: '  if _genpareto_above(x, xi, sigma) {\n    return 0.0\n  }\n  _genpareto_h(x, xi, sigma)', desc: 'genpareto logsf returns 0 above the short-tail upper bound' },
{ id: 'M490', file: 'stats/dist_genpareto.mbt', old: '  if _genpareto_below(x) {\n    return 0.0\n  }\n  if _genpareto_above(x, xi, sigma) {\n    return 0.0\n  }', new: '  if _genpareto_below(x) {\n    return 1.0\n  }\n  if _genpareto_above(x, xi, sigma) {\n    return 0.0\n  }', desc: 'genpareto pdf returns 1 below the support' },
{ id: 'M491', file: 'stats/dist_genpareto.mbt', old: '  if xi != xi {\n    raise @core.OwlError::InvalidArgument("\\{name}: xi must not be NaN")', new: '  if false {\n    raise @core.OwlError::InvalidArgument("\\{name}: xi must not be NaN")', desc: 'genpareto accepts a NaN shape' },
{ id: 'M492', file: 'stats/dist_maxwell.mbt', old: '  if x < 0.0 {\n    0.0\n  } else {\n    x\n  }', new: '  if x < 0.0 {\n    x\n  } else {\n    x\n  }', desc: 'maxwell clamp leaves negative inputs unchanged' },
{ id: 'M493', file: 'stats/dist_maxwell.mbt', old: '  _maxwell_sqrt_2_over_pi * s * s * @math.exp(-0.5 * s * s) / sigma', new: '  _maxwell_sqrt_2_over_pi * s * s * @math.exp(-0.5 * s * s)', desc: 'maxwell pdf drops the scale in the normaliser' },
{ id: 'M494', file: 'stats/dist_maxwell.mbt', old: '_maxwell_sqrt_2_over_pi * s * s * @math.exp', new: '_maxwell_sqrt_2_over_pi * s * @math.exp', desc: 'maxwell pdf squares nothing (uses s instead of s squared)' },
{ id: 'M495', file: 'stats/dist_maxwell.mbt', old: '@math.exp(-0.5 * s * s) / sigma', new: '@math.exp(0.5 * s * s) / sigma', desc: 'maxwell pdf flips the sign of the exponent' },
{ id: 'M496', file: 'stats/dist_maxwell.mbt', old: '  _maxwell_ln_2pi_half + 2.0 * @math.ln(s) - 0.5 * s * s - @math.ln(sigma)', new: '  _maxwell_ln_2pi_half - 2.0 * @math.ln(s) - 0.5 * s * s - @math.ln(sigma)', desc: 'maxwell logpdf flips the sign of the log term' },
{ id: 'M497', file: 'stats/dist_maxwell.mbt', old: '  _maxwell_ln_2pi_half + 2.0 * @math.ln(s) - 0.5 * s * s - @math.ln(sigma)', new: '  _maxwell_ln_2pi_half + 2.0 * @math.ln(s) + 0.5 * s * s - @math.ln(sigma)', desc: 'maxwell logpdf flips the sign of the quadratic term' },
{ id: 'M498', file: 'stats/dist_maxwell.mbt', old: '  gamma_cdf(s * s, 1.5, 2.0)', new: '  gamma_cdf(s, 1.5, 2.0)', desc: 'maxwell cdf feeds s instead of s squared to gamma' },
{ id: 'M499', file: 'stats/dist_maxwell.mbt', old: '  gamma_cdf(s * s, 1.5, 2.0)', new: '  gamma_cdf(s * s, 2.0, 2.0)', desc: 'maxwell cdf uses shape 2 instead of 3/2' },
{ id: 'M500', file: 'stats/dist_maxwell.mbt', old: '  gamma_sf(s * s, 1.5, 2.0)', new: '  gamma_cdf(s * s, 1.5, 2.0)', desc: 'maxwell sf uses the lower tail of gamma' },
{ id: 'M501', file: 'stats/dist_maxwell.mbt', old: '  sigma * @maths.sqrt(gamma_ppf(p, 1.5, 2.0))', new: '  @maths.sqrt(gamma_ppf(p, 1.5, 2.0))', desc: 'maxwell ppf drops the scale' },
{ id: 'M502', file: 'stats/dist_maxwell.mbt', old: '  sigma * @maths.sqrt(gamma_ppf(p, 1.5, 2.0))', new: '  sigma * gamma_ppf(p, 1.5, 2.0)', desc: 'maxwell ppf drops the square root' },
{ id: 'M503', file: 'stats/dist_maxwell.mbt', old: '  sigma * @maths.sqrt(gamma_isf(p, 1.5, 2.0))', new: '  sigma * @maths.sqrt(gamma_isf(1.0 - p, 1.5, 2.0))', desc: 'maxwell isf feeds the complementary probability' },
{ id: 'M504', file: 'stats/dist_maxwell.mbt', old: '  gamma_logsf(s * s, 1.5, 2.0)', new: '  gamma_logcdf(s * s, 1.5, 2.0)', desc: 'maxwell logsf uses the log lower tail of gamma' },
{ id: 'M505', file: 'stats/dist_log_cauchy.mbt', old: '    @math.atan(-1.0 / z) / _log_cauchy_pi', new: '    @math.atan(1.0 / z) / _log_cauchy_pi', desc: 'log-cauchy lower-tail cdf drops the reciprocal sign' },
{ id: 'M506', file: 'stats/dist_log_cauchy.mbt', old: '    @math.atan(-1.0 / z) / _log_cauchy_pi', new: '    @math.atan(-1.0 / z) * _log_cauchy_pi', desc: 'log-cauchy lower-tail cdf multiplies by pi' },
{ id: 'M507', file: 'stats/dist_log_cauchy.mbt', old: '    1.0 - @math.atan(1.0 / z) / _log_cauchy_pi', new: '    @math.atan(1.0 / z) / _log_cauchy_pi', desc: 'log-cauchy upper-half cdf drops the complement' },
{ id: 'M508', file: 'stats/dist_log_cauchy.mbt', old: '    1.0 - @math.atan(-1.0 / z) / _log_cauchy_pi', new: '    @math.atan(-1.0 / z) / _log_cauchy_pi', desc: 'log-cauchy lower-tail sf drops the complement' },
{ id: 'M509', file: 'stats/dist_log_cauchy.mbt', old: '    @math.atan(1.0 / z) / _log_cauchy_pi\n  }\n}', new: '    1.0 - @math.atan(1.0 / z) / _log_cauchy_pi\n  }\n}', desc: 'log-cauchy upper-tail sf adds a spurious complement' },
{ id: 'M510', file: 'stats/dist_log_cauchy.mbt', old: '  1.0 / (x * _log_cauchy_pi * sigma * (1.0 + z * z))', new: '  1.0 / (_log_cauchy_pi * sigma * (1.0 + z * z))', desc: 'log-cauchy pdf drops the 1/x jacobian' },
{ id: 'M511', file: 'stats/dist_log_cauchy.mbt', old: '(1.0 + z * z))', new: '(1.0 + z))', desc: 'log-cauchy pdf squares nothing in the denominator' },
{ id: 'M512', file: 'stats/dist_log_cauchy.mbt', old: '_log_cauchy_pi * sigma) - @maths.log1p(z * z)', new: '_log_cauchy_pi * sigma) + @maths.log1p(z * z)', desc: 'log-cauchy logpdf adds the log1p term' },
{ id: 'M513', file: 'stats/dist_log_cauchy.mbt', old: '  -@math.ln(x) - @math.ln(_log_cauchy_pi * sigma) - @maths.log1p(z * z)', new: '  -@math.ln(x) - @math.ln(_log_cauchy_pi * sigma) - @maths.log1p(z)', desc: 'log-cauchy logpdf drops one factor of z' },
{ id: 'M514', file: 'stats/dist_log_cauchy.mbt', old: '  @math.exp(mu + sigma * @math.tan(_log_cauchy_pi * (p - 0.5)))', new: '  @math.exp(mu - sigma * @math.tan(_log_cauchy_pi * (p - 0.5)))', desc: 'log-cauchy ppf flips the sign of the tangent' },
{ id: 'M515', file: 'stats/dist_log_cauchy.mbt', old: 'mu + sigma * @math.tan(_log_cauchy_pi * (p - 0.5))', new: 'mu + sigma * @math.tan(_log_cauchy_pi * (p + 0.5))', desc: 'log-cauchy ppf shifts the centre by half a period' },
{ id: 'M516', file: 'stats/dist_log_cauchy.mbt', old: '  @math.exp(mu - sigma * @math.tan(_log_cauchy_pi * (p - 0.5)))', new: '  @math.exp(mu + sigma * @math.tan(_log_cauchy_pi * (p - 0.5)))', desc: 'log-cauchy isf flips the sign of the tangent' },
{ id: 'M517', file: 'stats/dist_log_cauchy.mbt', old: '  @math.ln(_log_cauchy_cdf_z((@math.ln(x) - mu) / sigma))', new: '  @math.ln(_log_cauchy_sf_z((@math.ln(x) - mu) / sigma))', desc: 'log-cauchy logcdf takes the log of the survival' },
{ id: 'M518', file: 'stats/dist_log_cauchy.mbt', old: '  @math.ln(_log_cauchy_sf_z((@math.ln(x) - mu) / sigma))', new: '  @math.ln(_log_cauchy_cdf_z((@math.ln(x) - mu) / sigma))', desc: 'log-cauchy logsf takes the log of the cdf' },
{ id: 'M519', file: 'stats/dist_log_cauchy.mbt', old: '  if x <= 0.0 {\n    return 0.0\n  }\n  _log_cauchy_cdf_z(', new: '  if x <= 0.0 {\n    return 1.0\n  }\n  _log_cauchy_cdf_z(', desc: 'log-cauchy cdf returns 1 below the support' },
{ id: 'M520', file: 'stats/dist_log_cauchy.mbt', old: '  if x <= 0.0 {\n    return 0.0\n  }\n  let z = (@math.ln(x) - mu) / sigma\n  1.0 / (', new: '  if x <= 0.0 {\n    return 1.0\n  }\n  let z = (@math.ln(x) - mu) / sigma\n  1.0 / (', desc: 'log-cauchy pdf returns 1 below the support' },
{ id: 'M521', file: 'stats/dist_nakagami.mbt', old: '  if x < 0.0 {\n    0.0\n  } else {\n    x\n  }', new: '  if x > 0.0 {\n    0.0\n  } else {\n    x\n  }', desc: 'nakagami clamp inverts the comparison' },
{ id: 'M522', file: 'stats/dist_nakagami.mbt', old: '  if !(m >= 0.5) {', new: '  if !(m >= 0.0) {', desc: 'nakagami accepts m below one half' },
{ id: 'M523', file: 'stats/dist_nakagami.mbt', old: '  if !(omega > 0.0) {', new: '  if !(omega >= 0.0) {', desc: 'nakagami accepts a zero omega' },
{ id: 'M524', file: 'stats/dist_nakagami.mbt', old: '@math.ln(2.0) + m * @math.ln(m) - @maths.log_gamma(m) - m * @math.ln(omega)', new: '@math.ln(2.0) + m * @math.ln(m) + @maths.log_gamma(m) - m * @math.ln(omega)', desc: 'nakagami log norm adds log gamma' },
{ id: 'M525', file: 'stats/dist_nakagami.mbt', old: '(2.0 * m - 1.0) * @math.ln(xs)', new: '(2.0 * m + 1.0) * @math.ln(xs)', desc: 'nakagami logpdf flips the power exponent' },
{ id: 'M526', file: 'stats/dist_nakagami.mbt', old: '    norm + (2.0 * m - 1.0) * @math.ln(xs) - m * xs * xs / omega', new: '    norm + (2.0 * m - 1.0) * @math.ln(xs) - m * xs / omega', desc: 'nakagami logpdf loses one factor of x' },
{ id: 'M527', file: 'stats/dist_nakagami.mbt', old: '    } else {\n      -1.0 / 0.0\n    }', new: '    } else {\n      norm\n    }', desc: 'nakagami logpdf stays finite at zero for m above one half' },
{ id: 'M528', file: 'stats/dist_nakagami.mbt', old: '  gamma_cdf(m * xs * xs / omega, m, 1.0)', new: '  gamma_cdf(m * xs / omega, m, 1.0)', desc: 'nakagami cdf drops the square' },
{ id: 'M529', file: 'stats/dist_nakagami.mbt', old: '  gamma_logcdf(m * xs * xs / omega, m, 1.0)', new: '  gamma_logcdf(m * xs / omega, m, 1.0)', desc: 'nakagami logcdf drops the square' },
{ id: 'M530', file: 'stats/dist_nakagami.mbt', old: '  gamma_sf(m * xs * xs / omega, m, 1.0)', new: '  gamma_cdf(m * xs * xs / omega, m, 1.0)', desc: 'nakagami sf returns the lower tail' },
{ id: 'M531', file: 'stats/dist_nakagami.mbt', old: '  gamma_logsf(m * xs * xs / omega, m, 1.0)', new: '  gamma_logcdf(m * xs * xs / omega, m, 1.0)', desc: 'nakagami logsf returns the lower tail' },
{ id: 'M532', file: 'stats/dist_nakagami.mbt', old: '  @maths.sqrt(omega / m * gamma_ppf(p, m, 1.0))', new: '  @maths.sqrt(m / omega * gamma_ppf(p, m, 1.0))', desc: 'nakagami ppf inverts the scale ratio' },
{ id: 'M533', file: 'stats/dist_nakagami.mbt', old: '  @maths.sqrt(omega / m * gamma_isf(p, m, 1.0))', new: '  @maths.sqrt(omega / m * gamma_ppf(p, m, 1.0))', desc: 'nakagami isf takes the lower quantile' },
{ id: 'M534', file: 'stats/dist_nakagami.mbt', old: '  @maths.sqrt(omega / m * gamma_ppf(p, m, 1.0))', new: '  @maths.sqrt(omega / m * gamma_ppf(p, m, 2.0))', desc: 'nakagami ppf doubles the gamma scale' },
{ id: 'M535', file: 'stats/dist_nakagami.mbt', old: '  @maths.sqrt(omega / m * gamma_isf(p, m, 1.0))', new: '  @maths.sqrt(omega / m * gamma_isf(p, m, 2.0))', desc: 'nakagami isf doubles the gamma scale' },
{ id: 'M536', file: 'stats/dist_nakagami.mbt', old: '  @math.exp(nakagami_logpdf(x, m, omega))', new: '  nakagami_logpdf(x, m, omega)', desc: 'nakagami pdf skips the exponential' },
{ id: 'M537', file: 'stats/dist_burr.mbt', old: '  if x < 0.0 {\n    0.0\n  } else {\n    x\n  }', new: '  if x > 0.0 {\n    0.0\n  } else {\n    x\n  }', desc: 'burr clamp inverts the comparison' },
{ id: 'M538', file: 'stats/dist_burr.mbt', old: '  if !(c > 0.0) {', new: '  if !(c >= 0.0) {', desc: 'burr accepts a zero c' },
{ id: 'M539', file: 'stats/dist_burr.mbt', old: '  if !(k > 0.0) {', new: '  if !(k >= 0.0) {', desc: 'burr accepts a zero k' },
{ id: 'M540', file: 'stats/dist_burr.mbt', old: '  -k * @maths.log1p(@maths.pow(x, c))', new: '  -k * @maths.log1p(x)', desc: 'burr logsf drops the power of x' },
{ id: 'M541', file: 'stats/dist_burr.mbt', old: '@maths.log1p(@maths.pow(xs, c))', new: '@maths.log1p(@maths.pow(xs, c + 1.0))', desc: 'burr logpdf shifts the power of x' },
{ id: 'M542', file: 'stats/dist_burr.mbt', old: '    if c > 1.0 {\n      -1.0 / 0.0', new: '    if c > 1.0 {\n      1.0 / 0.0', desc: 'burr logpdf flips the sign at zero' },
{ id: 'M543', file: 'stats/dist_burr.mbt', old: '    } else if c == 1.0 {\n      @math.ln(k)', new: '    } else if c == 1.0 {\n      @math.ln(k + 1.0)', desc: 'burr logpdf shifts the c = 1 constant' },
{ id: 'M544', file: 'stats/dist_burr.mbt', old: '    (c - 1.0) * @math.ln(xs) -', new: '    c * @math.ln(xs) -', desc: 'burr logpdf drops the shift in the exponent' },
{ id: 'M545', file: 'stats/dist_burr.mbt', old: '    (k + 1.0) * @maths.log1p(@maths.pow(xs, c))', new: '    (k - 1.0) * @maths.log1p(@maths.pow(xs, c))', desc: 'burr logpdf shifts the tail exponent' },
{ id: 'M546', file: 'stats/dist_burr.mbt', old: '  -@math.expm1(_burr_logsf(xs, c, k))', new: '  @math.expm1(_burr_logsf(xs, c, k))', desc: 'burr cdf loses the sign' },
{ id: 'M547', file: 'stats/dist_burr.mbt', old: '  @maths.log1mexp(_burr_logsf(xs, c, k))', new: '  @maths.log1mexp(@math.exp(_burr_logsf(xs, c, k)))', desc: 'burr logcdf exponentiates the log survival first' },
{ id: 'M548', file: 'stats/dist_burr.mbt', old: '  @math.exp(_burr_logsf(xs, c, k))', new: '  @math.exp(_burr_logsf(xs, k, c))', desc: 'burr sf swaps the two shape parameters' },
{ id: 'M549', file: 'stats/dist_burr.mbt', old: '  @maths.pow(@maths.expm1(-@maths.log1p(-p) / k), 1.0 / c)', new: '  @maths.pow(@maths.expm1(-@maths.log1p(-p) * k), 1.0 / c)', desc: 'burr ppf multiplies by k instead of dividing' },
{ id: 'M550', file: 'stats/dist_burr.mbt', old: '  @maths.pow(@maths.expm1(-@math.ln(p) / k), 1.0 / c)', new: '  @maths.pow(@maths.expm1(@math.ln(p) / k), 1.0 / c)', desc: 'burr isf loses the sign of the log' },
{ id: 'M551', file: 'stats/dist_burr.mbt', old: '  _burr_logsf(xs, c, k)\n}', new: '  -_burr_logsf(xs, c, k)\n}', desc: 'burr logsf returns the log cdf' },
{ id: 'M552', file: 'stats/dist_burr.mbt', old: '  @math.exp(burr_logpdf(x, c, k))', new: '  burr_logpdf(x, c, k)', desc: 'burr pdf skips the exponential' },
{ id: 'M553', file: 'stats/dist_gev.mbt', old: '  if !(sigma > 0.0) {', new: '  if !(sigma >= 0.0) {', desc: 'gev accepts a zero sigma' },
{ id: 'M554', file: 'stats/dist_gev.mbt', old: '  if xi != xi {', new: '  if xi == xi {', desc: 'gev rejects every finite xi' },
{ id: 'M555', file: 'stats/dist_gev.mbt', old: '  1.0 + xi * z', new: '  1.0 - xi * z', desc: 'gev support uses the wrong sign' },
{ id: 'M556', file: 'stats/dist_gev.mbt', old: '    -@maths.pow(t, -1.0 / xi)', new: '    -@maths.pow(t, 1.0 / xi)', desc: 'gev logcdf flips the exponent sign' },
{ id: 'M557', file: 'stats/dist_gev.mbt', old: '    if xi > 0.0 {\n      0.0\n    } else {\n      1.0', new: '    if xi > 0.0 {\n      1.0\n    } else {\n      0.0', desc: 'gev cdf swaps the two outer limits' },
{ id: 'M558', file: 'stats/dist_gev.mbt', old: '    @math.exp(_gev_logcdf_z(z, t, xi))', new: '    @math.exp(-_gev_logcdf_z(z, t, xi))', desc: 'gev cdf negates the log probability' },
{ id: 'M559', file: 'stats/dist_gev.mbt', old: '    if xi > 0.0 {\n      -1.0 / 0.0\n    } else {\n      0.0', new: '    if xi > 0.0 {\n      0.0\n    } else {\n      0.0', desc: 'gev logcdf stays finite below the lower bound' },
{ id: 'M560', file: 'stats/dist_gev.mbt', old: '  } else {\n    _gev_logcdf_z(z, t, xi)\n  }', new: '  } else {\n    -_gev_logcdf_z(z, t, xi)\n  }', desc: 'gev logcdf returns the negated value' },
{ id: 'M561', file: 'stats/dist_gev.mbt', old: '    -@math.expm1(_gev_logcdf_z(z, t, xi))', new: '    @math.expm1(_gev_logcdf_z(z, t, xi))', desc: 'gev sf loses the sign' },
{ id: 'M562', file: 'stats/dist_gev.mbt', old: '    @maths.log1mexp(_gev_logcdf_z(z, t, xi))', new: '    @maths.log1mexp(@math.exp(_gev_logcdf_z(z, t, xi)))', desc: 'gev logsf exponentiates the log probability first' },
{ id: 'M563', file: 'stats/dist_gev.mbt', old: '    -@math.ln(sigma) - z - @math.exp(-z)', new: '    -@math.ln(sigma) + z - @math.exp(-z)', desc: 'gev gumbel branch flips the sign of z' },
{ id: 'M564', file: 'stats/dist_gev.mbt', old: '    (-1.0 / xi - 1.0) * @math.ln(t) -', new: '    (-1.0 / xi + 1.0) * @math.ln(t) -', desc: 'gev logpdf shifts the jacobian exponent' },
{ id: 'M565', file: 'stats/dist_gev.mbt', old: '  let u = -@math.ln(p)', new: '  let u = -@maths.log1p(p)', desc: 'gev ppf takes the log of one plus p' },
{ id: 'M566', file: 'stats/dist_gev.mbt', old: '  let u = -@maths.log1p(-p)', new: '  let u = -@math.ln(p)', desc: 'gev isf reuses the lower-tail quantile argument' },
{ id: 'M567', file: 'stats/dist_gev.mbt', old: '  if p < 0.0 || p > 1.0 {\n    raise @core.OwlError::InvalidArgument("gev_ppf: p must be inside [0, 1]")', new: '  if p > 1.0 {\n    raise @core.OwlError::InvalidArgument("gev_ppf: p must be inside [0, 1]")', desc: 'gev ppf accepts negative p' },
{ id: 'M568', file: 'stats/dist_gev.mbt', old: '  if p < 0.0 || p > 1.0 {\n    raise @core.OwlError::InvalidArgument("gev_isf: p must be inside [0, 1]")', new: '  if p > 1.0 {\n    raise @core.OwlError::InvalidArgument("gev_isf: p must be inside [0, 1]")', desc: 'gev isf accepts negative p' },
{ id: 'M569', file: 'stats/dist_logit_normal.mbt', old: '  if !(sigma > 0.0) {', new: '  if !(sigma > 1.0) {', desc: 'logit normal restricts sigma to above one' },
{ id: 'M570', file: 'stats/dist_logit_normal.mbt', old: '  @math.ln(x) - @maths.log1p(-x)', new: '  @math.ln(x) + @maths.log1p(-x)', desc: 'logit normal flips the sign of the odd term' },
{ id: 'M571', file: 'stats/dist_logit_normal.mbt', old: '  if x <= 0.0 {\n    return -1.0 / 0.0', new: '  if x <= 0.0 {\n    return 0.0', desc: 'logit normal logcdf stays finite at zero' },
{ id: 'M572', file: 'stats/dist_logit_normal.mbt', old: '  if x >= 1.0 {\n    return 0.0\n  }\n  gaussian_logcdf', new: '  if x >= 1.0 {\n    return -1.0 / 0.0\n  }\n  gaussian_logcdf', desc: 'logit normal logcdf is infinite at one' },
{ id: 'M573', file: 'stats/dist_logit_normal.mbt', old: '  if x <= 0.0 {\n    return 1.0', new: '  if x <= 0.0 {\n    return 0.0', desc: 'logit normal sf drops the mass below zero' },
{ id: 'M574', file: 'stats/dist_logit_normal.mbt', old: '  if x >= 1.0 {\n    return -1.0 / 0.0\n  }\n  gaussian_logsf', new: '  if x >= 1.0 {\n    return 0.0\n  }\n  gaussian_logsf', desc: 'logit normal logsf stays finite at one' },
{ id: 'M575', file: 'stats/dist_logit_normal.mbt', old: '  gaussian_logpdf(_logit(x), mu, sigma) - @math.ln(x) - @maths.log1p(-x)', new: '  gaussian_logpdf(_logit(x), mu, sigma) - @math.ln(x)', desc: 'logit normal logpdf drops half the jacobian' },
{ id: 'M576', file: 'stats/dist_logit_normal.mbt', old: '  gaussian_logpdf(_logit(x), mu, sigma) - @math.ln(x) - @maths.log1p(-x)', new: '  gaussian_logpdf(_logit(x), mu, sigma) + @math.ln(x) - @maths.log1p(-x)', desc: 'logit normal logpdf flips the jacobian sign' },
{ id: 'M577', file: 'stats/dist_logit_normal.mbt', old: '  1.0 / (1.0 + @math.exp(-gaussian_ppf(p, mu, sigma)))', new: '  1.0 / (1.0 + @math.exp(-gaussian_isf(p, mu, sigma)))', desc: 'logit normal ppf uses the upper quantile' },
{ id: 'M578', file: 'stats/dist_logit_normal.mbt', old: '  1.0 / (1.0 + @math.exp(-gaussian_isf(p, mu, sigma)))', new: '  1.0 / (1.0 + @math.exp(-gaussian_ppf(p, mu, sigma)))', desc: 'logit normal isf uses the lower quantile' },
{ id: 'M579', file: 'stats/dist_logit_normal.mbt', old: '  gaussian_cdf(_logit(x), mu, sigma)', new: '  gaussian_sf(_logit(x), mu, sigma)', desc: 'logit normal cdf returns the upper tail' },
{ id: 'M580', file: 'stats/dist_logit_normal.mbt', old: '  gaussian_sf(_logit(x), mu, sigma)', new: '  gaussian_cdf(_logit(x), mu, sigma)', desc: 'logit normal sf returns the lower tail' },
{ id: 'M581', file: 'stats/dist_logit_normal.mbt', old: '  gaussian_logsf(_logit(x), mu, sigma)', new: '  gaussian_logcdf(_logit(x), mu, sigma)', desc: 'logit normal logsf returns the lower log tail' },
{ id: 'M582', file: 'stats/dist_logit_normal.mbt', old: '  if x <= 0.0 || x >= 1.0 {\n    return -1.0 / 0.0', new: '  if x < 0.0 || x > 1.0 {\n    return -1.0 / 0.0', desc: 'logit normal logpdf keeps the support endpoints finite' },
{ id: 'M583', file: 'stats/dist_cauchy.mbt', old: '  if !(sigma > 0.0) {', new: '  if !(sigma >= 0.0) {', desc: 'cauchy accepts a zero sigma' },
{ id: 'M584', file: 'stats/dist_cauchy.mbt', old: '    @math.atan(-1.0 / z) / _cauchy_pi', new: '    @math.atan(1.0 / z) / _cauchy_pi', desc: 'cauchy cdf drops the sign of the reciprocal' },
{ id: 'M585', file: 'stats/dist_cauchy.mbt', old: '    1.0 - @math.atan(1.0 / z) / _cauchy_pi', new: '    1.0 + @math.atan(1.0 / z) / _cauchy_pi', desc: 'cauchy cdf flips the upper branch' },
{ id: 'M586', file: 'stats/dist_cauchy.mbt', old: '    1.0 - @math.atan(-1.0 / z) / _cauchy_pi', new: '    @math.atan(-1.0 / z) / _cauchy_pi', desc: 'cauchy sf drops the complement on the lower branch' },
{ id: 'M587', file: 'stats/dist_cauchy.mbt', old: '  } else {\n    @math.atan(1.0 / z) / _cauchy_pi\n  }', new: '  } else {\n    1.0 - @math.atan(1.0 / z) / _cauchy_pi\n  }', desc: 'cauchy sf equals the cdf on the upper branch' },
{ id: 'M588', file: 'stats/dist_cauchy.mbt', old: '  1.0 / (_cauchy_pi * sigma * (1.0 + z * z))', new: '  1.0 / (_cauchy_pi * sigma)', desc: 'cauchy pdf drops the heavy-tail factor' },
{ id: 'M589', file: 'stats/dist_cauchy.mbt', old: '  -@math.ln(_cauchy_pi * sigma) - @maths.log1p(z * z)', new: '  -@math.ln(_cauchy_pi * sigma) + @maths.log1p(z * z)', desc: 'cauchy logpdf flips the log1p term' },
{ id: 'M590', file: 'stats/dist_cauchy.mbt', old: '  @math.ln(_cauchy_cdf_z((x - mu) / sigma))', new: '  @math.ln(_cauchy_sf_z((x - mu) / sigma))', desc: 'cauchy logcdf takes the log of the survival' },
{ id: 'M591', file: 'stats/dist_cauchy.mbt', old: '  @math.ln(_cauchy_sf_z((x - mu) / sigma))', new: '  @math.ln(_cauchy_cdf_z((x - mu) / sigma))', desc: 'cauchy logsf takes the log of the cdf' },
{ id: 'M592', file: 'stats/dist_cauchy.mbt', old: '    mu + sigma * @math.tan(_cauchy_pi * (p - 0.5))', new: '    mu + sigma * @math.tan(_cauchy_pi * (0.5 - p))', desc: 'cauchy ppf mirrors the quantile argument' },
{ id: 'M593', file: 'stats/dist_cauchy.mbt', old: '    mu - sigma * @math.tan(_cauchy_pi * (p - 0.5))', new: '    mu + sigma * @math.tan(_cauchy_pi * (p - 0.5))', desc: 'cauchy isf flips the sign of the tangent' },
{ id: 'M594', file: 'stats/dist_cauchy.mbt', old: '  if p == 0.0 {\n    -1.0 / 0.0', new: '  if p == 0.0 {\n    1.0 / 0.0', desc: 'cauchy ppf sends zero to the wrong infinity' },
{ id: 'M595', file: 'stats/dist_cauchy.mbt', old: '  if p == 0.0 {\n    1.0 / 0.0', new: '  if p == 0.0 {\n    -1.0 / 0.0', desc: 'cauchy isf sends zero to the wrong infinity' },
{ id: 'M596', file: 'stats/dist_cauchy.mbt', old: '  if p < 0.0 || p > 1.0 {\n    raise @core.OwlError::InvalidArgument("cauchy_ppf: p must be inside [0, 1]")', new: '  if p > 1.0 {\n    raise @core.OwlError::InvalidArgument("cauchy_ppf: p must be inside [0, 1]")', desc: 'cauchy ppf accepts negative p' },
{ id: 'M597', file: 'stats/dist_cauchy.mbt', old: '  if p < 0.0 || p > 1.0 {\n    raise @core.OwlError::InvalidArgument("cauchy_isf: p must be inside [0, 1]")', new: '  if p > 1.0 {\n    raise @core.OwlError::InvalidArgument("cauchy_isf: p must be inside [0, 1]")', desc: 'cauchy isf accepts negative p' },
{ id: 'M598', file: 'stats/dist_cauchy.mbt', old: 'let _cauchy_pi : Double = 3.141592653589793', new: 'let _cauchy_pi : Double = 3.0', desc: 'cauchy uses three instead of pi' },
{ id: 'M599', file: 'stats/dist_power.mbt', old: '  if !(alpha > 0.0) {', new: '  if !(alpha >= 0.0) {', desc: 'power accepts a zero exponent' },
{ id: 'M600', file: 'stats/dist_power.mbt', old: '    if alpha > 1.0 {\n      -1.0 / 0.0\n    } else if alpha == 1.0 {\n      0.0\n    } else {\n      1.0 / 0.0', new: '    if alpha > 1.0 {\n      1.0 / 0.0\n    } else if alpha == 1.0 {\n      0.0\n    } else {\n      -1.0 / 0.0', desc: 'power logpdf swaps the two lower-limit signs' },
{ id: 'M601', file: 'stats/dist_power.mbt', old: '    if alpha > 1.0 {\n      1.0 / 0.0\n    } else if alpha == 1.0 {\n      0.0\n    } else {\n      -1.0 / 0.0', new: '    if alpha > 1.0 {\n      -1.0 / 0.0\n    } else if alpha == 1.0 {\n      0.0\n    } else {\n      1.0 / 0.0', desc: 'power logpdf swaps the two upper-limit signs' },
{ id: 'M602', file: 'stats/dist_power.mbt', old: '    @math.ln(alpha) + (alpha - 1.0) * @math.ln(x)', new: '    @math.ln(alpha) + (alpha + 1.0) * @math.ln(x)', desc: 'power logpdf shifts the exponent' },
{ id: 'M603', file: 'stats/dist_power.mbt', old: '    @maths.pow(x, alpha)\n  }\n}', new: '    @maths.pow(x, 1.0 / alpha)\n  }\n}', desc: 'power cdf inverts the exponent' },
{ id: 'M604', file: 'stats/dist_power.mbt', old: '  } else {\n    alpha * @math.ln(x)\n  }', new: '  } else {\n    @math.ln(x)\n  }', desc: 'power logcdf drops the exponent factor' },
{ id: 'M605', file: 'stats/dist_power.mbt', old: '    -@math.expm1(alpha * @math.ln(x))', new: '    @math.expm1(alpha * @math.ln(x))', desc: 'power sf loses the sign' },
{ id: 'M606', file: 'stats/dist_power.mbt', old: '    @maths.log1mexp(alpha * @math.ln(x))', new: '    @maths.log1mexp(@math.exp(alpha * @math.ln(x)))', desc: 'power logsf exponentiates the log cdf first' },
{ id: 'M607', file: 'stats/dist_power.mbt', old: '  if x <= 0.0 {\n    0.0\n  } else if x >= 1.0 {\n    1.0\n  } else {\n    @maths.pow(x, alpha)', new: '  if x <= 0.0 {\n    1.0\n  } else if x >= 1.0 {\n    1.0\n  } else {\n    @maths.pow(x, alpha)', desc: 'power cdf puts mass below zero' },
{ id: 'M608', file: 'stats/dist_power.mbt', old: '  if x <= 0.0 {\n    0.0\n  } else if x >= 1.0 {\n    -1.0 / 0.0\n  } else {\n    @maths.log1mexp', new: '  if x <= 0.0 {\n    1.0\n  } else if x >= 1.0 {\n    -1.0 / 0.0\n  } else {\n    @maths.log1mexp', desc: 'power logsf puts mass below zero' },
{ id: 'M609', file: 'stats/dist_power.mbt', old: '  } else if x >= 1.0 {\n    0.0\n  } else {\n    alpha * @math.ln(x)', new: '  } else if x >= 1.0 {\n    -1.0 / 0.0\n  } else {\n    alpha * @math.ln(x)', desc: 'power logcdf is infinite at one' },
{ id: 'M610', file: 'stats/dist_power.mbt', old: '  if x <= 0.0 {\n    1.0\n  } else if x >= 1.0 {\n    0.0\n  } else {\n    -@math.expm1', new: '  if x <= 0.0 {\n    0.0\n  } else if x >= 1.0 {\n    0.0\n  } else {\n    -@math.expm1', desc: 'power sf drops the mass below zero' },
{ id: 'M611', file: 'stats/dist_power.mbt', old: '  @maths.pow(p, 1.0 / alpha)', new: '  @maths.pow(p, alpha)', desc: 'power ppf drops the reciprocal exponent' },
{ id: 'M612', file: 'stats/dist_power.mbt', old: '  @math.exp(@maths.log1p(-p) / alpha)', new: '  @math.exp(@maths.log1p(-p) * alpha)', desc: 'power isf multiplies by alpha instead of dividing' },
{ id: 'M613', file: 'stats/dist_power.mbt', old: '  if p < 0.0 || p > 1.0 {\n    raise @core.OwlError::InvalidArgument("power_ppf: p must be inside [0, 1]")', new: '  if p > 1.0 {\n    raise @core.OwlError::InvalidArgument("power_ppf: p must be inside [0, 1]")', desc: 'power ppf accepts negative p' },
{ id: 'M614', file: 'stats/dist_power.mbt', old: '  if p < 0.0 || p > 1.0 {\n    raise @core.OwlError::InvalidArgument("power_isf: p must be inside [0, 1]")', new: '  if p > 1.0 {\n    raise @core.OwlError::InvalidArgument("power_isf: p must be inside [0, 1]")', desc: 'power isf accepts negative p' },
  { id: 'M462', file: 'stats/dist_log_uniform.mbt', old: '  if x < a || x > b {\n    return 0.0\n  }', new: '  if x > b {\n    return 0.0\n  }', desc: 'log-uniform pdf keeps density below the support' },
];

function run() {
  const r = spawnSync('moon test --target native', {
    shell: true,
    encoding: 'utf8',
    maxBuffer: 128 * 1024 * 1024,
    cwd: ROOT,
  });
  return r.status ?? 1;
}

// `ONLY=M36,M96 node scripts/mutation_test.mjs` re-checks just those ids
// (useful after intentionally rewriting a mutation's anchor line).
const ONLY = (process.env.ONLY || '')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const SELECTED = ONLY.length
  ? MUTATIONS.filter((m) => ONLY.includes(m.id))
  : MUTATIONS;

// 断点续跑：长进程会被环境在不定时刻硬杀（本机实测出现在 2 / 10 / 20 / 30 分钟处）。
// RESUME=1 时按 _build/mutation-state.json 跳过已判定的点，每点判定后即时落盘；
// 正在变异的文件原文存在 state.inflight，下次启动先回写——否则基线会带着残留变异体报红。
const STATE_PATH = join(ROOT, '_build/mutation-state.json');
const MOD_VERSION =
  /version\s*=\s*"([^"]+)"/.exec(readFileSync(join(ROOT, 'moon.mod'), 'utf8'))?.[1] ?? '';
const RESUME = process.env.RESUME === '1';
let state = { version: MOD_VERSION, inflight: null, entries: {} };
if (RESUME && existsSync(STATE_PATH)) {
  try {
    const loaded = JSON.parse(readFileSync(STATE_PATH, 'utf8'));
    if (loaded.version === MOD_VERSION) state = loaded;
  } catch {
    // 坏掉的 state 视作空表，从头判定
  }
}
const saveState = () =>
  writeFileSync(STATE_PATH, `${JSON.stringify(state, null, 2)}\n`, 'utf8');
if (state.inflight) {
  writeFileSync(state.inflight.path, state.inflight.text, 'utf8');
  console.log(`restored ${state.inflight.path} from an interrupted run`);
  state.inflight = null;
  saveState();
}

console.log('=== baseline ===');
if (run() !== 0) {
  console.error('baseline tests are red; fix before mutation testing');
  process.exit(1);
}

let killed = 0;
let survived = 0;
let skipped = 0;
const results = [];
// 每条结果即时落盘：全量 135 点要跑几十分钟，只在末尾统一打印会让人误以为进程卡死。
const report = (line) => {
  results.push(line);
  console.log(`[${results.length}/${SELECTED.length}] ${line}`);
};

// 被中断时把正在变异的文件写回原样：否则工作区会留下一个变异体，
// 下一次运行会在 baseline 阶段报「tests are red」，看起来像真失败。
let active = null;
const restoreActive = () => {
  if (active) {
    writeFileSync(active.path, active.text, 'utf8');
    active = null;
  }
};
for (const sig of ['SIGINT', 'SIGTERM', 'SIGHUP']) {
  process.on(sig, () => {
    restoreActive();
    process.exit(130);
  });
}

for (const m of SELECTED) {
  if (RESUME && state.entries[m.id]) continue;
  const p = join(ROOT, m.file);
  const raw = readFileSync(p, 'utf8');
  // Windows 上部分源文件是 CRLF（core.autocrlf=true 签出的副本），而锚点用 LF 书写。
  // 先归一化再匹配，否则多行锚点会因为行尾不一致得到 occurrences=0 而被静默跳过——
  // 那会让「129/129」在 Windows 上实际变成 128/129 且看不出原因。
  const crlf = raw.includes('\r\n');
  const original = crlf ? raw.replace(/\r\n/g, '\n') : raw;
  const toDisk = (text) => (crlf ? text.replace(/\n/g, '\r\n') : text);
  const hits = original.split(m.old).length - 1;
  if (hits !== 1) {
    skipped++;
    state.entries[m.id] = 'SKIPPED';
    saveState();
    report(`${m.id}: SKIPPED (occurrences=${hits}) — ${m.desc}`);
    continue;
  }
  active = { path: p, text: toDisk(original) };
  state.inflight = active;
  saveState();
  writeFileSync(p, toDisk(original.replace(m.old, m.new)), 'utf8');
  const code = run();
  writeFileSync(p, toDisk(original), 'utf8');
  active = null;
  state.inflight = null;
  if (code === 0) {
    state.entries[m.id] = 'SURVIVED';
    saveState();
    survived++;
    report(`${m.id}: SURVIVED — ${m.desc}`);
  } else {
    state.entries[m.id] = 'KILLED';
    saveState();
    killed++;
    report(`${m.id}: KILLED — ${m.desc}`);
  }
}

const tally = (status) => MUTATIONS.filter((m) => state.entries[m.id] === status).length;
const missing = MUTATIONS.filter((m) => !(m.id in state.entries)).map((m) => m.id);
const finalCode = run();
console.log('=== mutation summary ===');
console.log(`killed=${killed} survived=${survived} skipped=${skipped} total=${SELECTED.length}`);
if (ONLY.length === 0) {
  console.log(
    `ledger ${MUTATIONS.length - missing.length}/${MUTATIONS.length}` +
      (missing.length ? ` · missing ${missing.join(',')}` : ' · complete'),
  );
}
// 写机读快照，供 scripts/state_vector.mjs 当传感器用（带版本号，跨版本复用会被判 stale）
// 只允许全量跑写快照：ONLY=... 的单点调试写进去会变成 1/1，污染 C3 的口径
if (ONLY.length === 0 && missing.length === 0) {
  writeFileSync(
    join(ROOT, 'docs/mutation-checks.json'),
    JSON.stringify(
      {
        schema: 'mutation-checks@1',
        version: MOD_VERSION,
        killed: tally('KILLED'),
        survived: tally('SURVIVED'),
        skipped: tally('SKIPPED'),
        total: MUTATIONS.length,
        ok: tally('SURVIVED') === 0 && tally('SKIPPED') === 0,
      },
      null,
      2,
    ) + '\n',
    'utf8',
  );
}
if (finalCode !== 0) {
  console.error('WARNING: baseline failing after restore — manual check needed');
  process.exit(1);
}
if (ONLY.length === 0 && missing.length > 0) {
  console.error(`FAIL: ${missing.length} mutation(s) not yet judged — rerun with RESUME=1`);
  process.exit(1);
}
if (tally('SURVIVED') > 0 || tally('SKIPPED') > 0) {
  console.error('FAIL: survived/skipped above zero');
  process.exit(1);
}
console.log('PASS: all mutations killed');