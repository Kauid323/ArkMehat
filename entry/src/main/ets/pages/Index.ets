import { util } from '@kit.ArkTS';
import { preferences } from '@kit.ArkData';
import { ApiError, SessionFactory } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';

@Entry
@Component
struct Index {
  @State email: string = '';
  @State password: string = '';
  @State tokenMode: boolean = false;
  @State signedIn: boolean = false;
  @State loading: boolean = false;
  @State message: string = '';
  @State conversations: Conversation[] = [];
  @State hasMore: boolean = false;
  private viewModel: ConversationViewModel = new ConversationViewModel();
  private factory: SessionFactory = new SessionFactory();
  private generation: number = 0;
  private installationId: string = '';

  aboutToDisappear(): void {
    this.signOut();
  }

  private async deviceId(): Promise<string> {
    if (this.installationId.length > 0) {
      return this.installationId;
    }
    const fallback = util.generateRandomUUID();
    try {
      const context = this.getUIContext().getHostContext();
      if (context) {
        const store = preferences.getPreferencesSync(context, { name: 'installation' });
        const existing = store.getSync('deviceId', '');
        if (typeof existing === 'string' && existing.length > 0) {
          this.installationId = existing;
          return existing;
        }
        store.putSync('deviceId', fallback);
        await store.flush();
      }
    } catch (error) {
      console.warn('ArkMehat: installation preferences unavailable');
    }
    this.installationId = fallback;
    return fallback;
  }

  private signOut(reason: string = ''): void {
    this.generation++;
    this.viewModel.detach();
    this.signedIn = false;
    this.conversations = [];
    this.hasMore = false;
    this.password = '';
    this.message = reason;
    this.loading = false;
  }

  private async connect(): Promise<void> {
    if (this.loading) {
      return;
    }
    const generation = ++this.generation;
    this.message = '';
    this.loading = true;
    try {
      const id = this.tokenMode ? '' : await this.deviceId();
      if (generation !== this.generation) {
        return;
      }
      const session: SessionScope = this.tokenMode ? this.factory.create('local', this.password) :
        await this.factory.loginWithEmail(this.email, this.password, id);
      if (generation !== this.generation) {
        session.dispose();
        return;
      }
      this.password = '';
      this.viewModel.attach(session);
      this.signedIn = true;
      this.loading = false;
      await this.load();
    } catch (error) {
      if (generation === this.generation) {
        this.signOut(error instanceof ApiError ? error.message : '登录失败，请稍后重试');
      }
    }
  }

  private async load(append: boolean = false): Promise<void> {
    if (this.loading) {
      return;
    }
    const generation = this.generation;
    this.loading = true;
    this.message = '';
    await this.viewModel.load(append);
    if (generation !== this.generation) {
      return;
    }
    if (this.viewModel.expired) {
      this.signOut('登录已失效，请重新登录');
      return;
    }
    this.conversations = this.viewModel.conversations;
    this.hasMore = this.viewModel.hasMore;
    this.message = this.viewModel.message;
    this.loading = false;
  }

  @Builder
  loginPage() {
    Scroll() {
      Column({ space: 16 }) {
        Image($r('app.media.app_icon')).width(72).height(72).borderRadius(18)
        Text('ArkMehat').fontSize(32).fontWeight(FontWeight.Bold).fontColor('#18243B')
        Text(this.tokenMode ? '使用云湖令牌登录' : '登录云湖账号').fontSize(16).fontColor('#667085')
          .margin({ bottom: 16 })
        if (!this.tokenMode) {
          TextInput({ placeholder: '邮箱地址', text: this.email })
            .type(InputType.Email).enabled(!this.loading).height(52).backgroundColor('#FFFFFF').borderRadius(14)
            .onChange((value: string) => { this.email = value; })
        }
        TextInput({ placeholder: this.tokenMode ? '云湖 API Token' : '密码', text: this.password })
          .type(InputType.Password).enabled(!this.loading).height(52).backgroundColor('#FFFFFF').borderRadius(14)
          .onChange((value: string) => { this.password = value; })
        if (this.message.length > 0) {
          Text(this.message).fontColor('#B42318').fontSize(14).width('100%')
        }
        Button(this.loading ? '正在登录…' : '登录').width('100%').height(50).backgroundColor('#3458DB')
          .enabled(!this.loading && this.password.length > 0 && (this.tokenMode || this.email.trim().length > 0))
          .onClick(() => { this.connect(); })
        Button(this.tokenMode ? '改用邮箱登录' : '使用令牌登录').backgroundColor(Color.Transparent).fontColor('#3458DB')
          .enabled(!this.loading).onClick(() => {
            this.tokenMode = !this.tokenMode;
            this.password = '';
            this.message = '';
          })
      }.width('100%').constraintSize({ maxWidth: 420 }).padding({ top: 40, bottom: 32 })
    }.layoutWeight(1).width('100%')
  }

