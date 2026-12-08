///|
/// 降序排序在遇到相等元素时会走比较器的第三分支（返回 0）。
/// 此前所有降序用例的输入都互不相等，这条分支从未执行。
test "sort_descending_handles_duplicates" {
  @test.assert_eq(
    [3.0, 2.0, 1.0, 1.0],
    @stats.sort([1.0, 3.0, 1.0, 2.0], inc=false),
  )
  @test.assert_eq([2.0, 2.0, 2.0], @stats.sort([2.0, 2.0, 2.0], inc=false))
  // 与升序互为镜像：desc[i] == asc[n-1-i]
  let asc = @stats.sort([0.5, -1.0, 4.0, 4.0], inc=true)
  let desc = @stats.sort([0.5, -1.0, 4.0, 4.0], inc=false)
  let n = asc.length()
  for i in 0..<n {
    @test.assert_eq(asc[i], desc[n - 1 - i])
  }
}
