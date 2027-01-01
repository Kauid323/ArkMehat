import { conversation } from '../viewmodel/Actions';
import { window } from '@kit.ArkUI';
import { Sync } from '../sync/Sync';
import { deviceId } from '../store/Installation';
import { ChatPage } from './ChatPage';
import { DetailPage } from './DetailPage';
import { DetailViewModel } from '../viewmodel/DetailViewModel';
import type { DetailTarget } from '../viewmodel/DetailViewModel';
import { ImageViewer } from './ImageViewer';
import { ChatViewModel } from '../viewmodel/ChatViewModel';
import { ImageStore } from '../store/ImageStore';
import { SessionFactory } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';
import { LoginPage } from './LoginPage';
import { MainPage } from './MainPage';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';

@Entry
@ComponentV2
struct Index {
  @Provider() images: ImageStore = new ImageStore();
  private chats: Map<string, ChatViewModel> = new Map();
  private paths: NavPathStack = new NavPathStack();
  private conversations?: ConversationViewModel;
  private sync?: Sync;
  private loginMessage: string = '';
  private session: SessionScope | undefined = undefined;
  private factory: SessionFactory = new SessionFactory();
  private active: boolean = false;
  private signingOut: boolean = false;
  @Local windowWidth: number = 0;
  @Local activeChatKey: string = '';