  @Builder
  mainPage() {
    Row({ space: 12 }) {
      Text('会话').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#18243B')
      Blank()
      Button('刷新').fontSize(14).backgroundColor('#3458DB').enabled(!this.loading)
        .onClick(() => { this.load(); })
      Button('退出').fontSize(14).backgroundColor('#E9EDFF').fontColor('#3458DB')
        .onClick(() => { this.signOut(); })
    }.width('100%').margin({ bottom: 16 })
    if (this.message.length > 0) {
      Text(this.message).fontSize(14).fontColor('#B42318').margin({ bottom: 12 })
    }
    if (this.conversations.length === 0) {
      Column({ space: 12 }) {
        if (this.loading) {
          LoadingProgress().width(34).height(34).color('#3458DB')
          Text('正在加载会话…').fontColor('#667085')
        } else if (this.message.length > 0) {
          Button('重新加载').onClick(() => { this.load(); })
        } else {
          Text('暂无会话').fontSize(18).fontColor('#667085')
        }
      }.layoutWeight(1).justifyContent(FlexAlign.Center)
    } else {
      List({ space: 10 }) {
        ForEach(this.conversations, (chat: Conversation) => {
          ListItem() {
            Row({ space: 12 }) {
              if (chat.avatarUrl.startsWith('https://')) {
                Image(chat.avatarUrl).width(48).height(48).borderRadius(24).alt($r('app.media.app_icon'))
              } else {
                Text(chat.name.slice(0, 1)).fontSize(20).fontColor('#3458DB')
                  .width(48).height(48).textAlign(TextAlign.Center).backgroundColor('#E9EDFF').borderRadius(24)
              }
              Column({ space: 6 }) {
                Text(chat.name).fontSize(16).fontWeight(FontWeight.Medium).fontColor('#18243B')
                  .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                Text((chat.isAt ? '[有人@我] ' : '') + (chat.content || '暂无消息')).fontSize(13).fontColor('#667085')
                  .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
              }.alignItems(HorizontalAlign.Start).layoutWeight(1)
              if (chat.unreadCount > 0) {
                Text(chat.unreadCount > 99 ? '99+' : String(chat.unreadCount)).fontSize(12).fontColor('#FFFFFF')
                  .padding({ left: 7, right: 7, top: 3, bottom: 3 }).borderRadius(12)
                  .backgroundColor(chat.noNotify ? '#98A2B3' : '#D92D20')
              }
            }.width('100%').padding(14).backgroundColor('#FFFFFF').borderRadius(16)
          }
        }, (chat: Conversation) => `${chat.chatType}:${chat.chatId}`)
        if (this.hasMore || this.loading) {
          ListItem() {
            Button(this.loading ? '正在加载…' : '加载更多').width('100%').enabled(!this.loading)
              .fontColor('#3458DB').backgroundColor('#E9EDFF').onClick(() => { this.load(true); })
          }
        }
      }.width('100%').layoutWeight(1)
    }
  }

  build() {
    Column() {
      if (this.signedIn) {
        this.mainPage()
      } else {
        this.loginPage()
      }
    }.width('100%').height('100%').padding({ left: 20, right: 20, top: 36, bottom: 20 })
    .backgroundColor('#F6F7FB')
  }
}
