# ArkMehat

[![Build ArkMehat](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml/badge.svg)](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml)

ArkMehat 是第三方云湖客户端，使用 HarmonyOS 原生 ArkTS 和 ArkUI。应用包名为 `ark.third.yhchat`。`entry` 是应用，`yhclient` 是可单独构建的云湖客户端 HAR。

## 使用范围

- 输入云湖邮箱和密码，或切换到令牌登录。邮箱登录成功后进入会话页，先显示首批会话，再自动取完其余页。可以查看头像、时间、未读数和消息摘要，手动刷新或退出。凭据失效时返回登录页。
- 登录凭据仅在本次运行期间使用。设备偏好保存随机生成的安装标识和底栏样式；退出会释放本地会话，暂不撤销服务端设备授权。
- 仍需真机验证实际登录与分页。消息详情、收发、离线缓存、自动登录和实时同步尚未实现。进度见 [开发计划](progress/plan.md)。

## 界面结构

主界面底栏依次为「会话」「联系人」「社区」「湖畔」「我的」。在「我的 → 底部导航栏」可切换默认和悬浮样式，选择会保存在本机。退出登录也在「我的」。联系人、社区、湖畔当前仅提供页签入口。

`pages/Index.ets` 管理 ArkUI Navigation 路由。登录与退出使用系统默认转场。`pages/LoginPage.ets` 和 `pages/MainPage.ets` 分别使用可随滚动收起的原生大标题；主界面组合 `components/ConversationList.ets`，使用虚拟滚动显示紧凑列表。窗口布局避让状态栏、导航栏和屏幕挖孔，仅根背景延伸到系统栏下方。

## 构建

目标 HarmonyOS API 26，最低 HarmonyOS 6.1.0（API 23）。使用与工作流一致的 `ghcr.io/honjow/harmonyos-build-env:26.0-api26` 或带 API 26 SDK、OHPM 和 Hvigor 的本地工具链。在仓库根目录执行：

```sh
# Node.js 24，模拟网络，无需云湖账号
node --test scripts/yhclient.test.mjs

# HarmonyOS 工具链
ohpm install --all
hvigorw assembleHar --mode module -p module=yhclient@default -p product=default -p buildMode=debug --no-daemon
hvigorw assembleHap --mode module -p module=entry@default -p product=default -p buildMode=debug --no-daemon
```

推送到 `main`、对 `main` 发起 PR 或手动运行 [Build ArkMehat](https://github.com/Kauid323/ArkMehat/actions/workflows/build.yml) 会执行测试、构建和产物检查。在成功运行的 **Artifacts** 中下载 `yhclient-har` 和 `ArkMehat-unsigned`。HAP 未签名，真机安装前需用自己的开发证书和匹配的签名配置签名。

## 协议与致谢

- [云湖 API 文档](https://yh-api.yyyyt.top/api/v1/)：[邮箱登录](https://github.com/yh-Tpdev/yhchatAPI/blob/cbcb607509aa9eeb620a55fbb18e1bd20f8231bd/src/api/v1/user.md) 使用 JSON；[会话列表协议](https://github.com/yh-Tpdev/yhchatAPI/blob/cbcb607509aa9eeb620a55fbb18e1bd20f8231bd/src/full.proto) 使用 Protobuf。离线测试包含独立 `protoc` 编码样本。
- 参考了 [Yunhu-MyGO](https://github.com/Kauid323/Yunhu-MyGO/blob/HEAD/internal/yh/api.go) 的登录流程。其列表请求将字段 2 用作摘要；本项目按上方 `full.proto` 使用字段 2 传分页、字段 3 传摘要。
- 构建配置及工作流参考 [NextE](https://github.com/erosTeam/NextE)，感谢 erosTeam。相关部分适用 [MIT 声明](LICENSES/NextE-MIT.txt)。ArkMehat 按 [GPL-3.0](LICENSE) 授权。