  @Provider() statusInset: number = 0;
  @Provider() navigationInset: number = 0;
  @Provider() bottomInset: number = 0;
  @Provider() keyboardVisible: boolean = false;
  private hostWindow?: window.Window;
  private readonly onKeyboard = (height: number): void => {
    this.keyboardVisible = height > 0;
  };
  private readonly onInsets = (): void => {
    const win = this.hostWindow;
    if (!win) {
      return;
    }
    const ui = this.getUIContext();
    const system = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
    const cutout = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_CUTOUT);
    const indicator = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
    this.statusInset = ui.px2vp(Math.max(system.topRect.height, cutout.topRect.height));
    // The gesture area includes empty space above the handle. Keep solid navigation bars intact.
    const handle = ui.px2vp(indicator.bottomRect.height);
    const bar = ui.px2vp(system.bottomRect.height);
    this.navigationInset = Math.max(handle, bar, ui.px2vp(cutout.bottomRect.height));
    this.bottomInset = Math.max(bar > handle ? bar : 0, Math.min(handle, 14), ui.px2vp(cutout.bottomRect.height));
  };

  aboutToAppear(): void {
    this.active = true;
    try {
      this.hostWindow = window.findWindow(this.getUIContext().getWindowName() ?? '');
      this.onInsets();
      this.hostWindow.on('avoidAreaChange', this.onInsets);
      this.hostWindow.on('keyboardHeightChange', this.onKeyboard);
    } catch (error) {
      console.warn('ArkMehat: window insets unavailable');
    }
    this.restore();
  }

  private async restore(): Promise<void> {
    let session: SessionScope | undefined = undefined;
    try {
      session = await this.factory.restore();
    } catch (error) {
      this.loginMessage = '无法读取本机登录信息，请重新登录';
    }
    if (!this.active) {
      session?.dispose();
      return;
    }
    if (session) {
      this.attach(session);
    }
    this.paths.pushPath({ name: session ? 'Main' : 'Login' });
  }

  private attach(session: SessionScope): void {
    this.session = session;
    this.images.attach(session);
    const sync = new Sync(session, () => {
      if (this.session === session) {
        this.signOut('登录已失效，请重新登录');
      }
    });
    this.sync = sync;
    this.conversations = new ConversationViewModel(sync.conversations);
    deviceId(this.getUIContext()).then((id: string) => {
      if (this.session === session && session.isActive()) {
        session.startLive(id, sync);
      }
    });
  }

  private detach(): void {
    this.sync?.dispose();
    this.sync = undefined;
    this.conversations = undefined;
    this.chats.clear();
    this.activeChatKey = '';
    this.session = undefined;
  }

  private async signOut(reason: string): Promise<void> {
    if (!this.session || this.signingOut) {
      return;
    }
    this.signingOut = true;
    try {
      await this.factory.forget();
    } catch (error) {
      if (this.active && !reason) {
        this.getUIContext().getPromptAction().showToast({ message: '未能清除本机登录信息，请重试退出' });
        return;
      }
    } finally {
      this.signingOut = false;
    }
    if (this.active) {
      this.detach();
      if (this.paths.size() > 1) {
        this.paths.popToIndex(0, false);
      }
      this.loginMessage = reason;
      this.paths.replacePath({ name: 'Login' });
    }
  }

  aboutToDisappear(): void {
    this.active = false;
    this.hostWindow?.off('avoidAreaChange', this.onInsets);
    this.hostWindow?.off('keyboardHeightChange', this.onKeyboard);
    this.hostWindow = undefined;
    this.detach();
  }

  private openDetail(target: DetailTarget): void {
    const session = this.session;
    if (!session || !session.isActive() || this.signingOut || !target.id ||
      (target.type !== 1 && target.type !== 2 && target.type !== 3) ||
      this.paths.getAllPathName().includes('Detail')) {
      return;
    }
    const model = new DetailViewModel(session, target, () => {
      if (this.session === session) {
        this.signOut('登录已失效，请重新登录');
      }
    });
    this.paths.pushPath({ name: 'Detail', param: model });
  }

  private chatFromDetail(model: DetailViewModel): void {
    const target = model.target;
    const chat = conversation(target.id, target.type, model.name, model.avatarUrl);
    this.paths.popToIndex(0, false);
    this.openChat(chat);
  }

  private openChat(chat: Conversation): void {
    const session = this.session;
    if (!this.sync || !session || !session.isActive() || this.signingOut || this.paths.size() !== 1) {
      return;
    }
    const key = `${chat.chatType}:${chat.chatId}`;
    if (!this.chats.has(key)) {
      this.chats.set(key, new ChatViewModel(session, this.sync.open(chat), () => {
        if (this.session === session) {
          this.signOut('登录已失效，请重新登录');
        }
      }));
    }
    if (this.windowWidth >= 600) {
      this.activeChatKey = key;
    } else {
      this.paths.pushPath({ name: 'Chat', param: key });
    }
  }

  @Builder
  destination(name: string, param: Object) {
    if (name === 'Detail') {
      DetailPage({ model: param as DetailViewModel, onChat: () => { this.chatFromDetail(param as DetailViewModel); } })
    } else if (name === 'Chat' && this.chats.has(param as string)) {
      ChatPage({ model: this.chats.get(param as string) as ChatViewModel,
        onDetail: (target: DetailTarget) => { this.openDetail(target); },
        onImage: (key: string) => {
          if (this.paths.size() === 2) {
            this.paths.pushPath({ name: 'Image', param: [param as string, key] });
          }
        } })
    } else if (name === 'Image' && this.chats.has((param as string[])[0])) {
      ImageViewer({ store: (this.chats.get((param as string[])[0]) as ChatViewModel).store,
        initialKey: (param as string[])[1], onClose: () => { this.paths.pop(); } })
    } else {
      NavDestination() {
        if (name === 'Login') {
          LoginPage({
            initialMessage: this.loginMessage,
            onLogin: (session: SessionScope) => {
              this.attach(session);
              this.paths.replacePath({ name: 'Main' });
            }
          })
        } else if (name === 'Main' && this.session && this.conversations) {
          MainPage({
            viewModel: this.conversations,
            session: this.session,
            wideLayout: this.windowWidth >= 600,
            activeChat: this.activeChatKey ? this.chats.get(this.activeChatKey) : undefined,
            onOpen: (chat: Conversation) => { this.openChat(chat); },
            onDetail: (chat: Conversation) => {
              this.openDetail({ id: chat.chatId, type: chat.chatType, name: chat.name, avatarUrl: chat.avatarUrl });
            },
            onSignOut: (reason: string) => { this.signOut(reason); },
            onChatDetail: (target: DetailTarget) => { this.openDetail(target); },
            onImage: (key: string) => {
              if (this.activeChatKey) {
                this.paths.pushPath({ name: 'Image', param: [this.activeChatKey, key] });
              }
            }
          })
        }
      }
      .hideTitleBar(true)
      .backgroundColor($r('app.color.start_window_background'))
    }
  }

  build() {
    Stack() {
      Navigation(this.paths) {
      }
      .mode(NavigationMode.Stack)
      .hideNavBar(true)
      .navDestination(this.destination)
    }
    .width('100%').height('100%')
    .backgroundColor($r('app.color.start_window_background'))
    .onAreaChange((_old: Area, area: Area) => { this.windowWidth = Number(area.width); })
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
