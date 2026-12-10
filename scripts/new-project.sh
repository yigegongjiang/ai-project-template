#!/bin/bash
# 用法: new-project.sh <variant> <name> [parent-dir]
#   variant = variants/ 下目录名; name = 新项目名 (小写字母开头, 仅 a-z 0-9 -; CLI variant 另可 _)
#   parent-dir 默认 = 模板仓库的上级目录 (与其他 sub project 并列)
# 产出: <parent-dir>/<name>/ = base/ + variants/<variant>/; 占位名 jj-template -> <name>;
#       git init + origin (与模板仓库同 host / owner) + 初始 commit。不访问网络。
set -euo pipefail

token="jj-template"
template_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

fail() {
  echo "new-project: $*" >&2
  exit 1
}

variant="${1:-}"
name="${2:-}"
parent="${3:-$(dirname -- "$template_dir")}"
variants="$(find "$template_dir/variants" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort | tr '\n' ' ')"
[ "$#" -ge 2 ] && [ "$#" -le 3 ] && [ -n "$name" ] || fail "用法: new-project.sh <variant> <name> [parent-dir]; variant: $variants"
[[ "$variant" =~ ^[a-z][a-z0-9-]*$ && -d "$template_dir/variants/$variant" ]] || fail "未知 variant: $variant"
# 下划线只放行 CLI variant: App 的 Bundle ID / Worker 名不接受 `_`。
name_pattern='^[a-z][a-z0-9-]*$'
case "$variant" in
  rust-cli | shell-cli) name_pattern='^[a-z][a-z0-9_-]*$' ;;
esac
[[ "$name" =~ $name_pattern ]] || fail "name 须小写字母开头, 仅含 a-z 0-9 - (CLI variant 另可 _)"
[[ "$name" != *"$token"* ]] || fail "name 不可包含占位名 $token"
[ -d "$parent" ] || fail "parent-dir 不存在: $parent"
dest="$(cd -- "$parent" && pwd)/$name"
[ ! -e "$dest" ] && [ ! -L "$dest" ] || fail "已存在: $dest"

# 只替换仓库名: 新项目与模板同 host 别名 + owner, 账号信息不写进脚本。
template_origin="$(git -C "$template_dir" remote get-url origin)"
origin="${template_origin%/*}/$name.git"

staging="$(mktemp -d)"
created_dest=0
cleanup() {
  rm -rf -- "$staging"
  if [ "$created_dest" = 1 ]; then
    rm -rf -- "$dest"
  fi
}
trap cleanup EXIT

# 复制已跟踪 + 未忽略的文件 (未提交改动也生效; 构建产物被 .gitignore 排除); tar 保留 symlink + 可执行位。
(
  cd "$template_dir"
  git ls-files -z --cached --others --exclude-standard -- base "variants/$variant" |
    while IFS= read -r -d '' path; do
      if [ -e "$path" ] || [ -L "$path" ]; then printf '%s\0' "$path"; fi
    done |
    tar --null -T - -cf -
) | tar -xf - -C "$staging"

mkdir "$dest"
created_dest=1
cp -R "$staging/base/." "$dest/"
cp -R "$staging/variants/$variant/." "$dest/"

# 路径改名: -depth 先子后父, 父目录改名不影响已处理的子路径。
find "$dest" -depth -name "*$token*" -print0 |
  while IFS= read -r -d '' path; do
    mv "$path" "$(dirname -- "$path")/$(basename -- "$path" | sed "s/$token/$name/g")"
  done

# 内容替换: 只改普通文本文件 (-type f 跳过 symlink, grep -I 跳过图片等二进制)。
# shellcheck disable=SC2016
find "$dest" -type f -exec /bin/bash -e -c '
  token="$1"
  name="$2"
  shift 2
  for file do
    if grep -qI -- "$token" "$file"; then
      sed -i "" "s/$token/$name/g" "$file"
    else
      [ "$?" -eq 1 ] || exit 1
    fi
  done
' _ "$token" "$name" {} +

leftover="$( { find "$dest" -name "*$token*"; find "$dest" -type f -exec grep -lI -e "$token" -e ai-project-template {} + || true; } )"
[ -z "$leftover" ] || fail "残留模板标识: $leftover"

git -C "$dest" init -q -b master
git -C "$dest" remote add origin "$origin"
git -C "$dest" add -A
git -C "$dest" commit -q -m "chore: init $variant skeleton"
created_dest=0
printf '已生成: %s\norigin: %s\n' "$dest" "$origin"
