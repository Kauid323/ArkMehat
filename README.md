# ArkMehat

[![Build ArkMehat](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml/badge.svg)](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml)

ArkMehat 是第三方云湖客户端，使用 HarmonyOS 原生 ArkTS 和 ArkUI。应用包名为 `ark.third.yhchat`。`entry` 是应用，`yhclient` 是可单独构建的云湖客户端 HAR。

若看到Commit描述混乱，这是我（Kauid323）擅自将喂给AI的需求直接填入到VS Code Git Changes Message Commit描述中。

SDK：[路由清单](scripts/yhclient.routes.txt)（域、方法、路径、调用入口、认证） · [覆盖范围与验证状态](progress/plan.md#yhclient-接口覆盖2027-01-01)。

## 构建

目标 HarmonyOS API 26，最低 HarmonyOS 6.1.1（API 24）。使用与工作流一致的 `ghcr.io/honjow/harmonyos-build-env:26.0-api26` 或带 API 26 SDK、OHPM 和 Hvigor 的本地工具链。在仓库根目录执行：

```sh
# HarmonyOS 工具链
ohpm install --all
hvigorw assembleHar --mode module -p module=yhclient@default -p product=default -p buildMode=debug --no-daemon
hvigorw assembleHap --mode module -p module=entry@default -p product=default -p buildMode=debug --no-daemon
```

推送到 `main`、对 `main` 发起 PR 或手动运行 [Build ArkMehat](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml) 会编译 HAR 和 HAP，并检查公开源码和产物。在成功运行的 **Artifacts** 中下载 `yhclient-har` 和 `ArkMehat-unsigned`。HAP 未签名，真机安装前需用自己的开发证书和匹配的签名配置签名。

## 协议与致谢

- [云湖 API 文档](https://yh-api.yyyyt.top/api/v1/)
- [Yunhu-MyGO](https://github.com/Kauid323/Yunhu-MyGO/)
- 构建配置及工作流参考 [NextE](https://github.com/erosTeam/NextE)，感谢 erosTeam。相关部分适用 [MIT 声明](LICENSES/NextE-MIT.txt)。ArkMehat 按 [GPL-3.0](LICENSE) 授权。

# 声明
此项目（ArkMehat）是个人为了兴趣而开发, 仅用于学习和测试，请于下载后24小时内删除。 所用API皆从官方网站收集, 不提供任何破解内容。
