#!/usr/bin/env bash
# 安装 MoonBit 并校验标准库清单（core）可用。
#
# 背景：2026-12-09，astrolabe 的 CI 里 `moon test --target js` 失败，根因不是代码：
#
#   Error: Failed to resolve the module dependency graph
#   Caused by:
#       0: Cannot inject the standard library `moonbitlang/core`
#       1: Cannot load the standard-library module manifest in `/home/runner/.moon/lib/core`
#       2: Missing dependency manifest `moon.mod`.
#
# 工具链装完但 `~/.moon/lib/core` 没就绪，失败却表现成「测试挂了」。owl-mbt 用的是同一套安装方式，
# 5 个 job 各自复制那三行命令，谁也没验证 core 是否真的落地。这里把安装收成一处并显式校验：
# 清单不在就清掉重装一次，仍不在才红，并把目录状态打出来，免得又变成一条看不懂的测试失败。
## 用法（CI 里由 nick-fields/retry 包裹，失败会自动重试整段）：
#   bash scripts/ci/install_moonbit.sh
set -uo pipefail

VERSION="${MOONBIT_VERSION:-latest}"
MOON_BIN="$HOME/.moon/bin/moon"
CORE_MANIFEST="$HOME/.moon/lib/core/moon.mod"

install_once() {
  echo "== 安装 MoonBit ($VERSION) =="
  curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash -s -- "$VERSION" || true
  export PATH="$HOME/.moon/bin:$PATH"
  if [ ! -x "$MOON_BIN" ]; then
    echo "::warning::未找到 $MOON_BIN，安装可能失败"
    return 1
  fi
  "$MOON_BIN" version || true
  return 0
}

core_ready() {
  [ -f "$CORE_MANIFEST" ]
}

install_once
if ! core_ready; then
  echo "::warning::core 清单缺失（$CORE_MANIFEST），清理后重装一次"
  rm -rf "$HOME/.moon/lib/core"
  install_once
fi

if ! core_ready; then
  echo "::error::MoonBit core 清单仍缺失：$CORE_MANIFEST"
  echo "---- $HOME/.moon/lib ----"
  ls -la "$HOME/.moon/lib" 2>/dev/null || true
  echo "---- $HOME/.moon/lib/core（若存在）----"
  ls -la "$HOME/.moon/lib/core" 2>/dev/null || true
  exit 1
fi

echo "core 清单就绪：$CORE_MANIFEST"
echo "$HOME/.moon/bin" >>"${GITHUB_PATH:-/dev/null}"
"$MOON_BIN" update