///|
/// Every matrix entry point used to read `a.shape[1]` before validating the
/// rank, so a 1-D input aborted the process with `PanicError` (not catchable)
/// instead of raising `InvalidArgument`. These tests pin the rank contract for
/// all eight entry points, plus that 3-D inputs are rejected rather than being
/// silently reinterpreted as a flat `n×n` buffer.
test "linalg: non-2-D inputs raise for every matrix entry point" {
  let v = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let t3 = @ndarray.zeros([2, 2, 2])
  let b = @ndarray.of_array([1.0, 2.0], [2, 1])
  for a in [v, t3] {
    try @linalg.det(a) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("det rejected", content="det rejected")
      _ => fail("det: expected InvalidArgument")
    } noraise {
      _ => fail("det: expected raise")
    }
    try @linalg.logdet(a) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("logdet rejected", content="logdet rejected")
      _ => fail("logdet: expected InvalidArgument")
    } noraise {
      _ => fail("logdet: expected raise")
    }
    try @linalg.lu(a) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("lu rejected", content="lu rejected")
      _ => fail("lu: expected InvalidArgument")
    } noraise {
      _ => fail("lu: expected raise")
    }
    try @linalg.inv(a) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("inv rejected", content="inv rejected")
      _ => fail("inv: expected InvalidArgument")
    } noraise {
      _ => fail("inv: expected raise")
    }
    try @linalg.chol(a) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("chol rejected", content="chol rejected")
      _ => fail("chol: expected InvalidArgument")
    } noraise {
      _ => fail("chol: expected raise")
    }
    try @linalg.qr(a) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("qr rejected", content="qr rejected")
      _ => fail("qr: expected InvalidArgument")
    } noraise {
      _ => fail("qr: expected raise")
    }
    try @linalg.rank(a) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("rank rejected", content="rank rejected")
      _ => fail("rank: expected InvalidArgument")
    } noraise {
      _ => fail("rank: expected raise")
    }
    try @linalg.linsolve_lu(a, b) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("linsolve rejected", content="linsolve rejected")
      _ => fail("linsolve: expected InvalidArgument")
    } noraise {
      _ => fail("linsolve: expected raise")
    }
  }
}

///|
/// The guards must not disturb the working 2-D path: determinant, inverse,
/// Cholesky, QR and rank keep their values.
test "linalg: 2-D results unchanged after the rank guard" {
  let a = @ndarray.of_array([2.0, 1.0, 1.0, 3.0], [2, 2])
  @test.assert_eq(5.0, @linalg.det(a))
  let inv = @linalg.inv(a)
  let id = @ndarray.dot(a, inv)
  @test.assert_eq(true, (id.data[0] - 1.0).abs() < 1.0e-12)
  @test.assert_eq(true, id.data[1].abs() < 1.0e-12)
  let l = @linalg.chol(a)
  let ll = @ndarray.dot(l, @ndarray.transpose(l))
  @test.assert_eq(true, (ll.data[0] - 2.0).abs() < 1.0e-12)
  @test.assert_eq(true, (ll.data[2] - 1.0).abs() < 1.0e-12)
  let (q, r) = @linalg.qr(a)
  let qr = @ndarray.dot(q, r)
  @test.assert_eq(true, (qr.data[3] - 3.0).abs() < 1.0e-12)
  @test.assert_eq(2, @linalg.rank(a))
}
