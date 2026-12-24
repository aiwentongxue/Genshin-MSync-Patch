#!/bin/zsh -f
set -euo pipefail
cd "${0:A:h:h}"
name=Genshin-MSync-Patch-v1.1.0
mkdir -p dist
tmp=$(mktemp -d "$PWD/dist/.build.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
stage="$tmp/$name"
mkdir -p "$stage/scripts"
cp README.md LICENSE SOURCE_OFFER.md THIRD_PARTY_NOTICES.md docs/VERIFICATION.md 安装补丁.command 诊断环境.command 一键恢复.command "$stage/"
cp scripts/genshin-msync-patch "$stage/scripts/"
chmod 755 "$stage"/*.command "$stage/scripts/genshin-msync-patch"
cd "$tmp"
# Use explicit UTF-8 names and deterministic permissions in the archive.
python3 - "$name" <<'PY_ZIP'
from pathlib import Path
from sys import argv
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root = Path(argv[1])
with ZipFile(str(root) + ".zip", "w") as archive:
    for item in sorted(root.rglob("*")):
        if not item.is_file():
            continue
        info = ZipInfo(item.as_posix(), (2026, 12, 24, 0, 0, 0))
        info.create_system = 3
        info.external_attr = (0o100755 if item.stat().st_mode & 0o111 else 0o100644) << 16
        archive.writestr(info, item.read_bytes(), compress_type=ZIP_DEFLATED)
PY_ZIP
cp "$stage"/{SOURCE_OFFER,THIRD_PARTY_NOTICES,VERIFICATION}.md .
shasum -a 256 "$name.zip" VERIFICATION.md THIRD_PARTY_NOTICES.md SOURCE_OFFER.md > SHA256SUMS
mv -f "$name.zip" *.md SHA256SUMS ..
cd ..
cat SHA256SUMS
