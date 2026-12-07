///|
/// Number-theory edge tests (0.3.11): `powmod` guards and the m == 1 && b == 0
/// shortcut, `fermat_fact` on even input and on a value that needs several
/// search steps, and the large-integer Miller-Rabin base set.

///|
fn _nt_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "powmod honours the domain guards" {
  @test.assert_eq(24, @maths.powmod(2, 10, 1000))
  @test.assert_eq(0, @maths.powmod(0, 5, 7))
  @test.assert_eq(0, @maths.powmod(123, 0, 1))
  @test.assert_eq(
    true,
    _nt_raises(fn() raise { @maths.powmod(-1, 2, 5) |> ignore }),
  )
  @test.assert_eq(
    true,
    _nt_raises(fn() raise { @maths.powmod(2, -1, 5) |> ignore }),
  )
  @test.assert_eq(
    true,
    _nt_raises(fn() raise { @maths.powmod(2, 2, 0) |> ignore }),
  )
}

///|
test "fermat_fact rejects even input" {
  @test.assert_eq(
    true,
    _nt_raises(fn() raise { @maths.fermat_fact(8) |> ignore }),
  )
  @test.assert_eq((11, 3), @maths.fermat_fact(33))
  @test.assert_eq((7, 5), @maths.fermat_fact(35))
  @test.assert_eq((15, 15), @maths.fermat_fact(225))
}

///|
test "is_prime uses the large base set above 2^30-1" {
  // 2147483647 = 2^31 - 1 is prime and exceeds 1073741823.
  @test.assert_eq(true, @maths.is_prime(2147483647))
  // 2147483645 is odd, not divisible by 3, and composite (5 x 429496729).
  @test.assert_eq(false, @maths.is_prime(2147483645))
  @test.assert_eq(true, @maths.is_prime(2))
  @test.assert_eq(false, @maths.is_prime(9))
  @test.assert_eq(true, @maths.is_prime(104729))
}
