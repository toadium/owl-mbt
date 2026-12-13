///|
/// 正则化不完全 Gamma 函数的黄金值回归。基准值由 mpmath 40 位精度计算，
/// 容差 1e-13（绝对值）。

///|
fn _igam_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "incomplete gamma matches mpmath golden values" {
  // 级数支：x < a + 1
  assert_true(_igam_close(gamma_p(3.2, 2.0), 0.278970342319390795))
  assert_true(_igam_close(gamma_q(3.2, 2.0), 0.721029657680609205))
  // 连分式支：x >= a + 1
  assert_true(_igam_close(gamma_p(10.0, 2.5), 0.000277352094620836046))
  assert_true(_igam_close(gamma_q(10.0, 12.5), 0.201431104945535771))
  // 互补性：P + Q = 1（两条分支都过一遍）
  assert_true(_igam_close(gamma_p(3.2, 2.0) + gamma_q(3.2, 2.0), 1.0))
  assert_true(_igam_close(gamma_p(10.0, 12.5) + gamma_q(10.0, 12.5), 1.0))
  // 端点：P(a, 0) = 0，Q(a, 0) = 1
  assert_true(_igam_close(gamma_p(2.5, 0.0), 0.0))
  assert_true(_igam_close(gamma_q(2.5, 0.0), 1.0))
}

///|
test "incomplete gamma unregularized forms scale by gamma" {
  let g = gamma(3.2)
  assert_true(_igam_close(gamma_lower(3.2, 2.0), gamma_p(3.2, 2.0) * g))
  assert_true(_igam_close(gamma_upper(3.2, 2.0), gamma_q(3.2, 2.0) * g))
}

///|
test "incomplete gamma rejects bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { gamma_p(0.0, 1.0) |> ignore },
    fn() raise { gamma_q(-1.0, 1.0) |> ignore },
    fn() raise { gamma_p(1.0, -0.5) |> ignore },
    fn() raise { gamma_q(1.0, -1.0) |> ignore },
    fn() raise { gamma_lower(0.0, 1.0) |> ignore },
    fn() raise { gamma_upper(1.0, -1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    assert_true(raised)
  }
}

///|
test "incomplete gamma helpers surface non-convergence" {
  // 迭代上限被压到 1 时两条内部路径都必须报错，而不是静默返回半成品。
  let fns : Array[() -> Unit raise] = [
    fn() raise { _igam_series(3.2, 2.0, 1) |> ignore },
    fn() raise { _igam_cf(10.0, 12.5, 1) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    assert_true(raised)
  }
}
