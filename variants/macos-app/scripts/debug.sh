#!/bin/bash
# 用法: debug.sh DEVELOPMENT_TEAM    构建 + 重启本 worktree 的 Debug 实例
#       debug.sh quit                退出本 worktree 的 Debug 实例
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
built_app="$project_dir/build/Build/Products/Debug/jj-template Debug.app"
executable="$built_app/Contents/MacOS/jj-template Debug"
tag="$(basename "$project_dir")"

# 各 worktree 产物路径唯一: 按可执行文件路径精确匹配, 只处理本 worktree 的实例, 不影响其他 worktree。
instance_pids() {
  ps -axo pid=,comm= | awk -v exe="$executable" '{ pid = $1; sub(/^ *[0-9]+ /, ""); if ($0 == exe) print pid }'
}

quit_instances() {
  local pids
  pids="$(instance_pids)"
  [ -z "$pids" ] && return 0
  xargs kill <<<"$pids"
  for _ in $(seq 50); do
    [ -z "$(instance_pids)" ] && return 0
    sleep 0.1
  done
  echo "jj-template Debug ($tag) did not quit." >&2
  return 1
}

if [ "${1:-}" = quit ]; then
  quit_instances
  exit
fi

# ad-hoc 签名 = 新身份: macOS 重新弹 TCC 授权, 并覆盖已有授权。
[ -n "${1:-}" ] || { echo "debug.sh: 用法: debug.sh DEVELOPMENT_TEAM (Apple Development 签名的 Team ID)" >&2; exit 1; }

cd "$project_dir"
xcodebuild -project jj-template.xcodeproj -scheme jj-template \
  -configuration Debug -derivedDataPath build -destination 'platform=macOS' \
  CODE_SIGN_STYLE=Automatic "CODE_SIGN_IDENTITY=Apple Development" "DEVELOPMENT_TEAM=$1" \
  build

quit_instances
# -n: 同一 bundle id 允许多实例并存; -g: 后台启动, 不抢前台。
open -n -g --env "DEBUG_INSTANCE_TAG=$tag" "$built_app"
for _ in $(seq 50); do
  pid="$(instance_pids)"
  if [ -n "$pid" ]; then
    echo "pid=$pid tag=$tag"
    exit 0
  fi
  sleep 0.1
done
echo "jj-template Debug ($tag) did not start." >&2
exit 1
