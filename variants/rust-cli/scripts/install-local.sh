#!/bin/bash
# 用法: install-local.sh  Release 构建 + 安装到 ~/.local/bin/jj-template + 运行 --version 验证
set -euo pipefail

name="jj-template"
bin_dir="$HOME/.local/bin"
project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$project_dir"
cargo build --release

mkdir -p "$bin_dir"
# 同目录临时文件 + mv = 原子替换: 正在运行的旧版不受影响。
tmp="$(mktemp "$bin_dir/.$name.install.XXXXXXXX")"
trap 'rm -f -- "$tmp"' EXIT
install -m 755 "target/release/$name" "$tmp"
"$tmp" --version
mv -f "$tmp" "$bin_dir/$name"

printf '已安装: %s\n' "$bin_dir/$name"
