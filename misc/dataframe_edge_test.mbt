///|
/// DataFrame edge tests (0.3.11): string-first frames, empty frames, the raw
/// column accessors, empty-column statistics, and the int/string branches of
/// `dataframe_to_string`.

///|
fn _df_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "make_dataframe derives row count from a string first column" {
  let df = @misc.make_dataframe([
    @misc.string_column("s", ["a", "b", "c"]),
    @misc.int_column("i", [1, 2, 3]),
  ])
  @test.assert_eq(3, @misc.num_rows(df))
  @test.assert_eq(2, @misc.num_cols(df))
  @test.assert_eq(["s", "i"], @misc.col_names(df))
}

///|
test "make_dataframe accepts an empty column list" {
  let df = @misc.make_dataframe([])
  @test.assert_eq(0, @misc.num_rows(df))
  @test.assert_eq(0, @misc.num_cols(df))
  @test.assert_eq("\n", @misc.dataframe_to_string(df))
}

///|
test "raw column accessors return the stored arrays" {
  let f = @misc.float_column("f", [1.5, 2.5])
  let i = @misc.int_column("i", [3, 4])
  let s = @misc.string_column("s", ["x", "y"])
  @test.assert_eq([1.5, 2.5], @misc.get_float_data(f))
  @test.assert_eq([3, 4], @misc.get_int_data(i))
  @test.assert_eq(["x", "y"], @misc.get_string_data(s))
}

///|
test "col_mean of an empty float column is 0" {
  let df = @misc.make_dataframe([@misc.float_column("f", [])])
  @test.assert_eq(0.0, @misc.col_mean(df, "f"))
}

///|
test "col_min walks past the first element" {
  let df = @misc.make_dataframe([@misc.float_column("f", [3.0, 2.0, 1.0])])
  @test.assert_eq(1.0, @misc.col_min(df, "f"))
  @test.assert_eq(3.0, @misc.col_max(df, "f"))
  @test.assert_eq(
    true,
    _df_raises(fn() raise { @misc.col_min(df, "nope") |> ignore }),
  )
}

///|
test "dataframe_to_string renders int and string columns" {
  let df = @misc.make_dataframe([
    @misc.float_column("f", [1.5]),
    @misc.int_column("i", [7]),
    @misc.string_column("s", ["q"]),
  ])
  let s = @misc.dataframe_to_string(df)
  @test.assert_eq(true, s.contains("f\t"))
  @test.assert_eq(true, s.contains("i\t"))
  @test.assert_eq(true, s.contains("s\t"))
  @test.assert_eq(true, s.contains("7\t"))
  @test.assert_eq(true, s.contains("q\t"))
  // Two header+row line breaks.
  @test.assert_eq(true, s.contains("\n"))
}
