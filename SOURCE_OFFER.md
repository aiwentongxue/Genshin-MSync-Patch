# 差异来源与重建

本包提供完整的 zsh 安装脚本，无需下载独立的二进制载荷。安装时从用户本机的 [CrossOver Preview](https://www.codeweavers.com/preview/download) 原版生成副本。原版及修复版 ntdll.so 均未随包分发。

## Preview 20261223

| 项目 | 值 |
| --- | --- |
| Preview | 20261223 / 27.0.0.41531 |
| Wine | wine-12.0-rc2-8967-ga92c2647f93 |
| 模块 | Contents/SharedSupport/CrossOver/lib/wine/aarch64-unix/ntdll.so |
| 原版 SHA-256 | `c1a5a1c1443af3e5140a5e6a79a70102b3b7d1b396b9a32a8fd66cc88849ab80` |
| 写入后、重签前 SHA-256 | `a622261b288a2b1f08c1b1600affd237d7d0e94ec6cace2b521b36082978053e` |
| 重签后 SHA-256 | `6e69f02d9d80fb720e59b8e72c9d695d936b6824b86b23b3fa1b7bc49a0debda` |

`select_build` 按日期和构建号选择差异。20261223 在 `0x2CAC4` 写入 12 字节条件分支，读取 MSync 缓存状态，并在 `0x449DC` 改写 4 字节调用指令。仅当 MSync 关闭时才调用原来的 `close`。

## Preview 20261211

| 项目 | 值 |
| --- | --- |
| Preview | 20261211 / 27.0.0.41428 |
| Wine | wine-11.23-8960-gaa9ede6446f |
| 模块 | Contents/SharedSupport/CrossOver/lib/wine/aarch64-unix/ntdll.so |
| 原版 SHA-256 | `127f0c0f22a1958cb5f1e092c2174253c88db5271a34751dc6bd4bcb4e3cf149` |
| 写入后、重签前 SHA-256 | `61d970aab85fbcb35f2b54d6f802ac3ea1503ea8417b52a09898e7433de8238e` |
| 实测修复版 SHA-256 | `45ab53537fc7132662c69cfc5f28d9814d09ea03cf81c58c993b7bdedb6598eb` |

20261211 在偏移 `0x3A9E4` 写入 12 字节条件分支，在 `0x4408C` 改写 4 字节调用指令。

两个版本的外层 App 重签时保留原标识符及 entitlements。内部 Wine 加载器保留官方签名。

## 生成修复副本

在 macOS 下完整解压安装包，运行 `/bin/zsh -f ./安装补丁.command`。工具会校验表中三个摘要。各系统的本地签名结果如有差异，工具会停止，避免生成未经验证的副本。

## 从项目源码打包

打包使用 Python 3 写入 UTF-8 文件名与执行权限。运行安装包仅使用 macOS 自带工具。

```zsh
./scripts/build-release.sh
./scripts/verify-release.sh dist/Genshin-MSync-Patch-v1.1.0.zip
./tests/regression.zsh
```

回归测试需要本机安装匹配的官方 Preview。它在独立临时目录创建副本，结束后清理测试目录。
