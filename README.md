# ArkMehat

[![Build ArkMehat](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml/badge.svg)](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml)

ArkMehat 是第三方云湖客户端，使用 HarmonyOS 原生 ArkTS 和 ArkUI。应用包名为 `ark.third.yhchat`。`entry` 是应用，`yhclient` 是可单独构建的云湖客户端 HAR。

## 使用范围

- 输入云湖邮箱和密码，或切换到令牌登录。邮箱登录成功后进入会话页，先显示首批会话，再自动取完其余页。可以查看头像、时间、未读数和消息摘要，手动刷新或退出。凭据失效时返回登录页。
- 邮箱或令牌登录后，账号标识和 Token 作为同一条关键资产保存在系统安全存储，重启时恢复。退出或鉴权失效时清除本机凭据；不保存密码。设备偏好保存安装标识和底栏样式。
- 「我的」读取云湖个人信息，手机号、邮箱默认打码，点击各自的眼睛图标查看。头像请求附带云湖 Referer，在每个账号的应用缓存目录中按 URL 文件名复用。
- 点击会话进入独立聊天页，上翻可查看历史。支持发送文本、手动刷新、引用摘要、编辑和撤回提示；图片、文件、语音等显示类型摘要。头像解码成功后移除占位字及背景。
- 仍需真机验证登录恢复、个人信息、聊天和页面布局。会话离线缓存和实时同步尚未实现。进度见 [开发计划](progress/plan.md)。

## 界面结构

主界面底栏依次为「会话」「联系人」「社区」「湖畔」「我的」。在「我的 → 底部导航栏」可切换默认和悬浮样式，选择会保存在本机。退出登录也在「我的」。联系人、社区、湖畔当前仅提供页签入口。

`pages/Index.ets` 管理 ArkUI Navigation 路由。登录与退出使用系统默认转场。`pages/LoginPage.ets` 和 `pages/MainPage.ets` 分别使用可随滚动收起的原生大标题；主界面组合 `components/ConversationList.ets`，使用虚拟滚动显示紧凑列表。窗口布局避让状态栏、导航栏和屏幕挖孔，悬浮模式下会话列表可滚入系统导航区，末行留出底栏空间。

## 构建

目标 HarmonyOS API 26，最低 HarmonyOS 6.1.0（API 23）。使用与工作流一致的 `ghcr.io/honjow/harmonyos-build-env:26.0-api26` 或带 API 26 SDK、OHPM 和 Hvigor 的本地工具链。在仓库根目录执行：

```sh
# HarmonyOS 工具链
ohpm install --all
hvigorw assembleHar --mode module -p module=yhclient@default -p product=default -p buildMode=debug --no-daemon
hvigorw assembleHap --mode module -p module=entry@default -p product=default -p buildMode=debug --no-daemon
```

推送到 `main`、对 `main` 发起 PR 或手动运行 [Build ArkMehat](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml) 会编译 HAR 和 HAP，并检查公开源码和产物。在成功运行的 **Artifacts** 中下载 `yhclient-har` 和 `ArkMehat-unsigned`。HAP 未签名，真机安装前需用自己的开发证书和匹配的签名配置签名。

## 协议与致谢

- [云湖 API 文档](https://yh-api.yyyyt.top/api/v1/)：[邮箱登录](https://github.com/yh-Tpdev/yhchatAPI/blob/cbcb607509aa9eeb620a55fbb18e1bd20f8231bd/src/api/v1/user.md) 使用 JSON；[会话列表协议](https://github.com/yh-Tpdev/yhchatAPI/blob/cbcb607509aa9eeb620a55fbb18e1bd20f8231bd/src/full.proto) 与本人信息接口 `GET /v1/user/info` 使用 Protobuf。
- [消息协议](https://yh-api.yyyyt.top/api/v1/msg.html)：历史使用 `previous_msg_id` 前翻，消息按 `sequence` 排序，左右优先使用服务端的 `position`。发送结果不明确时按原消息 ID 查询，未确认时保留输入，允许手动重试。
- 参考了 [Yunhu-MyGO](https://github.com/Kauid323/Yunhu-MyGO/blob/HEAD/internal/yh/api.go) 的登录流程。其列表请求将字段 2 用作摘要；本项目按上方 `full.proto` 使用字段 2 传分页、字段 3 传摘要。
- 构建配置及工作流参考 [NextE](https://github.com/erosTeam/NextE)，感谢 erosTeam。相关部分适用 [MIT 声明](LICENSES/NextE-MIT.txt)。ArkMehat 按 [GPL-3.0](LICENSE) 授权。
