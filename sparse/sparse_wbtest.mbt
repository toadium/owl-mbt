///|
/// 「数组里所有元素都有限且等于期望值」的辅助断言。
fn _sp_close(actual : @ndarray.Ndarray, expected : Array[Double]) -> Bool {
  if actual.data.length() != expected.length() {
    return false
  }
  for i in 0..<expected.length() {
    if (actual.data[i] - expected[i]).abs() > 1.0e-12 {
      return false
    }
  }
  true
}

///|
test "sparse: triplets sort, merge duplicates and drop exact zeros" {
  // (0,2)=3, (0,0)=1, (0,2)=-3 → 0 列与 2 列抵消后只剩 (0,0)=1
  let a = from_triplets(2, 3, [0, 0, 0, 1], [2, 0, 2, 1], [3.0, 1.0, -3.0, 5.0])
  assert_eq(a.num_rows(), 2)
  assert_eq(a.num_cols(), 3)
  assert_eq(a.nnz(), 2)
  assert_eq(a.density(), 2.0 / 6.0)
  // 行内严格按列升序，重复项已合并
  let row0 = a.row_entries(0)
  assert_eq(row0.length(), 1)
  assert_eq(row0[0].0, 0)
  assert_true((row0[0].1 - 1.0).abs() < 1.0e-15)
  assert_true((a.get(1, 1) - 5.0).abs() < 1.0e-15)
  // 未存储的位置读回 0.0
  assert_eq(a.get(0, 2), 0.0)
  assert_eq(a.get(1, 0), 0.0)
}

///|
test "sparse: duplicate columns are summed, not overwritten" {
  // 同一 (1,0) 出现三次：2 + 3 - 1 = 4
  let a = from_triplets(2, 1, [1, 1, 1], [0, 0, 0], [2.0, 3.0, -1.0])
  assert_eq(a.nnz(), 1)
  assert_true((a.get(1, 0) - 4.0).abs() < 1.0e-15)
}

///|
test "sparse: triplet guards reject bad shapes, lengths and indices" {
  let mut raised = false
  try ignore(from_triplets(-1, 2, [], [], [])) catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  } noraise {
    _ => ()
  }
  assert_true(raised)
  // 三个数组必须等长
  raised = false
  try ignore(from_triplets(2, 2, [0], [0, 1], [1.0])) catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  } noraise {
    _ => ()
  }
  assert_true(raised)
  // 列越界（cols = 2，却写了列 2）
  raised = false
  try ignore(from_triplets(2, 2, [0], [2], [1.0])) catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  } noraise {
    _ => ()
  }
  assert_true(raised)
  // 行越界
  raised = false
  try ignore(from_triplets(2, 2, [2], [0], [1.0])) catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  } noraise {
    _ => ()
  }
  assert_true(raised)
}

///|
test "sparse: from_dense / to_dense round trip keeps zeros out of the structure" {
  let x = @ndarray.of_arrays([[1.0, 0.0, 2.0], [0.0, 0.0, 0.0], [3.0, 0.0, 4.0]])
  let a = from_dense(x)
  assert_eq(a.num_rows(), 3)
  assert_eq(a.num_cols(), 3)
  assert_eq(a.nnz(), 4)
  let y = a.to_dense()
  assert_true(_sp_close(y, [1.0, 0.0, 2.0, 0.0, 0.0, 0.0, 3.0, 0.0, 4.0]))
  // 秩不是 2 时拒绝
  let mut raised = false
  try ignore(from_dense(@ndarray.of_array([1.0, 2.0], [2]))) catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  } noraise {
    _ => ()
  }
  assert_true(raised)
}

///|
test "sparse: matvec matches the dense product" {
  // [[1,0,2],[0,0,3],[4,5,0]] · [1,2,3] = [7,9,14]
  let a = from_triplets(3, 3, [0, 0, 1, 2, 2], [0, 2, 2, 0, 1], [
    1.0, 2.0, 3.0, 4.0, 5.0,
  ])
  let v = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let y = a.matvec(v)
  assert_eq(y.shape.length(), 1)
  assert_eq(y.shape[0], 3)
  assert_true(_sp_close(y, [7.0, 9.0, 14.0]))
  // 列数不匹配时拒绝
  let mut raised = false
  try ignore(a.matvec(@ndarray.of_array([1.0, 2.0], [2]))) catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  } noraise {
    _ => ()
  }
  assert_true(raised)
  // 非一维（矩阵）也拒绝
  raised = false
  try ignore(a.matvec(@ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2]))) catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  } noraise {
    _ => ()
  }
  assert_true(raised)
}

///|
test "sparse: transpose swaps structure and keeps matvec consistent" {
  // 2x3 的 A，转置后 3x2
  let a = from_triplets(2, 3, [0, 0, 1], [0, 2, 2], [1.0, 2.0, 3.0])
  let t = a.transpose()
  assert_eq(t.num_rows(), 3)
  assert_eq(t.num_cols(), 2)
  assert_eq(t.nnz(), 3)
  // (0,0)=1 → (0,0)=1； (0,2)=2 → (2,0)=2； (1,2)=3 → (2,1)=3
  assert_true((t.get(0, 0) - 1.0).abs() < 1.0e-15)
  assert_true((t.get(2, 0) - 2.0).abs() < 1.0e-15)
  assert_true((t.get(2, 1) - 3.0).abs() < 1.0e-15)
  // A^T · [1,1] = 列和 = [1, 0, 5]
  let y = t.matvec(@ndarray.of_array([1.0, 1.0], [2]))
  assert_true(_sp_close(y, [1.0, 0.0, 5.0]))
}

///|
test "sparse: scale copies the structure and multiplies every value" {
  let a = from_triplets(2, 2, [0, 1], [0, 1], [2.0, -3.0])
  let b = a.scale(2.5)
  assert_eq(b.nnz(), 2)
  assert_true((b.get(0, 0) - 5.0).abs() < 1.0e-15)
  assert_true((b.get(1, 1) + 7.5).abs() < 1.0e-15)
  // 原矩阵未被改动
  assert_true((a.get(1, 1) + 3.0).abs() < 1.0e-15)
}

///|
test "sparse: empty matrices and out-of-range reads behave" {
  let empty = from_triplets(0, 5, [], [], [])
  assert_eq(empty.nnz(), 0)
  assert_eq(empty.density(), 0.0)
  let y = empty.matvec(@ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0], [5]))
  assert_eq(y.shape[0], 0)
  // 空矩阵取元素仍按形状判越界
  let mut raised = false
  try ignore(empty.get(0, 0)) catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  } noraise {
    _ => ()
  }
  assert_true(raised)
  // row_entries 的越界同样拒绝
  raised = false
  let a = from_triplets(1, 1, [0], [0], [1.0])
  try ignore(a.row_entries(1)) catch {
    @core.OwlError::InvalidArgument(_) => raised = true
    _ => ()
  } noraise {
    _ => ()
  }
  assert_true(raised)
}
