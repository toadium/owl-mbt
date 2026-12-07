///|
/// Colorful log formatting (0.3.12): every level gets its own ANSI color when
/// `colorful` is on, and the plain branch is used when it is off.

///|
test "format_msg colors each level" {
  let lg = @misc.make_logger()
  @misc.set_level(lg, @misc.level_debug())
  @misc.set_colorful(lg, true)
  let debug = @misc.format_msg(lg, @misc.level_debug(), "d")
  @test.assert_eq(true, debug.contains("\u{1b}[36m"))
  @test.assert_eq(true, debug.contains("d"))
  let warn = @misc.format_msg(lg, @misc.level_warn(), "w")
  @test.assert_eq(true, warn.contains("\u{1b}[33m"))
  let fatal = @misc.format_msg(lg, @misc.level_fatal(), "f")
  @test.assert_eq(true, fatal.contains("\u{1b}[35m"))
  @test.assert_eq(true, fatal.contains("\u{1b}[0m"))
}

///|
test "format_msg falls back to plain text" {
  let lg = @misc.make_logger()
  @misc.set_colorful(lg, false)
  let msg = @misc.format_msg(lg, @misc.level_info(), "hello")
  @test.assert_eq(true, msg.contains("hello"))
  @test.assert_eq(false, msg.contains("\u{1b}["))
}

///|
test "format_msg respects the level threshold" {
  let lg = @misc.make_logger()
  // Default level is INFO: DEBUG is filtered out.
  @test.assert_eq("", @misc.format_msg(lg, @misc.level_debug(), "hidden"))
  @test.assert_eq(false, @misc.should_print(lg, @misc.level_debug()))
  @test.assert_eq(true, @misc.should_print(lg, @misc.level_error()))
}
