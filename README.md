# Genshin MSync Patch

修复在 Apple 芯片 Mac 上使用 CrossOver Preview 运行 PC 版《原神》时，开启 MSync 后连续传送可能出现的卡死、闪退。

**v1.1.0 支持以下两个 CrossOver Preview 版本**，均需使用 Apple 芯片 Mac 和 ARM64 Wine 容器。

| Preview | 构建号 | ARM64 Wine |
| --- | --- | --- |
| 20261223 | `27.0.0.41531` | `wine-12.0-rc2-8967-ga92c2647f93` |
| 20261211 | `27.0.0.41428` | `wine-11.23-8960-gaa9ede6446f` |

正式版、其他 Preview 构建和 Intel Wine 容器不适用。

## 安装

1. 退出游戏和 CrossOver Preview，先保存正在进行的工作。
2. 完整解压 `Genshin-MSync-Patch-v1.1.0.zip`，双击 **安装补丁.command**。请保留同目录的 `scripts` 文件夹。
3. 终端显示“安装成功”后，访达会选中 **CrossOver Preview-Genshin-MSyncFix.app**。双击打开这个副本。
4. 选中已有的原神 ARM64 容器，确认 **MSync** 已开启，按平时的方式运行游戏。建议在多个地区之间连续传送，观察加载是否能结束并恢复操作。

原版默认位于 `/Applications` 或 `~/Applications`。副本优先放在 `/Applications`，无写入权限或原版在用户目录时使用 `~/Applications`。不需要管理员密码，也不用下载额外的补丁文件。

原版和副本共用容器。工具不改容器设置、游戏文件或存档。切换版本前请退出游戏和 CrossOver，避免从旧快捷方式启动到原版。重签的副本使用本地 ad hoc 签名，更新副本可能覆盖补丁。

**从 20261211 升级**　如果已有旧版修复副本，先用「一键恢复.command」将它移到废纸篓，再用 20261223 原版安装。诊断会分别显示原版和副本的构建号，安装时不会覆盖旧副本。

## 恢复

直接退出副本，打开原版即可。若要移除副本，双击 **一键恢复.command**，核对路径，输入 `y` 并回车。直接回车会取消。脚本只把安装记录和签名均匹配的副本移到废纸篓。手动更名、移动或更新过的副本请在访达中核对后自行移除。

## 排查

双击 **诊断环境.command** 查看版本、签名、补丁校验和安装状态。日志在 `~/Library/Logs/Genshin-MSync-Patch/`，安装记录在 `~/Library/Application Support/Genshin-MSync-Patch/`。

- **系统拦截 .command**　先核对下载来源和校验值。确认可信后，在“系统设置 → 隐私与安全性”中针对该文件选择“仍要打开”。也可以直接在终端使用下方命令。
- **提示版本或原版签名不符**　请使用上表中的官方 Preview 原版。工具会检查原版签名和模块 SHA-256，不支持强制跨版本安装。
- **提示同名项目已存在**　安装工具会复核自己生成的副本。若复核失败，已有项目会保留，请手动核对后改名或移走。
- **仍然卡死**　确认从访达选中的修复副本启动，容器使用 ARM64 Wine 并开启了 MSync。诊断命令不读取游戏账号或判断传送是否成功。

## 命令行

在解压目录执行。原版不在默认位置时，可以用 `--source` 指定完整路径。

```zsh
/bin/zsh -f ./安装补丁.command --source "/Applications/CrossOver Preview.app"
/bin/zsh -f ./诊断环境.command
/bin/zsh -f ./一键恢复.command
```

可用 `--output-dir` 指定已存在的输出目录，诊断和移除时请传入相同目录。`--no-reveal` 可关闭安装后的访达定位。

## 修复原理

这两版 ARM64 Wine 在线程退出时会对 `alert_fd` 调用 `close()`。启用 MSync 后，该字段可能存放共享内存中的同步对象编号。如果它与进程内其他有效文件描述符重号，退出线程就可能误关仍在使用的文件或管道。

脚本只在临时副本中修改 `aarch64-unix/ntdll.so` 的两处指令，共 16 字节。开启 MSync 时跳过这一次关闭操作，未开启时保留原逻辑。其余线程清理操作保持不变。脚本单独签名模块和外层应用，并保留原版 Wine 加载器及 CrossArch 权限。

脚本与文档使用 MIT 许可证。修改位置及重建步骤见 `SOURCE_OFFER.md`，第三方说明见 `THIRD_PARTY_NOTICES.md`。
