///|
/// Linear-algebra error contract (0.3.9): a non-square operand, a singular
/// matrix, an unsupported decomposition mode or a zero Thomas pivot must come
/// back as a typed `OwlError`, not as a silently wrong number or a panic.

///|
fn _lg_raises_invalid(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    @core.OwlError::InvalidArgument(_) => true
    _ => false
  } noraise {
    _ => false
  }
}

///|
fn _lg_raises_not_implemented(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    @core.OwlError::NotImplemented(_) => true
    _ => false
  } noraise {
    _ => false
  }
}

///|
test "is_symmetric rejects non-square input" {
  @test.assert_eq(false, @linalg.is_symmetric(@ndarray.ones([2, 3])))
  @test.assert_eq(
    true,
    @linalg.is_symmetric(@ndarray.of_array([1.0, 2.0, 2.0, 5.0], [2, 2])),
  )
  @test.assert_eq(
    false,
    @linalg.is_symmetric(@ndarray.of_array([1.0, 2.0, 3.0, 5.0], [2, 2])),
  )
}

///|
test "square-matrix guards" {
  let wide = @ndarray.ones([2, 3])
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise { let _ = @linalg.det(wide) }),
  )
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise { let _ = @linalg.logdet(wide) }),
  )
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise { let _ = @linalg.inv(wide) }),
  )
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise {
      let _ = @linalg.linsolve_lu(wide, @ndarray.ones([2, 1]))
    }),
  )
  // Right-hand side row count must match the system size.
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise {
      let _ = @linalg.linsolve_lu(@ndarray.ones([2, 2]), @ndarray.ones([3, 1]))
    }),
  )
  // Positive controls: the well-formed calls still answer.
  @test.assert_eq(
    -2.0,
    @linalg.det(@ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])),
  )
  let sol = @linalg.linsolve_lu(
    @ndarray.of_array([2.0, 0.0, 0.0, 2.0], [2, 2]),
    @ndarray.of_array([4.0, 6.0], [2, 1]),
  )
  @test.assert_eq(2.0, sol.data[0])
  @test.assert_eq(3.0, sol.data[1])
}

///|
test "linsolve_lu rejects a 1-D right-hand side instead of panicking" {
  let a = @ndarray.of_array([2.0, 0.0, 0.0, 2.0], [2, 2])
  // [n] used to reach `b.shape[1]` and abort the process; it must be a raise.
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise {
      let _ = @linalg.linsolve_lu(a, @ndarray.of_array([4.0, 6.0], [2]))
    }),
  )
  // The documented [n, 1] form still solves.
  let x = @linalg.linsolve_lu(a, @ndarray.of_array([4.0, 6.0], [2, 1]))
  @test.assert_eq([2, 1], x.shape)
  @test.assert_eq(2.0, x.data[0])
  @test.assert_eq(3.0, x.data[1])
}

///|
test "singular matrices are reported, not approximated" {
  let z = @ndarray.zeros([2, 2])
  // `det` documents 0 for an exactly singular matrix.
  @test.assert_eq(0.0, @linalg.det(z))
  // `logdet` has no finite value and must say so.
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise { let _ = @linalg.logdet(z) }),
  )
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise {
      let _ = @linalg.linsolve_lu(z, @ndarray.ones([2, 1]))
    }),
  )
  // Positive control: logdet of diag(2, 4) is ln 8.
  let ld = @linalg.logdet(@ndarray.of_array([2.0, 0.0, 0.0, 4.0], [2, 2]))
  @test.assert_eq(true, (ld - 2.0794415416798357).abs() < 1.0e-12)
}

///|
test "qr thin mode is refused explicitly" {
  @test.assert_eq(
    true,
    _lg_raises_not_implemented(fn() raise {
      let _ = @linalg.qr(@ndarray.ones([2, 2]), thin=true)
    }),
  )
  // The full decomposition still works and keeps the input shape.
  let (q, r) = @linalg.qr(@ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2]))
  @test.assert_eq([2, 2], q.shape)
  @test.assert_eq([2, 2], r.shape)
  // Q * R reproduces A.
  let back = @ndarray.dot(q, r)
  @test.assert_eq(true, (back.data[0] - 1.0).abs() < 1.0e-12)
  @test.assert_eq(true, (back.data[3] - 4.0).abs() < 1.0e-12)
}

