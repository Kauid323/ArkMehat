# ArkMehat 开发计划

> 状态：已接入会话列表、登录恢复、个人信息、头像缓存与公开构建；真机联调待验证。
> 应用名：ArkMehat；包名：`ark.third.yhchat`；平台：HarmonyOS 原生 ArkTS。
> 仓库：`Kauid323/ArkMehat`（公开）；许可证：GPL-3.0；上游参考：[NextE](https://github.com/erosTeam/NextE/tree/main)。

## 1. 目标、边界与当前基线

### 手机号登录 / 注册（2027-01-01）

- 登录页通过 yhclient 获取图形验证码、发短信并调用 verification-login，沿用身份校验与安全存储。图形验证码模式省略滑块专用参数。保留邮箱及令牌入口。
- [用户接口](https://yh-api.yyyyt.top/api/v1/user.html)未列出独立注册接口，首次验证是否建号由云湖决定。待真机验证图形验证码、短信送达及全新手机号首次使用。

### 视觉与交互（2027-01-01）

- 参考 [华为文档索引](https://developer.huawei.com/config/llms.txt) 和 [geometryTransition 的 follow 示例](https://developer.huawei.com/consumer/cn/doc/doccenter-references/api/ts-transition-animation-geometrytransition.md)。聊天图片及个人、联系人头像使用全屏模态共享元素；点按或系统返回收起，翻页后使用当前图片标识。
- 使用明暗色资源、统一正文与卡片规格；补充登录状态、底栏切换、会话排序与未读反馈、引用与撤回、联系人搜索及申请、群成员、设备与资料编辑转场。首屏使用骨架占位，分页保留原列表；湖畔与文章卡片支持按压反馈，点赞收藏按服务端结果更新。
- 真机验收：检查深浅色、大字体与读屏、分栏、手势与三键导航、连点和中断返回、图片翻页后收起、后台新消息、长列表滚动帧率。

### 用户应用层（2027-01-01）

- 五个主标签在手机及宽屏均可访问。底栏 56vp，距系统底部避让区 28vp；HdsTabs 自定义 SymbolGlyph 标签使用 BounceSymbolEffect。参考 [华为文档索引](https://developer.huawei.com/config/llms.txt)、[SymbolGlyph](https://developer.huawei.com/consumer/cn/doc/doccenter-references/api/ts-basic-components-symbolglyph#bouncesymboleffect12)。
- 会话长按置顶、免打扰、已读、删除；聊天长按引用、编辑、撤回、转发至最近会话。聊天搜索可定位已加载的消息，其他消息单独读取前后文。
- 通讯录、申请处理、全局搜索、资料发消息、群成员分页与搜索、邀请好友、群昵称和权限操作；我的页面可改昵称、查看设备、让其他设备下线。
- 社区推荐与搜索、文章正文、点赞收藏和评论；湖畔分类、搜索、游标分页、打开群或文章。
- 离线检查覆盖会话排序、失败保留、引用发送、撤回防回滚及群成员操作。手势与三键导航间距、宽屏切换、权限、真实数据联调待设备验收。

### yhclient 接口覆盖（2027-01-01）

- 按 [云湖客户端文档](https://yh-api.yyyyt.top/api/v1/) 统计，30 个分组共 228 个去重路径（含七牛查询），另有 16 个 Web 路由。按域名分开统计；重复的 group/live-room 只计一次。方法、入口和认证见 [路由清单](../scripts/yhclient.routes.txt)。
- 会话接口从 session.api 调用；未登录接口使用 SessionFactory.publicApi() 并在结束后 dispose()。邮件、验证码、Web 凭据登录由 SessionFactory 管理；上传凭证由 media.upload 内部使用。
- JSON、Protobuf、群事件与语音转写 SSE、RSS、WebSocket 草稿和推送均有 SDK 入口。check-version-mobile 仅有方法与路径，保留原始响应；商城入口状态和表情上传凭证未给出路径，待文档补充。
- 离线校验：node --test scripts/yhclient.test.mjs。路由注册检查不代表逐接口线上联调；应用页面接入和真机验证单独验收。

### 1.1 产品目标

做一个可登录云湖账号、查看会话、收发消息、离线查看历史、断线后恢复同步的原生聊天客户端。应用和可复用的云湖客户端 SDK 同仓维护，但版本、构建产物和依赖方向独立。

### 1.2 实施前基线（历史记录）

- 根目录只有 `entry` 一个模块，`build-profile.json5` 尚未注册 `yhclient`。
- `entry/src/main/ets/services/ChatApi.ets` 直接使用 NetworkKit，以 JSON 请求 `/v1/conversation/list`，并持有可变 `token`。
- `entry/src/main/ets/pages/Index.ets` 直接创建 `ChatApi` 并调用 `setToken()`；页面承担了本应属于会话层的职责。
- 云湖文档已核对：`/v1/conversation/list` 是 Protobuf 接口，请求体为 `ConversationListRequest`，不是 JSON 空对象。因此当前实现不能作为可用接口保留。
- 尚未建立 `yhclient/`、`scripts/yhclient.test.mjs`、`progress/` 之外的测试、GitHub Actions 工作流或 README。
- 本机未发现 `ohpm`、`hvigorw`、`hdc`，因此原生编译和真机联调不能在本机直接完成，必须在具备 HarmonyOS 工具链的环境或 GitHub Actions 中验证。

### 1.3 非目标

- 不把 `yhclient` 做成依赖 ArkUI 的应用内工具包；SDK 不导入页面、Store、DAO 或 `entry`。
- 不为了形式引入 Repository、Service 转发层或全局可变 Token。
- 不在首版实现全部云湖接口；先打通一个真实端点，再按分组扩展。
- 不把未签名 HAP 描述为可直接安装的签名发布包；签名材料不进入公开仓库。

## 2. 架构约束

以下约束优先级高于目录形式，代码评审和验收都按此检查。

### 2.1 端点与网络

1. **一个 API 端点一个文件**：端点文件持有请求类型、响应类型、HTTP 方法、路径、认证策略、编码/解码方式和协议到业务模型的映射。
2. **一个路由前缀一个目录**：`/v1/conversation/*` 对应 `api/v1/conversation/`，`/v1/msg/*` 对应 `api/v1/msg/`，目录名与服务路由一致。
3. **一套统一网络框架**：NetworkKit 的创建、请求头、超时、取消、错误分类、日志脱敏和响应校验集中在 `network/`；端点不自行创建 HTTP 客户端。
4. **新增普通接口的最小改动**：新增一个端点文件，在对应分组注册，必要时从包入口导出命名类型；不修改网络框架，不新增只做转发的 Service/Repository。

### 2.2 账号会话

1. **一个账号一个独立会话环境**：每个 `AccountSession` 拥有自己的 API 客户端、凭据引用、WebSocket、数据库命名空间、缓存和同步状态。
2. **不提供全局 Token**：不提供 `setToken()` 这类全局切换方法。登录结果只交给会话工厂；ViewModel 拿不到 Token、Proto、HTTP 客户端或 DAO。
3. **切换与退出不同**：切换账号解除旧页面订阅并停止旧任务；退出账号销毁会话并清除认证信息；移除账号再按用户确认清除本地数据。
4. **迟到响应隔离**：请求返回时校验会话代次/账号标识，旧会话响应不得写入新账号的 Store、数据库或页面。

### 2.3 应用状态与同步

1. **保留 MVVM，不强制 Repository**：简单查询由 ViewModel 调用类型安全端点；跨页面共享、持久化或实时变化的数据由 Store 管理。
2. **Store 负责业务状态和一致性**：会话列表、消息列表、未读数、发送状态、草稿等由 Store 持有；Store 可以调用端点和 DAO，但 ViewModel 不直接调用 DAO。
3. **Sync 负责远端变化**：WebSocket 事件、历史补拉、重连补偿、去重、乱序合并和游标推进由 Sync 处理，再写入 Store/数据库。
4. **ViewModel 只依赖能力接口**：ViewModel 通过 `SessionScope` 获得受限 API 和 Store，不接触 Token、Protobuf、Retrofit、DAO 或原始 HTTP 响应。

## 3. 目标目录与依赖方向

```text
ArkMehat/
├── AppScope/
├── entry/                              # 应用 HAP
│   └── src/main/ets/
│       ├── entryability/
│       ├── pages/
│       ├── viewmodel/
│       ├── store/
│       └── navigation/
├── yhclient/                           # 独立 HAR SDK
│   ├── src/main/ets/
│   │   ├── index.ets                   # SDK 公共出口
│   │   ├── api/
│   │   │   ├── YunhuApi.ets
│   │   │   └── v1/
│   │   │       ├── conversation/
│   │   │       │   ├── ConversationApi.ets
│   │   │       │   ├── List.ets
│   │   │       │   └── DismissNotification.ets
│   │   │       └── msg/
│   │   │           ├── MsgApi.ets
│   │   │           └── ...
│   │   ├── network/
│   │   │   ├── ApiClient.ets
│   │   │   ├── ApiError.ets
│   │   │   ├── RequestContext.ets
│   │   │   ├── transport/NativeHttpTransport.ets
│   │   │   └── codec/JsonCodec.ets
│   │   │       codec/ProtoCodec.ets
│   │   ├── protocol/
│   │   │   ├── ProtoReader.ets
│   │   │   ├── ProtoWriter.ets
│   │   │   └── conversation/ConversationListProto.ets
│   │   └── session/
│   │       ├── AccountSession.ets
│   │       ├── SessionFactory.ets
│   │       └── SessionScope.ets
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   └── oh-package.json5
├── scripts/
│   └── yhclient.test.mjs
├── docs/
├── progress/plan.md
├── .github/workflows/build.yml
├── build-profile.json5
├── oh-package.json5
├── LICENSE
└── README.md
```

依赖方向固定为：

```text
entry -> yhclient
entry -> entry Store/ViewModel
ViewModel -> SessionScope -> YunhuApi / Store
YunhuApi -> Endpoint -> ApiClient -> NativeHttpTransport
Store -> Endpoint / DAO
Sync -> Endpoint / WebSocket / Store / DAO
```

`yhclient` 不得反向依赖 `entry`；`network` 不得依赖 `api`；`protocol` 不得依赖 UI；`session` 不得把凭据暴露到公共导出类型。

## 4. yhclient 包契约

### 4.1 模块与依赖

- 类型：HarmonyOS HAR 静态库，模块名 `yhclient`，不是 HSP。
- 根 `build-profile.json5` 注册 `{ "name": "yhclient", "srcPath": "./yhclient" }`。
- `entry/oh-package.json5` 增加 `"yhclient": "file:../yhclient"`；`entry` 只从 `yhclient` 包入口导入。
- 首版不发布到 OHPM 公共仓；后续如需发布，另建版本与发布流程，不影响同仓 `file:` 依赖。
- 包入口只导出：公开模型、端点分组、会话工厂、受限 `SessionScope`、错误类型。不得导出 Token、原始 HTTP 客户端、DAO、内部 Proto 类型。

### 4.2 统一网络框架

`ApiClient` 负责：

- 根据 `HostConfig` 选择服务域名，端点不拼接完整 URL。
- 创建/复用 NetworkKit 请求，设置超时、请求头和取消令牌。
- 从会话内部读取认证信息，按端点 `AuthPolicy` 注入 `token` 请求头。
- 调用端点声明的 codec 完成请求编码和响应解码。
- 将 HTTP 错误、超时、取消、编解码错误和云湖业务错误统一映射为 `ApiError`。
- 对日志中的 `token`、Cookie、消息正文和文件 URL 做脱敏；默认不打印请求体。
- 仅对明确声明幂等的查询执行重试；发送消息、撤回、删除等副作用端点默认不自动重试。

`ApiError` 至少包含：

```text
NetworkError / TimeoutError / HttpError / BusinessError
AuthError / EncodeError / DecodeError / CancelledError / UnknownError
```

业务错误必须保留云湖 `code` 与 `message`，不能把失败响应当成空列表。

### 4.3 端点模板

以 `/v1/conversation/list` 为例，目标端点文件为 `api/v1/conversation/List.ets`：

```ts
export interface ConversationListRequest {
  page?: number;
  size?: number;
  hash?: string;
}

export interface Conversation {
  chatId: string;
  chatType: number;
  name: string;
  content: string;
  unreadCount: number;
  isAt: boolean;
  avatarUrl: string;
  updateTime: number;
  msgTime: number;
  noNotify: boolean;
  isVip: boolean;
  chatName: string;
  certificationLevel: number;
}

export interface ConversationListResult {
  conversations: Conversation[];
  total: number;
  hash: string;
}

export class List extends ProtoEndpoint<ConversationListRequest, ConversationListResult> {
  readonly path = '/v1/conversation/list';
  readonly method = HttpMethod.POST;
  readonly auth = AuthPolicy.Required;
}
```

分组文件 `ConversationApi.ets` 只注册端点：

```ts
export class ConversationApi {
  readonly list: List;
  readonly dismissNotification: DismissNotification;

  constructor(client: ApiClient) {
    this.list = new List(client);
    this.dismissNotification = new DismissNotification(client);
  }
}
```

调用形态：

```ts
const result = await session.api.conversation.list.execute({
  page: 1,
  size: 30
});
```

### 4.4 已核对的会话列表协议

来源：[云湖 API 文档](https://yh-api.yyyyt.top/api/v1/) 与 `yh-Tpdev/yhchatAPI` 的 `full.proto`。实现前再次核对文档版本。

请求 `ConversationListRequest`：

| 字段 | 编号 | 类型 | 计划 |
|---|---:|---|---|
| `header` | 1 | `RequestHeader` | 首版省略；文档说明 Proto 请求可不填 |
| `pagination` | 2 | `RequestPagination` | 传 `{ size, page }` |
| `hash` | 3 | `string` | 可选，用于增量判断 |

`RequestPagination`：`size = 1`（int32）、`page = 2`（int32）。

响应 `ConversationListResponse`：

| 字段 | 编号 | 类型 | 说明 |
|---|---:|---|---|
| `header` | 1 | `ResponseHeader` | `track_id=1`、`code=2`、`message=3` |
| `conversations` | 2 | repeated item | 会话数组 |
| `conversations_total` | 3 | int64 | 总数 |
| `hash` | 4 | string | 列表摘要 |

会话项字段：`chat_id=1`、`chat_type=2`、`conversation_name=3`、`conversation_content=4`、`sort=5`、`unread_count=6`、`is_at=7`、`avatar_id=8`、`avatar_url=9`、`update_time=10`、`no_notify=11`、`msg_time=12`、`is_vip=13`、`at_records=14`、`chat_name=15`、`certification_level=16`。

首版映射规则：`chatId` 取 `chat_id`；展示名优先 `conversation_name`，为空时回退 `chat_name`，再为空显示 `chatId`；`content` 取 `conversation_content`；未知字段跳过；截断或非法 varint 返回 `DecodeError`，不返回半条数据。`code=1` 才是成功，其他值映射为 `BusinessError`/`AuthError`（如 `CS_NOT_LOGIN=2`）。

### 4.5 现有 `ChatApi` 的迁移

1. 新增 `yhclient` 的 `ApiClient`、`ProtoReader/Writer`、`List` 端点、`ConversationApi` 和 `SessionFactory`。
2. `entry` 增加 `yhclient` 依赖和 `ohos.permission.INTERNET`。
3. `Index.ets` 不再导入 `ChatApi`，改为通过 `SessionScope` 获取 `api.conversation.list`；页面只保留输入、加载、错误和列表展示状态。
4. 删除 `entry/src/main/ets/services/ChatApi.ets`，避免两套网络实现并存。
5. 迁移完成后检查：`entry` 中不存在 `http.createHttp`、`setToken`、`application/json` 会话请求和 Proto 字段解析。

## 5. 账号会话与隔离设计

### 5.1 对象关系

```text
AccountManager
  ├── AccountSession(accountA)
  │     ├── ApiClient A（凭据只在内部）
  │     ├── YunhuApi A
  │     ├── WebSocket A
  │     ├── Database A
  │     ├── Store A
  │     └── Sync A
  └── AccountSession(accountB)
        └── 独立的一套同上对象
```

### 5.2 生命周期

| 操作 | 必须执行 | 禁止 |
|---|---|---|
| 登录成功 | 创建会话、绑定账号 ID、启动必要同步 | 写入全局 Token |
| 切换账号 | 解除旧页面订阅、取消旧请求、保存必要游标、绑定新会话 | 让旧请求更新新账号页面 |
| 退出账号 | 关闭 WebSocket、取消任务、清除认证信息、释放会话 | 继续后台写入旧账号 Store |
| 移除账号 | 在退出基础上按确认删除数据库/缓存 | 删除其他账号数据 |
| 应用重启 | 按账号恢复会话和本地数据 | 把账号 A 的缓存给账号 B |

### 5.3 会话代次

每个会话持有单调递增的 `generation` 和 `accountId`。异步请求返回后，在写入 Store/数据库前检查 `session.isActive && generation === current`。测试必须覆盖“账号 A 请求延迟，切换到 B 后 A 才返回”的场景。

## 6. Store、Sync 与数据模型

### 6.1 Store 边界

- `ConversationStore`：会话摘要、未读数、置顶/免打扰、分页游标、加载状态。
- `MessageStore`：按 `chatId` 分组的消息、发送状态、草稿、撤回/编辑状态。
- `SessionStore`：当前账号、连接状态、同步状态、最后错误。
- Store 是应用层对象，放在 `entry` 或独立应用状态模块；`yhclient` 只提供 API、协议和会话，不依赖 ArkUI。

### 6.2 消息状态机

```text
PENDING -> SENDING -> SENT
                  └-> FAILED
                  └-> UNCERTAIN（超时/网络中断，先查询服务端再决定重发）
SENT/FAILED -> RECALLED（服务端确认后）
```

发送消息不能因为超时直接重发。必须先通过消息 ID/序列查询服务端记录；无法确认时向用户显示“结果未知”，提供手动重试。

### 6.3 Sync 流程

```text
WebSocket 事件
  -> 协议解码与账号校验
  -> 事件去重/排序
  -> 写入数据库
  -> 更新 ConversationStore / MessageStore / 未读数
  -> 通知已订阅页面
```

断线重连后：先恢复 WebSocket，再按会话游标补拉缺失消息，合并时以服务端消息 ID/序列和更新时间去重，最后推进游标。重复、乱序、撤回、编辑事件都要有测试样本。

## 7. 分阶段实施清单

### P0 · 独立 SDK 与会话首屏（先做）

- [x] 新增 `yhclient/oh-package.json5`、`build-profile.json5`、`hvigorfile.ts`、`src/main/module.json5`，类型为 `har`。
- [x] 根 `build-profile.json5` 注册 `yhclient`；`entry/oh-package.json5` 添加 `file:../yhclient`。
- [x] 新增 `yhclient/src/main/ets/index.ets`，只导出公共 API。
- [x] 新增 `network/ApiClient.ets`、`ApiError.ets`、`RequestContext.ets`、`transport/NativeHttpTransport.ets`、`protocol/ProtoReader.ets`、`ProtoWriter.ets`。
- [x] 新增 `api/v1/conversation/List.ets`、`ConversationApi.ets`、`api/YunhuApi.ets`。
- [x] 新增 `session/AccountSession.ets`、`SessionFactory.ets`、`SessionScope.ets`，实现账号隔离和释放。
- [x] 新增 `entry/src/main/module.json5` 的 `ohos.permission.INTERNET`。
- [x] 删除 `entry/src/main/ets/services/ChatApi.ets`，迁移 `Index.ets` 到 SDK。
- [x] 用离线样本验证：空列表、中文名称、未知字段、截断 Protobuf、`code=1`、`code=2`、HTTP 500、超时、并发账号隔离。
- [ ] 在 HarmonyOS 环境构建 `yhclient` HAR 与 `entry` HAP；真机用授权账号验证首屏、分页、失效凭据、退出后迟到响应。

**P0 完成标准**：应用不再直接创建 HTTP 客户端；会话首屏通过 `session.api.conversation.list.execute()` 获得类型安全结果；离线测试和原生构建均有记录。

### P1 · 登录、错误与本地缓存

已将登录页 `LoginPage.ets` 和主界面 `MainPage.ets` 拆成独立路由，主界面组合 `ConversationList.ets`，使用边到边布局和紧凑列表。会话首批返回即显示，后续页自动获取并去重，支持刷新、本地退出。邮箱、令牌登录均由 SessionFactory 通过 Asset Store Kit 保存账号标识与令牌，启动时恢复，退出或失效时清除。

个人信息由 ProfileViewModel 调用 `session.api.user.info.execute()`（GET /v1/user/info），协议见 `protocol/user/UserInfoProto.ets`。ImageStore 通过 `session.api.media.avatar` 和 `session.api.media.messageImage` 下载图片；ApiClient 对 CDN 请求仅设置 Referer，不发送 Token。缓存按账号分目录，头像按文件名复用，消息图片按 URL 摘要复用。

- [x] 将手动输入凭据升级为登录流程；凭据进入安全存储，只在 `SessionFactory` 内使用。
- [x] 补齐 `JsonEndpoint` 与统一错误映射；为 `AuthError` 设计重新登录入口。
- [ ] 建立按账号隔离的 RDB 数据库与 `ConversationStore` 缓存。
- [ ] 冷启动先读缓存再刷新；验证账号 A/B 切换不串数据、退出后无残留订阅。
- [x] 新增 `ConversationApi.dismissNotification`（JSON，聊天页面可见且位于底部时提交已读）。
- [ ] 按“一文件一端点”增加 `sortChange` 等已核对端点。
- [x] 接入会话排序/删除、消息撤回、联系人申请/删除/免打扰，以及首页和聊天记录搜索端点；均注册到 `YunhuApi`。

### P2 · 消息收发与同步

- [x] 新增独立路由 `ChatPage.ets`，按账号和 chatType/chatId 隔离消息与草稿。优先按 position 放置气泡，撤回与提示居中，上翻前插时保留可见位置。
- [x] 按[消息文档](https://yh-api.yyyyt.top/api/v1/msg.html)注册 `api/v1/msg/` 的 ListMessage、SendMessage（文本）、ListMessageByMidSeq。按 previous_msg_id 查更早消息；按 ID/序列去重，按 sequence 排序，缺失时用发送时间。
- [x] MessageStore / MessageSender 接入内存状态和文本发送；超时先按 ID 查询，结果未知保留草稿，仅手动重试。
- [x] 历史与实时图片消息解析、聊天预览与全屏查看器（缩放、拖动、左右切图）。
- [x] 查看器使用原生 Swiper 跟手翻页，提供保存到相册和系统分享 Symbol 按钮，按实际图片格式导出原图。
- [x] 原图拒绝单指平移识别，将横滑交给 Swiper；放大后平移。阅读历史时从按下到惯性结束暂停自动回底，WS 与补拉原地更新列表。待真机验证。
- [x] 图片、视频、拍照和文件发送：系统选择器单选，yhclient 分端点申请上传凭证，NetworkKit multipart 上传后校验回执，再携带 MediaInfo 发送。消息结果未知时按原 ID 查询，手动重试复用上传结果。
- [x] 选择附件后先插入本地气泡，准备时显示遮罩和等待环，上传时按 NetworkKit dataSendProgress 显示环形进度，确认后按原 ID 合并。占位行不参与已读、分页和发送结果查询。
- [x] 新增 `RecallMsg` 撤回端点；`ListMessageBySeq`、其他多媒体收发和真机确认仍待完成。
- [x] 账号级 WebSocket 与 Sync：按云湖协议以 JSON 登录、发送心跳，用 WSHeader.cmd 和 Any.value 解码二进制推送。断线退避重连，账号释放时取消连接和同步。
- [x] 参考 [Yhchat_MD3](https://github.com/Kauid323/Yhchat_MD3) 的私聊路由与编辑合并，区分收件人和对方 ID；按消息 ID 追加流式片段，合并撤回、屏蔽与编辑。会话摘要、顺序、未读和 @ 状态以合并请求后的服务端列表为准。
- [x] 内存 ConversationStore 与每个已打开会话的 ChatSync 游标：重连后按 previous_msg_id 补拉到上次确认的位置，合并后推进；持久化仍归 P1。
- [x] 缩小聊天气泡、头像和行距。会话页使用加号菜单，聊天页使用更多菜单，上翻期间收到消息显示提示。
- [x] 最低 HarmonyOS 6.1.1（API 24），目标 API 26。窗口沉浸布局，聊天和主页按系统栏实际尺寸避让。输入栏保留 HDS 光效、跟手渐变及 API 26 交互材质。空白时显示附件加号，有内容时切换为发送箭头。
- [x] 会话主页与聊天共用 36vp 加号，主页右侧留 16vp，使用 HDS 原生 pressShadow 和 pointLight 按压光效。聊天加号展开/收起附件抽屉，发图、视频、拍照、文件均接入系统选择器、七牛上传和云湖发送；动效与媒体交互待真机验证。
- [x] 主页五个标签统一按状态栏与挖孔的实际高度避让顶部，保留原生可折叠大标题。
- [x] 群聊、用户与机器人详情页在 NavDestination 上应用顶部安全距离，标题与返回按钮一起避让状态栏及挖孔。待真机验证。
- [x] 点发送立即插入本地文字气泡，左侧显示发送中，确认按原 ID 合并；发送时保留输入焦点，分离在途消息与新草稿；聊天顶栏使用 HdsNavDestination 的 GRADIENT_BLUR，绑定消息列表。键盘、手势区和材质效果待真机确认。
- [x] 输入药丸悬浮在消息列表上；列表延伸到底部，末条消息和回底按钮根据输入栏实测高度避让。
- [x] 上翻约 80% 后请求下一页，保留阅读位置；按账号复用小尺寸头像。聊天图片支持长按向系统中转站拖出原图，待真机验证。
- [x] API 24 Repeat：聊天仅在底部对新增尾消息启用原生动画；会话刷新按稳定 ID 比较可见行，下一帧显式播放上移、让位与摘要/未读淡入，首次分页、搜索与滚动期间跳过。保留新消息圆点和 Symbol 平滑回底。待真机确认动效。
- [x] 消息列表新增行统一执行原有 200ms 插入过渡，包含首条、附件占位、历史前插和中间补入；阅读位置只控制自动回底；HTTP 确认、WS 回推和超时查询按 ID 去重。首条消息与连续发送待真机验证。
- [x] 会话列表头像、消息发送者头像和聊天更多菜单进入统一详情页。按会话或发送者类型分别查询 /v1/user/get-user、/v1/group/info、/v1/bot/bot-info；真机联调待验证。
- [ ] 验证离线发送、超时、服务端已写入但客户端超时、断网重连、重复事件、乱序事件。
- [ ] 验证消息、会话摘要、未读数和系统通知一致。

### P3 · 公开构建与交付

- [x] 参考 NextE 的 `.github/workflows/build.yml` 和 `scripts/`，适配 ArkMehat 的 SDK/HAP 构建；不照搬无关的漫画、云同步检查。
- [x] 工作流至少执行依赖安装、SDK/HAP 构建、产物上传和敏感信息检查；公开仓库不存放签名文件、Token、本机路径。
- [x] README 写明项目定位、构建方式、云湖 API 来源、NextE 致谢、GPL-3.0 许可证和复用代码的 MIT 声明。
- [x] 在公开仓库触发 GitHub Actions，检查 HAR、未签名 HAP 产物和日志；记录实际结果。

### 构建与测试记录

- 2026-12-31：[首次公开构建 6a23862](https://github.com/Kauid323/ArkMehat/actions/runs/52991677812) 通过，9 项离线测试通过，上传了 `yhclient.har` 和 `entry-default-unsigned.hap`。HAP 清单：最低 API 23，目标 API 26。
- 2026-12-31：[邮箱登录与会话页构建 a193738](https://github.com/Kauid323/ArkMehat/actions/runs/52992328332) 通过，Node 24 下 14 项离线测试通过，含独立 protoc 样本。已下载核对 HAR 的邮箱登录入口和兼容版本，以及 HAP 的包名、网络权限和 API 版本。待真机核对登录、列表分页参数、无效凭据和退出期间的网络响应。

## 8. 测试与验收矩阵

| 编号 | 场景 | 输入/操作 | 期望 | 阶段 |
|---|---|---|---|---|
| T01 | 空会话列表 | 合法空响应 | 返回空数组、总数 0、不报错 | P0 |
| T02 | 中文与未知字段 | 含中文名、未知 tag | 正确解码，未知字段跳过 | P0 |
| T03 | 损坏 Protobuf | 截断/非法 varint | `DecodeError`，不返回半条数据 | P0 |
| T04 | 业务错误 | `code=2` | `AuthError`，保留 message | P0 |
| T05 | HTTP/超时 | 500、超时 | 对应 `HttpError`/`TimeoutError` | P0 |
| T06 | 分页编码 | `page=2,size=30` | 请求体字段编号和值正确 | P0 |
| T07 | 账号隔离 | A 延迟返回后切到 B | B 页面/Store 不被 A 污染 | P0 |
| T08 | 退出释放 | 退出后请求返回 | 不写库、不更新 Store | P0 |
| T09 | 冷启动缓存 | 有本地缓存断网启动 | 先显示缓存，再提示刷新失败 | P1 |
| T10 | 发送超时 | 服务端已写入但响应超时 | 标记 `UNCERTAIN`，查询确认后不重复发送 | P2 |
| T11 | 重连补拉 | 断网期间产生消息 | 重连后补齐、去重、未读数正确 | P2 |
| T12 | 公开构建 | push/手动触发 Actions | HAR/HAP 产物存在，日志无凭据 | P3 |

当前验收以真机为准。Actions 直接编译 HAR/HAP 并检查产物；待真机确认冷启动、退出与登录失效、头像复用、隐私切换以及悬浮底栏末行显示。

鸿蒙环境命令：

```bash
ohpm install --all
hvigorw assembleHar --mode module -p module=yhclient@default
hvigorw assembleHap --mode module -p module=entry@default
```

## 9. 风险与处理

| 风险 | 影响 | 处理 |
|---|---|---|
| 云湖文档与线上版本不一致 | 字段或路由变化 | 实现前核对文档；样本驱动测试；未知字段兼容；错误不吞掉 |
| 本机无 HarmonyOS 工具链 | 无法本地编译 | GitHub Actions 编译，连接真机实测 |
| Protobuf 在 ArkTS 的运行时限制 | 编解码不可用 | 首版用最小 ProtoReader/Writer，避免依赖未验证的 JS 库；在 CI 验证 |
| 发送超时导致重复消息 | 用户看到重复消息 | `UNCERTAIN` 状态 + 服务端查询确认，禁止盲目重试 |
| 账号切换竞态 | 串号、串数据 | 会话代次校验、取消令牌、按账号分库、退出销毁 |
| 公开仓库泄露凭据 | 安全事件 | 不提交 Token/签名文件；日志脱敏；CI 敏感信息检查 |

## 10. 完成定义

只有同时满足以下条件，阶段才能标记完成：

1. 代码已接入真实调用路径，不是只有目录或未使用类。
2. HAR/HAP 构建通过；交互与真实服务结果以真机为准。
3. 真机/联调项有实际记录；未验证项明确列出，不用“应该可以”代替。
4. 没有把 Token、Proto、DAO 暴露给 ViewModel。
5. 新增端点符合“一文件一端点、一路由前缀一目录”，并已注册到分组。
6. README、许可证、NextE 致谢和公开仓库构建状态与实际一致。

## 用户反馈：消息定位、图片和主界面

- 消息列表采用正向布局、稳定键和可视锚点。首次加载单独定位；WS、HTTP 对账、历史插入与本地发送分离。图片点击直接挂载 ImageViewer，返回先关预览。
- 通讯录全量请求显式写空 hash，分离虚拟联系人列表和申请；申请、社区、湖畔、评论及群成员使用可见页尾续载。头像按完整 URL 隔离缓存，补充申请、文章、评论、湖畔、转发和搜索头像。
- 底栏 56vp，系统导航区以上 14vp，恢复实心 SVG；常用操作使用带无障碍名称的 Symbol。
- 分页按标识去重，失败可重试原页。离线回归 32 项通过。待真机验证：线上通讯录与 CDN、底栏对齐和安全区、缩略图点击及手势、长列表收消息时的像素位置。
