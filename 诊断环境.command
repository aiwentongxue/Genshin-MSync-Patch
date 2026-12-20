#!/bin/zsh -f
if [[ ! -r "${0:A:h}/scripts/genshin-msync-patch" ]]; then
  print -u2 '缺少安装脚本。请完整解压 ZIP，保留 scripts 文件夹和 .command 在同一目录。'
  exit 1
fi
exec /bin/zsh -f "${0:A:h}/scripts/genshin-msync-patch" diagnose "$@"
