#!/bin/zsh -f
set -euo pipefail
root=${0:A:h:h}
zipfile=${1:-$root/dist/Genshin-MSync-Patch-v1.1.0.zip}
zipfile=${zipfile:A}
tmp=$(mktemp -d -t GenshinMSyncVerify)
trap 'rm -rf -- "$tmp"' EXIT
cd "${zipfile:h}"
[[ ${zipfile:t} == Genshin-MSync-Patch-v1.1.0.zip ]]
shasum -a 256 -c SHA256SUMS
ditto -x -k "$zipfile" "$tmp"
cd "$tmp/${zipfile:t:r}"
files=(README.md LICENSE THIRD_PARTY_NOTICES.md SOURCE_OFFER.md 一键恢复.command 安装补丁.command 诊断环境.command scripts/genshin-msync-patch)
for f in $files; do
  [[ -f "$f" && ! -L $f ]]
  cmp "$f" "$root/$f"
done
cmp VERIFICATION.md "$root/docs/VERIFICATION.md"
for f in VERIFICATION.md THIRD_PARTY_NOTICES.md SOURCE_OFFER.md; do cmp "$f" "${zipfile:h}/$f"; done
items=(**/*(D^/))
[[ $#items == 9 ]]
for f in *.command scripts/genshin-msync-patch; do
  [[ -x $f ]]
  /bin/zsh -n "$f"
done
print 'ZIP 内容、执行权限、校验值和脚本语法均通过。'
if [[ ${2:-} == --integration ]]; then "$root/tests/regression.zsh" "$PWD"; fi
