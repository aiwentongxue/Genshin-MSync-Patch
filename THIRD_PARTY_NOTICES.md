# 第三方说明

- CrossOver Preview 由 CodeWeavers 发布。安装工具需要本机已有官方应用，不包含 CrossOver、Wine 运行库、游戏客户端或容器。
- Wine 由 Wine 项目及其贡献者开发。该构建的 Wine 许可说明见原版应用随附的 license.txt。参阅 [Wine 项目](https://www.winehq.org/) 和 [GNU LGPL 2.1](https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html)。
- 本工具依据社区提供的 ARM64 MSync 修复样本 `CrossOver-Preview-20261211-41428-arm64-MSync-ntdll` 实现差异写入。样本未注明作者姓名。20261223 版沿用同一修复逻辑，依据 41531 原版的指令布局重新定位并生成差异。原版和实测修复版校验值见 `SOURCE_OFFER.md`。
- 原神及相关商标归其各自权利人所有。本工具为社区兼容性补丁。
- MIT 许可适用于项目自编脚本和说明文档。
