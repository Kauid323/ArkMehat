# ArkMehat

[![Build ArkMehat](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml/badge.svg)](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml)

ArkMehat 是第三方云湖客户端，使用 HarmonyOS 原生 ArkTS 和 ArkUI。应用包名为 `ark.third.yhchat`。`entry` 是应用，`yhclient` 是可单独构建的云湖客户端 HAR。

若看到Commit描述混乱，这是我（Kauid323）擅自将喂给AI的需求直接填入到VS Code Git Changes Message Commit描述中。

SDK：[路由清单](scripts/yhclient.routes.txt)（域、方法、路径、调用入口、认证） · [覆盖范围与验证状态](progress/plan.md#yhclient-接口覆盖2027-01-01)。

## 构建

目标 HarmonyOS API 26，最低 HarmonyOS 6.1.1（API 24）。当前原生库目标为 ARM64。使用与工作流一致的 `ghcr.io/honjow/harmonyos-build-env:26.0-api26`，或带 API 26 SDK、OHPM 和 Hvigor 的 Linux x64 环境。`OHOS_SDK_HOME` 应指向包含 `native` 的 OpenHarmony SDK 目录。在仓库根目录执行：

```sh
# 下载并校验仓颉 OHOS SDK 1.2.1，或使用 CANGJIE_HOME 指定的同版本 SDK
bash scripts/build_cangjie.sh
ohpm install --all
hvigorw assembleHar --mode module -p module=yhclient@default -p product=default -p buildMode=release --no-daemon
hvigorw assembleHap --mode module -p module=entry@default -p product=default -p buildMode=release --no-daemon
```

推送到 `main`、对 `main` 发起 PR 或手动运行 [Build ArkMehat](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml) 会编译 HAR 和 HAP，并检查公开源码和产物。在成功运行的 **Artifacts** 中下载 `yhclient-har` 和 `ArkMehat-unsigned`。HAP 未签名，真机安装前需用自己的开发证书和匹配的签名配置签名。

## yhclient 协议层

HTTP Protobuf 和 WebSocket 二进制消息由 [仓颉模块](yhclient/src/main/cangjie) 编解码。`schema.wire` 每行依次定义字段号、属性和类型，`*` 表示重复，`?` 表示可缺省。构建时由 Python 3 生成仓颉静态编解码函数，消息页和推送共享 `projection.cj` 的模型转换。ArkTS 通过 [Codec.ets](yhclient/src/main/ets/protocol/Codec.ets) 整包调用，N-API 负责对象和缓冲区转换。JSON 接口仍由 ArkTS 处理。

构建脚本将桥接库、编解码库和运行库写入 `yhclient/libs/arm64-v8a/`。切换 SDK 时请同步更新 [GitCode 运行时头文件](yhclient/src/main/native/runtime) 和下载校验值。

## 协议与致谢

- [云湖 API 文档](https://yh-api.yyyyt.top/api/v1/)
- [Yunhu-MyGO](https://github.com/Kauid323/Yunhu-MyGO/)
- 构建配置及工作流参考 [NextE](https://github.com/erosTeam/NextE)，感谢 erosTeam。相关部分适用 [MIT 声明](LICENSES/NextE-MIT.txt)。ArkMehat 按 [GPL-3.0](LICENSE) 授权。

# 声明
此项目（ArkMehat）是个人为了兴趣而开发, 仅用于学习和测试，请于下载后24小时内删除。 所用API皆从官方网站收集, 不提供任何破解内容。
