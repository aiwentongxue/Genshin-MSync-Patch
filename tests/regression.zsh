#!/bin/zsh -f
# Run from source or against the directory extracted from the release archive.
emulate -LR zsh
set -eu
setopt pipefail
tests=${0:A:h}
root=${1:-${0:A:h:h}}
root=${root:A}
src=${2:-/Applications/CrossOver Preview.app}
src=${src:A}
tmp=$(mktemp -d -t GenshinMSyncTests)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/home"
out="$tmp/测试路径 Apps"
name='CrossOver Preview-Genshin-MSyncFix.app'
target="$out/$name"
lib=Contents/SharedSupport/CrossOver/lib/wine/aarch64-unix/ntdll.so
mkdir -p "$out" "$HOME"
function run_tool {
  local cmd="$root/$1.command"; shift
  "$cmd" --no-reveal --output-dir "$out" "$@"
}
function reject {
  local pattern=$1; shift
  if run_tool "$@" > "$tmp/out" 2>&1; then cat "$tmp/out"; print -u2 "Unexpected success: $*"; exit 1; fi
  grep -Fq "$pattern" "$tmp/out" || { cat "$tmp/out"; exit 1; }
  print "PASS  $pattern"
}
build=$(plutil -extract CFBundleVersion raw -o - "$src/Contents/Info.plist")
case $build in
  27.0.0.41531) expected=6e69f02d9d80fb720e59b8e72c9d695d936b6824b86b23b3fa1b7bc49a0debda; mismatched=20261211 ;;
  27.0.0.41428) expected=45ab53537fc7132662c69cfc5f28d9814d09ea03cf81c58c993b7bdedb6598eb; mismatched=20261223 ;;
  *) print -u2 "Unsupported original: $build"; exit 1 ;;
esac
before=$(shasum -a 256 "$src/$lib" "$src/Contents/MacOS/CrossOver Preview" "$src/Contents/_CodeSignature/CodeResources")
reject '找不到原版' 安装补丁 --source "$tmp/absent.app"
reject '目标目录不能' 安装补丁 --output-dir "$src/Contents"
fake="$tmp/Preview.app"
mkdir -p "$fake/Contents"
cp "$src/Contents/Info.plist" "$fake/Contents"
plutil -replace CFBundleVersion -string '27.0.0.00000' "$fake/Contents/Info.plist"
reject '仅支持' 安装补丁 --source "$fake"
cp "$src/Contents/Info.plist" "$fake/Contents"
plutil -replace CFBundleShortVersionString -string "$mismatched" "$fake/Contents/Info.plist"
reject '仅支持' 安装补丁 --source "$fake"
cp "$src/Contents/Info.plist" "$fake/Contents"
reject '找不到完整' 安装补丁 --source "$fake"
mkdir -p "$fake/${lib:h}/wine.app/Contents/MacOS"
cp /usr/bin/true "$fake/${lib:h}/wine.app/Contents/MacOS/wine"
print -n invalid > "$fake/$lib"
reject '原版模块校验不符' 安装补丁 --source "$fake"
cp "$src/$lib" "$fake/$lib"
reject '签名无效' 安装补丁 --source "$fake"
print -n keep > "$target"
reject '同名项目已存在' 安装补丁
reject '安装记录或副本校验不符' 一键恢复 --yes
[[ $(<"$target") == keep ]]
rm "$target"
ln -s "$src" "$target"
reject '同名项目已存在' 安装补丁
reject '安装记录或副本校验不符' 一键恢复 --yes
[[ -L $target ]]
unlink "$target"
zmodload zsh/system
zsystem flock -f fd "$HOME/Library/Application Support/Genshin-MSync-Patch/operation.lock"
reject '已有安装' 安装补丁
zsystem flock -u $fd
run_tool 安装补丁 --source "$src"
[[ -d $target && ! $target/$lib -ef $src/$lib ]]
[[ $(shasum -a 256 "$target/$lib" | cut -d ' ' -f1) == "$expected" ]]
codesign --verify --deep --strict "$target"
cmp "$src/Contents/SharedSupport/CrossOver/lib/wine/x86_64-unix/ntdll.so" "$target/Contents/SharedSupport/CrossOver/lib/wine/x86_64-unix/ntdll.so"
plutil -replace CFBundleVersion -string '27.0.0.00000' "$fake/Contents/Info.plist"
reject '与当前原版构建不同' 安装补丁 --source "$fake"
# Exercise the actual ARM64 call targets, with a fresh MSync cache per run.
xcrun clang -arch arm64 -Wall -Wextra -Werror "$tests/alert-fd.c" -o "$tmp/alert-fd"
for flag in 0 1; do
  WINEMSYNC=$flag "$tmp/alert-fd" "$build" original "$src/$lib"
  WINEMSYNC=$flag "$tmp/alert-fd" "$build" patched "$target/$lib"
done
inode=$(stat -f %i "$target")
run_tool 诊断环境 --source "$src"
run_tool 安装补丁 --source "$src"
[[ $inode == $(stat -f %i "$target") ]]
run_tool 一键恢复 --source "$src" <<< ''
[[ -d $target ]]
print -n tamper >> "$target/$lib"
reject '安装记录或副本校验不符' 一键恢复 --yes
reject '同名项目已存在' 安装补丁
[[ -d $target && $inode == $(stat -f %i "$target") ]]
after=$(shasum -a 256 "$src/$lib" "$src/Contents/MacOS/CrossOver Preview" "$src/Contents/_CodeSignature/CodeResources")
[[ $before == $after ]]
codesign --verify --deep --strict "$src"
print 'PASS  安装、签名、诊断、重复运行、取消移除、篡改保护及原版完整性'
