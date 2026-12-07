///|
/// Histogram edge-contract tests (0.3.8): every documented failure mode of the
/// binning helpers must surface as `InvalidArgument`, never as an index panic,
/// and the "data outside the bin range" paths must keep the documented
/// invariant that no sample is silently counted into a wrong bin.

///|
fn[T] _hg_raises(f : () -> T raise) -> Bool {
  try {
    let _ = f()
    false
  } catch {
    @core.OwlError::InvalidArgument(_) => true
    _ => false
  } noraise {
    _ => false
  }
}

///|
test "bsearch contract" {
  // Empty edges cannot be searched.
  @test.assert_eq(true, _hg_raises(fn() raise { bsearch(1.0, []) }))
  let e : Array[Double] = [0.0, 1.0, 2.0]
  // Below the first edge -> -1 (no bin).
  @test.assert_eq(-1, bsearch(-0.5, e))
  // At or above the last edge -> the last bin index.
  @test.assert_eq(2, bsearch(2.0, e))
  @test.assert_eq(2, bsearch(9.9, e))
  // Interior: largest edge <= k.
  @test.assert_eq(0, bsearch(0.0, e))
  @test.assert_eq(0, bsearch(0.99, e))
  @test.assert_eq(1, bsearch(1.0, e))
  @test.assert_eq(1, bsearch(1.5, e))
}

///|
test "binning setup contract" {
  // At least one bin / two boundaries are required.
  @test.assert_eq(
    true,
    _hg_raises(fn() raise { setup_uniform_binning(0, [1.0]) }),
  )
  @test.assert_eq(true, _hg_raises(fn() raise { setup_nonuniform_binning([]) }))
  @test.assert_eq(
    true,
    _hg_raises(fn() raise { setup_nonuniform_binning([1.0]) }),
  )
  // Empty data is rejected rather than producing a degenerate range.
  @test.assert_eq(true, _hg_raises(fn() raise { setup_uniform_binning(4, []) }))
  // Uniform binning yields n + 1 edges spanning [min, max].
  let (bmin, bmax, db, bins, get_bin) = setup_uniform_binning(4, [
    0.0, 1.0, 2.0, 3.0, 4.0,
  ])
  @test.assert_eq(0.0, bmin)
  @test.assert_eq(4.0, bmax)
  @test.assert_eq(1.0, db)
  @test.assert_eq(5, bins.length())
  @test.assert_eq(0, get_bin(0.0))
  @test.assert_eq(1, get_bin(1.2))
  // The upper edge belongs to the last bin, not to an overflow slot.
  @test.assert_eq(3, get_bin(4.0))
  // Non-uniform binning maps values onto half-open bins, upper edge included.
  let (n, nb) = setup_nonuniform_binning([0.0, 1.0, 3.0])
  @test.assert_eq(2, n)
  @test.assert_eq(0, nb(0.5))
  @test.assert_eq(1, nb(2.0))
  @test.assert_eq(1, nb(3.0))
  @test.assert_eq(-1, nb(-1.0))
}

///|
test "weighted histogram rejects length mismatch" {
  @test.assert_eq(
    true,
    _hg_raises(fn() raise {
      hist_weighted_uniform(4, [1.0, 1.0], [0.0, 1.0, 2.0])
    }),
  )
  @test.assert_eq(
    true,
    _hg_raises(fn() raise {
      hist_weighted_nonuniform([0.0, 1.0], [1.0], [0.0, 1.0])
    }),
  )
  @test.assert_eq(
    true,
    _hg_raises(fn() raise {
      hist_weighted_sorted([0.0, 1.0], [1.0], [0.0, 1.0])
    }),
  )
  @test.assert_eq(
    true,
    _hg_raises(fn() raise { hist_weighted_sorted([0.0], [1.0], [0.5]) }),
  )
}

///|
test "sorted histogram requires bins and tolerates out-of-range data" {
  @test.assert_eq(true, _hg_raises(fn() raise { hist_sorted([], [1.0]) }))
  @test.assert_eq(true, _hg_raises(fn() raise { hist_sorted([0.0], [1.0]) }))
  // Empty data must be a typed error, not an index panic on x[0].
  @test.assert_eq(true, _hg_raises(fn() raise { hist_sorted([0.0, 1.0], []) }))
  @test.assert_eq(
    true,
    _hg_raises(fn() raise { hist_weighted_sorted([0.0, 1.0], [], []) }),
  )
  // Everything below the first edge: no counts, no crash.
  let (b, c) = hist_sorted([0.0, 1.0, 2.0], [-5.0, -1.0])
  @test.assert_eq(3, b.length())
  @test.assert_eq([0, 0], c)
  // Interior data lands in the half-open bins; the last edge is inclusive.
  let (_, c2) = hist_sorted([0.0, 1.0, 2.0], [0.0, 0.5, 1.0, 1.5, 2.0])
  @test.assert_eq([2, 3], c2)
  // Above the last edge: dropped, not folded into the last bin.
  let (_, c3) = hist_sorted([0.0, 1.0, 2.0], [3.0, 4.0])
  @test.assert_eq([0, 0], c3)
}

///|
test "weighted sorted histogram handles below-range data" {
  let ((b, c), wc) = hist_weighted_sorted([0.0, 1.0, 2.0], [1.0, 2.0, 3.0], [
    -0.5, 0.5, 1.5,
  ])
  @test.assert_eq(3, b.length())
  @test.assert_eq([1, 1], c)
  @test.assert_eq([2.0, 3.0], wc)
}

///|
test "normalisation rejects a zero total" {
  let empty : Histogram = {
    bins: [0.0, 1.0],
    counts: [0, 0],
    weighted_counts: None,
    normalised_counts: None,
    density: None,
  }
  @test.assert_eq(true, _hg_raises(fn() raise { normalise(empty) }))
  @test.assert_eq(true, _hg_raises(fn() raise { normalise_density(empty) }))
  let wempty : Histogram = { ..empty, weighted_counts: Some([0.0, 0.0]), }
  @test.assert_eq(true, _hg_raises(fn() raise { normalise(wempty) }))
  @test.assert_eq(true, _hg_raises(fn() raise { normalise_density(wempty) }))
}

///|
test "normalisation preserves the distribution" {
  let h : Histogram = {
    bins: [0.0, 1.0, 2.0],
    counts: [1, 3],
    weighted_counts: None,
    normalised_counts: None,
    density: None,
  }
  match normalise(h).normalised_counts {
    None => fail("normalise: counts not produced")
    Some(nc) => {
      @test.assert_eq(2, nc.length())
      @test.assert_eq(true, (nc[0] - 0.25).abs() < 1.0e-12)
      @test.assert_eq(true, (nc[1] - 0.75).abs() < 1.0e-12)
    }
  }
  // Density integrates to one over the bin widths.
  match normalise_density(h).density {
    None => fail("normalise_density: density not produced")
    Some(d) => @test.assert_eq(true, (d[0] + d[1] - 1.0).abs() < 1.0e-12)
  }
  let wh : Histogram = { ..h, weighted_counts: Some([2.0, 6.0]), }
  match normalise(wh).normalised_counts {
    None => fail("normalise: weighted counts not produced")
    Some(nc) => @test.assert_eq(true, (nc[0] - 0.25).abs() < 1.0e-12)
  }
  match normalise_density(wh).density {
    None => fail("normalise_density: weighted density not produced")
    Some(d) => @test.assert_eq(true, (d[0] + d[1] - 1.0).abs() < 1.0e-12)
  }
}
