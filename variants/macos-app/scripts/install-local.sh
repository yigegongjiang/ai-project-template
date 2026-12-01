#!/bin/bash
# 用法: install-local.sh DEVELOPMENT_TEAM  Release 构建 + 安装到 /Applications/jj-template.app + 启动
set -euo pipefail

# ad-hoc 签名 = 新身份: macOS 重新弹 TCC 授权, 已安装 App 的授权失效。
[ -n "${1:-}" ] || { echo "install-local.sh: 用法: install-local.sh DEVELOPMENT_TEAM (Apple Development 签名的 Team ID)" >&2; exit 1; }

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
built_app="$project_dir/build/Build/Products/Release/jj-template.app"
installed_app="/Applications/jj-template.app"

cd "$project_dir"
xcodebuild -project jj-template.xcodeproj -scheme jj-template \
  -configuration Release -derivedDataPath build -destination 'platform=macOS' \
  CODE_SIGN_STYLE=Automatic "CODE_SIGN_IDENTITY=Apple Development" "DEVELOPMENT_TEAM=$1" \
  build

# 构建 / 产物检查失败时保留旧版。
test -x "$built_app/Contents/MacOS/jj-template"
codesign --verify --strict "$built_app"

staging="$(mktemp -d "/Applications/.jj-template.install.XXXXXXXX")"
new_app="$staging/jj-template.app"
backup_app="$staging/previous.app"
installed_new=0
installed_ok=0
cleanup() {
  if [ "$installed_ok" = 0 ]; then
    if [ "$installed_new" = 1 ]; then
      quit_app || true
      rm -rf -- "$installed_app" || return
    fi
    if [ -e "$backup_app" ] || [ -L "$backup_app" ]; then
      mv "$backup_app" "$installed_app" || {
        echo "jj-template: previous app saved at $backup_app" >&2
        return
      }
    fi
  fi
  rm -rf -- "$staging"
}
trap cleanup EXIT
ditto "$built_app" "$new_app"
codesign --verify --strict "$new_app"

bundle_id="com.yigegongjiang.jj-template"
# lsappinfo 按 bundle id 查运行中实例; 首次安装前 App 未注册, AppleScript `application id` 会报错, lsappinfo 返回空。
running() {
  [ -n "$(lsappinfo find "bundleid=$bundle_id")" ]
}

quit_app() {
  running || return 0
  osascript -e "tell application id \"$bundle_id\" to quit"
  for _ in $(seq 50); do
    running || return 0
    sleep 0.1
  done
  echo "jj-template did not quit." >&2
  return 1
}

quit_app

if [ -e "$installed_app" ] || [ -L "$installed_app" ]; then
  mv "$installed_app" "$backup_app"
fi
mv "$new_app" "$installed_app"
installed_new=1
open -g "$installed_app" # 后台启动, 不抢前台
for _ in $(seq 50); do
  running && break
  sleep 0.1
done
running || {
  echo "jj-template did not start." >&2
  exit 1
}
installed_ok=1
printf '已安装并打开: %s\n' "$installed_app"
