# 差异来源与重建

本包提供完整的 zsh 安装脚本，无需下载独立的二进制载荷。安装时从用户本机的 [CrossOver Preview](https://www.codeweavers.com/preview/download) 原版生成副本。原版及修复版 ntdll.so 均未随包分发。

| 项目 | 值 |
| --- | --- |
| Preview | 20261211 / 27.0.0.41428 |
| Wine | wine-11.23-8960-gaa9ede6446f |
| 模块 | Contents/SharedSupport/CrossOver/lib/wine/aarch64-unix/ntdll.so |
| 原版 SHA-256 | `127f0c0f22a1958cb5f1e092c2174253c88db5271a34751dc6bd4bcb4e3cf149` |
| 写入后、重签前 SHA-256 | `61d970aab85fbcb35f2b54d6f802ac3ea1503ea8417b52a09898e7433de8238e` |
| 实测修复版 SHA-256 | `45ab53537fc7132662c69cfc5f28d9814d09ea03cf81c58c993b7bdedb6598eb` |

`scripts/genshin-msync-patch` 中的 `apply_delta` 在偏移 `0x3A9E4` 写入 12 字节条件分支，在 `0x4408C` 改写 4 字节调用指令。外层 App 重签时保留原标识符及 entitlements。内部 Wine 加载器保留官方签名。

## 生成修复副本

在 macOS 下完整解压安装包，运行 `/bin/zsh -f ./安装补丁.command`。工具会校验表中三个摘要。各系统的本地签名结果如有差异，工具会停止，避免生成未经验证的副本。

## 从项目源码打包

打包使用 Python 3 写入 UTF-8 文件名与执行权限。运行安装包仅使用 macOS 自带工具。

```zsh
./scripts/build-release.sh
./scripts/verify-release.sh dist/Genshin-MSync-Patch-v1.0.0.zip
./tests/regression.zsh
```

回归测试需要本机安装匹配的官方 Preview。它在独立临时目录创建副本，结束后清理测试目录。
