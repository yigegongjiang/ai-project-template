#!/bin/bash
# 用法: install-device.sh DEVELOPMENT_TEAM [UDID]  Release 构建 + 安装到 iPad + 启动; 末行输出 udid=<UDID>
# 不传 UDID: 运行时选取唯一已连接的实体 iPad。设备信息会变, 不写入仓库。
set -euo pipefail

# iOS 真机只接受带 provisioning profile 的签名; ad-hoc 签名无法安装。
[ -n "${1:-}" ] || {
  echo "install-device.sh: 用法: install-device.sh DEVELOPMENT_TEAM [UDID]" >&2
  exit 1
}
team="$1"
udid="${2:-}"
bundle_id="com.yigegongjiang.jj-template"

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
built_app="$project_dir/build/Build/Products/Release-iphoneos/jj-template.app"

if [ -z "$udid" ]; then
  # 只读 properties.*: devicectl 已声明 hardwareProperties 等旧字段将移除。
  devices="$(xcrun devicectl list devices --quiet --omit-deprecated-fields-in-json --json-output -)"
  ipads='.result.devices[] | .properties
    | select(.hardware.reality == "physical" and .hardware.deviceType == "iPad")'
  udid="$(jq -r "[$ipads | select(.connection.state == \"connected\") | .hardware.udid]
    | if length == 1 then .[0] else empty end" <<<"$devices")"
  [ -n "$udid" ] || {
    echo "install-device.sh: 需恰好 1 台已连接 iPad, 否则传 UDID 作第二参数。已配对实体 iPad (state udid name):" >&2
    jq -r "$ipads | [.connection.state, .hardware.udid, .state.name] | @tsv" <<<"$devices" >&2
    exit 1
  }
fi

cd "$project_dir"
xcodebuild -project jj-template.xcodeproj -scheme jj-template \
  -configuration Release -derivedDataPath build -destination "id=$udid" \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
  CODE_SIGN_STYLE=Automatic "DEVELOPMENT_TEAM=$team" \
  build

test -x "$built_app/jj-template"
codesign --verify --strict "$built_app"

# iPad 锁屏 / Developer Mode 关闭时以下两步失败; 解锁后重跑。
xcrun devicectl device install app --device "$udid" "$built_app"
xcrun devicectl device process launch --device "$udid" --terminate-existing "$bundle_id"
printf '已安装并启动: %s\nudid=%s\n' "$bundle_id" "$udid"
