///|
/// `ifft` input guards (0.3.12): rank, length mismatch and non-power-of-two
/// lengths must raise `InvalidArgument` instead of reading past the buffer.

///|
fn _ff_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "ifft rejects non-1-D inputs" {
  let m = @ndarray.zeros([2, 2])
  let v = @ndarray.zeros([4])
  @test.assert_eq(
    true,
    _ff_raises(fn() raise { @ndarray.ifft(m, v) |> ignore }),
  )
  @test.assert_eq(
    true,
    _ff_raises(fn() raise { @ndarray.ifft(v, m) |> ignore }),
  )
}

///|
test "ifft rejects mismatched lengths" {
  let a = @ndarray.zeros([4])
  let b = @ndarray.zeros([8])
  @test.assert_eq(
    true,
    _ff_raises(fn() raise { @ndarray.ifft(a, b) |> ignore }),
  )
}

///|
test "ifft rejects non power-of-two lengths" {
  let a = @ndarray.zeros([3])
  let b = @ndarray.zeros([3])
  @test.assert_eq(
    true,
    _ff_raises(fn() raise { @ndarray.ifft(a, b) |> ignore }),
  )
}

///|
test "ifft round-trips a short signal" {
  let re = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [4])
  let (freq_re, freq_im) = @ndarray.fft(re)
  let back = @ndarray.ifft(freq_re, freq_im)
  @test.assert_eq([4], back.shape)
  @test.assert_eq(true, (back.data[0] - 1.0).abs() < 1.0e-9)
  @test.assert_eq(true, (back.data[3] - 4.0).abs() < 1.0e-9)
}
