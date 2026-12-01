#!/bin/bash
# 用法: release.sh [minor] DEVELOPMENT_TEAM [UDID]  默认递增 PATCH; UDID 省略时由 install-device.sh 自动选取
# 前提: 改动 + CHANGELOG.md 顶部 `## [Unreleased]` 段已 commit 到当前分支, 工作区干净。
# 流程: 锁定发布 -> rebase 到主分支 -> 验证 -> 按主分支版本号重算 -> 查 tag 未占用 -> 写版本 / changelog
#       -> 预部署 -> commit -> merge --ff-only -> annotated tag -> push (有 remote 时)。
# 任一步失败即停。MUST 以脚本执行: Bash 工具的 shell 是 zsh, 内联 `set -e` 无效, 管道会吞掉失败。
set -euo pipefail

bump="patch"
if [ "${1:-}" = minor ]; then
  bump=minor
  shift
fi
team="${1:-}"
udid="${2:-}"

fail() {
  echo "release: $*" >&2
  exit 1
}

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$project_dir"

# 版本号变更前拒绝: 真机只装带 provisioning profile 的签名。
[ -n "$team" ] || fail "用法: release.sh [minor] DEVELOPMENT_TEAM [UDID]"

# 主分支 = 主 checkout (worktree 列表首项) 检出的分支; 不写死分支名。
main_dir="$(git worktree list --porcelain | awk '/^worktree / { print substr($0, 10); exit }')"
main="$(git -C "$main_dir" branch --show-current)"
[ -n "$main" ] || fail "主 checkout 未检出分支"
branch="$(git branch --show-current)"
[ -n "$branch" ] || fail "detached HEAD"
[ -z "$(git status --porcelain)" ] || fail "工作区不干净, 先 commit 改动"
grep -q '^## \[Unreleased\]$' CHANGELOG.md || fail "CHANGELOG.md 缺少 '## [Unreleased]' 段"

lock="$(git rev-parse --path-format=absolute --git-common-dir)/release.lock"
mkdir "$lock" || fail "无法获取发布锁: $lock"
restore_files=0
cleanup() {
  if [ "$restore_files" = 1 ]; then
    git restore -- version.xcconfig CHANGELOG.md || echo "release: 无法恢复版本文件" >&2
  fi
  rmdir "$lock"
}
trap cleanup EXIT
[ -z "$(git -C "$main_dir" status --porcelain)" ] || fail "主 checkout 不干净"

remote="$(git remote)"
if [ -n "$remote" ]; then
  # --exit-code: 2 = 远端无该分支 (首次发布前的空仓库), 跳过同步检查; 其他非 0 = 查询失败。
  if git ls-remote --exit-code --heads origin "refs/heads/$main" >/dev/null; then
    git fetch origin "refs/heads/$main"
    git merge-base --is-ancestor FETCH_HEAD "$main" || fail "本地 $main 落后 origin/$main"
  else
    [ $? -eq 2 ] || fail "查询 origin 失败"
  fi
fi
main_commit="$(git rev-parse "refs/heads/$main")"
[ "$branch" = "$main" ] || git rebase "$main_commit"

swiftformat --lint Sources
swiftlint --strict

read_setting() {
  git show "$main_commit:version.xcconfig" | awk -F' *= *' -v key="$1" '$1 == key { print $2 }'
}
current="$(read_setting MARKETING_VERSION)"
build="$(read_setting CURRENT_PROJECT_VERSION)"
IFS=. read -r major minor patch <<<"$current"
case "$bump" in
  minor) version="$major.$((minor + 1)).0" ;;
  *) version="$major.$minor.$((patch + 1))" ;;
esac
tag="v$version"

git rev-parse -q --verify "refs/tags/$tag" >/dev/null && fail "本地已存在 tag $tag"
if [ -n "$remote" ]; then
  if git ls-remote --exit-code --tags origin "refs/tags/$tag" >/dev/null; then
    fail "origin 已存在 tag $tag"
  else
    [ $? -eq 2 ] || fail "查询 origin tag 失败"
  fi
fi

# 构建检查期间若主分支或工作区已变化, 在预部署前退出。
[ "$(git rev-parse "refs/heads/$main")" = "$main_commit" ] || fail "主分支已前进, 请重试"
[ -z "$(git -C "$main_dir" status --porcelain)" ] || fail "主 checkout 不干净"
restore_files=1

sed -i '' "s/^## \[Unreleased\]$/## [$version] - $(date +%F)/" CHANGELOG.md
sed -i '' -e "s/^MARKETING_VERSION = .*/MARKETING_VERSION = $version/" \
  -e "s/^CURRENT_PROJECT_VERSION = .*/CURRENT_PROJECT_VERSION = $((build + 1))/" version.xcconfig

./scripts/install-device.sh "$team" ${udid:+"$udid"}

git commit -m "chore(release): $tag" -- version.xcconfig CHANGELOG.md
restore_files=0

[ "$branch" = "$main" ] || git -C "$main_dir" merge --ff-only "$branch"
git tag -a "$tag" -m "$tag" "$main"
if [ -n "$remote" ]; then
  git push --atomic origin "$main" "$tag"
fi
echo "已发布 $tag"
