# Genshin MSync Patch v1.1.0

新增支持 CrossOver Preview 20261223，修复运行《原神》PC 版时，开启 MSync 后连续传送可能出现的卡死、闪退。

## 兼容版本

- Apple 芯片 Mac
- CrossOver Preview `20261223 / 27.0.0.41531`
- CrossOver Preview `20261211 / 27.0.0.41428`
- ARM64 Wine 容器

两版使用各自的 ARM64 模块校验值和修复指令。安装工具会检查原版版本和签名，保留原版及已有容器。

## 安装

1. 完全退出 CrossOver Preview 和游戏。
2. 下载并完整解压 `Genshin-MSync-Patch-v1.1.0.zip`。
3. 双击 `安装补丁.command`，等待终端显示安装成功。
4. 在访达中打开 `CrossOver Preview-Genshin-MSyncFix.app`。
5. 进入原神的 ARM64 容器，确认 MSync 已开启，再启动游戏。

已有 20261211 修复副本时，请先用 `一键恢复.command` 移除旧副本，再安装新版。需要切回原版时，退出修复副本并打开原版。双击 `一键恢复.command` 可将本工具生成的副本移到废纸篓。

## 发布内容

- `Genshin-MSync-Patch-v1.1.0.zip`（完整离线安装包，含安装、诊断、恢复脚本）
- `SHA256SUMS`（发布文件校验值）
- `VERIFICATION.md`（验证记录）
- `THIRD_PARTY_NOTICES.md`（第三方组件和许可证说明）
- `SOURCE_OFFER.md`（修复模块来源、校验值与重建方法）

安装包 SHA-256

```text
e5d2132812b77c0b914eb8ce9455ca37c09a525bd9e9f78deb02511aba0632fd
```

## 许可证

项目脚本与文档采用 MIT License。补丁在本机生成修复副本，不包含 CrossOver 或 Wine 二进制文件。
