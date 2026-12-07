///|
/// Branch arms left over from 0.3.13 (0.3.14): single-sample variance, tiny
/// Kendall inputs, descending sort, and the gamma reflection path for
/// negative non-integers.

///|
fn _br_close(label : String, expected : Double, got : Double) -> Unit raise {
  let tol = 1.0e-12 * (1.0 + expected.abs())
  if (expected - got).abs() > tol {
    fail("\{label}: expected \{expected}, got \{got}")
  }
}

///|
test "variance of a single sample divides by one" {
  @test.assert_eq(0.0, @stats.variance(None, [5.0]))
  @test.assert_eq(0.0, @stats.std(None, [5.0]))
}

///|
test "kendall_tau rejects fewer than two samples" {
  let raised = try {
    ignore(@stats.kendall_tau([1.0], [2.0]))
    false
  } catch {
    _ => true
  }
  @test.assert_eq(true, raised)
  // Two perfectly concordant pairs.
  _br_close("kendall", 1.0, @stats.kendall_tau([1.0, 2.0], [3.0, 4.0]))
}

///|
test "sort descending reverses the order" {
  let d = @stats.sort([3.0, 1.0, 2.0], inc=false)
  @test.assert_eq(3.0, d[0])
  @test.assert_eq(2.0, d[1])
  @test.assert_eq(1.0, d[2])
}

///|
test "gamma reflection handles negative non-integers" {
  // gamma(-0.5) = -2 * sqrt(pi)
  _br_close("gamma(-0.5)", -3.544907701811032, @maths.gamma(-0.5))
  // log|gamma(-1.5)| = ln(4 * sqrt(pi) / 3)
  _br_close("log_gamma(-1.5)", 0.860047015376481, @maths.log_gamma(-1.5))
  // log_gamma at a negative half-integer through the other reflection arm.
  _br_close("log_gamma(-0.25)", 1.5895753125511862, @maths.log_gamma(-0.25))
}