///|
test "rank honours an explicit tolerance" {
  let a = @ndarray.of_array([1.0, 0.0, 0.0, 0.01], [2, 2])
  @test.assert_eq(2, @linalg.rank(a))
  @test.assert_eq(1, @linalg.rank(a, tol=0.1))
  @test.assert_eq(2, @linalg.rank(a, tol=0.001))
  @test.assert_eq(0, @linalg.rank(@ndarray.zeros([2, 2])))
}

///|
test "tridiag_solve validates shape and pivots" {
  // Empty system.
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise {
      let _ = @linalg.tridiag_solve([], [], [], [])
    }),
  )
  // Sub-diagonal shorter than the system.
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise {
      let _ = @linalg.tridiag_solve([0.0], [1.0, 1.0], [0.0, 0.0], [1.0, 2.0])
    }),
  )
  // Zero leading pivot.
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise {
      let _ = @linalg.tridiag_solve([0.0, 0.0], [0.0, 1.0], [0.0, 0.0], [
        1.0, 1.0,
      ])
    }),
  )
  // Zero pivot produced during elimination (b1 - a1 * c0 / b0 == 0).
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise {
      let _ = @linalg.tridiag_solve([0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [
        1.0, 2.0,
      ])
    }),
  )
  // Positive control: system with the exact solution [1, 1, 1].
  let x = @linalg.tridiag_solve(
    [0.0, 1.0, 1.0],
    [2.0, 2.0, 2.0],
    [1.0, 1.0, 0.0],
    [3.0, 4.0, 3.0],
  )
  @test.assert_eq(3, x.length())
  @test.assert_eq(true, (x[0] - 1.0).abs() < 1.0e-12)
  @test.assert_eq(true, (x[1] - 1.0).abs() < 1.0e-12)
  @test.assert_eq(true, (x[2] - 1.0).abs() < 1.0e-12)
}

///|
test "predicates answer false on non-2D input instead of panicking" {
  let v = @ndarray.of_array([1.0, 2.0], [2])
  let cube = @ndarray.zeros([2, 2, 2])
  // A vector is not triangular / diagonal / symmetric; a rank-3 array neither.
  @test.assert_eq(false, @linalg.is_triu(v))
  @test.assert_eq(false, @linalg.is_tril(v))
  @test.assert_eq(false, @linalg.is_diag(v))
  @test.assert_eq(false, @linalg.is_symmetric(v))
  @test.assert_eq(false, @linalg.is_triu(cube))
  @test.assert_eq(false, @linalg.is_diag(cube))
  // Positive controls keep their old answers.
  @test.assert_eq(true, @linalg.is_diag(@ndarray.zeros([2, 2])))
  @test.assert_eq(
    true,
    @linalg.is_triu(@ndarray.of_array([1.0, 2.0, 0.0, 3.0], [2, 2])),
  )
}

///|
test "trace rejects non-2D input" {
  let v = @ndarray.of_array([1.0, 2.0], [2])
  @test.assert_eq(
    true,
    _lg_raises_invalid(fn() raise { @linalg.trace(v) |> ignore }),
  )
  let m = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  @test.assert_eq(5.0, @linalg.trace(m))
}

///|
test "0x0 matrices follow the empty-product convention instead of panicking" {
  let z = @ndarray.zeros([0, 0])
  // det of the empty product is 1, log|det| is 0.
  @test.assert_eq(1.0, @linalg.det(z))
  @test.assert_eq(0.0, @linalg.logdet(z))
  @test.assert_eq(0, @linalg.rank(z))
  @test.assert_eq(0.0, @linalg.trace(z))
  let (l, u, piv) = @linalg.lu(z)
  @test.assert_eq([0, 0], l.shape)
  @test.assert_eq([0, 0], u.shape)
  @test.assert_eq(0, piv.length())
  @test.assert_eq([0, 0], @linalg.inv(z).shape)
  @test.assert_eq([0, 0], @linalg.chol(z).shape)
  let (q, r) = @linalg.qr(z)
  @test.assert_eq([0, 0], q.shape)
  @test.assert_eq([0, 0], r.shape)
  // Solving an empty system with one right-hand side keeps the column count.
  @test.assert_eq([0, 1], @linalg.linsolve_lu(z, @ndarray.zeros([0, 1])).shape)
}
