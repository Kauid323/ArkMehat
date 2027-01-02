import { VideoViewer } from './VideoViewer';
import { VideoSession } from '../store/VideoSession';
import { conversation } from '../viewmodel/Actions';
import type { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { Sync } from '../sync/Sync';
import { MessageSender } from '../store/MessageSender';
import { Delivery, MessageStore } from '../store/MessageStore';
import { deviceId } from '../store/Installation';
import { fileTransfer } from '../store/FileTransfer';
import { notifications } from '../notification/NotificationService';
import type { NotificationTarget } from '../notification/NotificationService';
import { ChatPage } from './ChatPage';
import { DetailPage } from './DetailPage';
import { DetailViewModel } from '../viewmodel/DetailViewModel';
import type { DetailTarget } from '../viewmodel/DetailViewModel';
import { ChatViewModel } from '../viewmodel/ChatViewModel';
import { ImageStore } from '../store/ImageStore';
import { ApiError, ApiErrorKind, SessionFactory } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';
import { LoginPage } from './LoginPage';
import { MainPage } from './MainPage';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';

@Entry
@ComponentV2
struct Index {
  @Provider() video: VideoSession = new VideoSession();
  @Provider() bookRevision: number = 0;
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
  private mainReady: boolean = false;
  private pendingTarget?: NotificationTarget;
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
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context) {
        fileTransfer.init(context);
        notifications.requestPermission(context);
      }
    } catch (error) {
      // Storage and notification authorization are best-effort on the page layer.
    }
    notifications.setTargetListener((target: NotificationTarget) => {
      this.pendingTarget = target;
      this.flushTarget();
    });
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
    if (session) {
      this.mainReady = true;
      this.flushTarget();
    }
  }

  private attach(session: SessionScope): void {
    this.session = session;
    this.images.attach(session);
    fileTransfer.setReporter(async (msgId: string, downloadPath: string): Promise<void> => {
      if (this.session === session && session.isActive()) {
        await session.api.msg.fileDownloadRecord.execute({ msgId: msgId, downloadPath: downloadPath });
      }
    });
    const sync = new Sync(session, () => {
      if (this.session === session) {
        this.signOut('登录已失效，请重新登录');
      }
    });
    this.sync = sync;
    notifications.bindSession(this.images, async (target: NotificationTarget, text: string, selfId: string): Promise<boolean> => {
      if (this.sync !== sync || this.signingOut || !session.isActive()) {
        return false;
      }
      const chat = conversation(target.chatId, target.chatType, target.name, target.avatarUrl);
      // Keep the editor's draft, pending attachment and retry state independent of notification sends.
      const outgoing = new MessageStore();
      outgoing.draft = text;
      try {
        await new MessageSender(session, chat, outgoing).send(selfId);
      } catch (error) {
        if (this.sync === sync && error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
          sync.expired();
        }
        return false;
      }
      if (this.sync !== sync || !session.isActive() || outgoing.delivery !== Delivery.Sent) {
        return false;
      }
      sync.replySent(chat, outgoing.items[0]);
      return true;
    });
    this.conversations = new ConversationViewModel(sync.conversations);
    deviceId(this.getUIContext()).then((id: string) => {
      if (this.session === session && session.isActive()) {
        session.startLive(id, sync);
        notifications.bindUploader((token: string) => {
          if (this.session === session && session.isActive()) {
            this.reportPush(session, id, token);
          }
        });
      }
    });
  }

  private async reportPush(session: SessionScope, id: string, token: string): Promise<void> {
    try {
      const open = await notifications.isEnabled();
      if (this.session !== session || !session.isActive()) {
        return;
      }
      await session.api.user.notificationInfo.execute({
        deviceId: id, registrationId: token, isOpen: open ? 1 : 0, type: 2
      });
    } catch (error) {
      // Push registration is optional and must not disrupt normal messaging.
    }
  }

  private detach(): void {
    this.video.dismiss();
    fileTransfer.reset();
    notifications.bindUploader(undefined);
    notifications.bindSession(undefined);
    notifications.clearActive();
    this.sync?.dispose();
    this.sync = undefined;
    this.conversations = undefined;
    this.chats.clear();
    this.activeChatKey = '';
    this.session = undefined;
    this.mainReady = false;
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
      this.pendingTarget = undefined;
      notifications.cancelAll();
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
    notifications.setTargetListener(undefined);
    this.hostWindow?.off('avoidAreaChange', this.onInsets);
    this.hostWindow?.off('keyboardHeightChange', this.onKeyboard);
    this.hostWindow = undefined;
    this.detach();
  }

  private openDetail(target: DetailTarget, member: boolean = false): void {
    const session = this.session;
    if (!session || !session.isActive() || this.signingOut || !target.id ||
      (target.type !== 1 && target.type !== 2 && target.type !== 3) ||
      (!member && this.paths.getAllPathName().includes('Detail'))) {
      return;
    }
    const model = new DetailViewModel(session, target, () => {
      if (this.session === session) {
        this.signOut('登录已失效，请重新登录');
      }
    });
    model.onBookChanged = () => {
      if (this.session === session) {
        this.bookRevision++;
      }
    };
    this.paths.pushPath({ name: 'Detail', param: model });
  }

  private chatFromDetail(model: DetailViewModel): void {
    const target = model.target;
    const chat = conversation(target.id, target.type, model.name, model.avatarUrl);
    this.paths.popToIndex(0, false);
    this.openChat(chat);
  }

  private flushTarget(): void {
    const target = this.pendingTarget;
    if (!target || !this.mainReady || !this.session || !this.sync || !this.session.isActive() || this.signingOut) {
      return;
    }
    this.video.dismiss();
    this.pendingTarget = undefined;
    if (this.paths.size() > 1) {
      this.paths.popToIndex(0, false);
    }
    const known = this.sync.conversations.items.find(item =>
      item.chatType === target.chatType && item.chatId === target.chatId);
    const chat = known ? known : conversation(target.chatId, target.chatType, target.name, target.avatarUrl);
    this.openChat(chat, target.msgId);
  }

  private openChat(chat: Conversation, focusMsgId: string = ''): void {
    const session = this.session;
    if (!this.sync || !session || !session.isActive() || this.signingOut || this.paths.size() !== 1) {
      return;
    }
    notifications.cancelConversation(chat.chatType, chat.chatId);
    const key = `${chat.chatType}:${chat.chatId}`;
    if (!this.chats.has(key)) {
      this.chats.set(key, new ChatViewModel(session, this.sync.open(chat), () => {
        if (this.session === session) {
          this.signOut('登录已失效，请重新登录');
        }
      }));
    }
    const model = this.chats.get(key);
    if (model && focusMsgId) {
      model.requestFocus(focusMsgId);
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
      DetailPage({ model: param as DetailViewModel, onChat: () => { this.chatFromDetail(param as DetailViewModel); },
        onOperation: (mode: string) => { this.paths.pushPath({ name: 'Detail/' + mode, param: param }); } })
    } else if (name.startsWith('Detail/')) {
      DetailPage({ model: param as DetailViewModel, mode: name.substring(7),
        onOperation: (mode: string) => { this.paths.pushPath({ name: 'Detail/' + mode, param: param }); },
        onMember: (target: DetailTarget) => { this.openDetail(target, true); } })
    } else if (name === 'Chat' && this.chats.has(param as string)) {
      ChatPage({ model: this.chats.get(param as string) as ChatViewModel,
        onDetail: (target: DetailTarget) => { this.openDetail(target); } })
    } else {
      NavDestination() {
        if (name === 'Login') {
          LoginPage({
            initialMessage: this.loginMessage,
            onLogin: (session: SessionScope) => {
              this.attach(session);
              this.paths.replacePath({ name: 'Main' });
              this.mainReady = true;
              this.flushTarget();
            }
          })
        } else if (name === 'Main' && this.session && this.conversations) {
          MainPage({
            viewModel: this.conversations,
            session: this.session,
            wideLayout: this.windowWidth >= 600 || !!this.activeChatKey,
            activeChat: this.activeChatKey ? this.chats.get(this.activeChatKey) : undefined,
            onOpen: (chat: Conversation) => { this.openChat(chat); },
            onDetail: (chat: Conversation) => {
              this.openDetail({ id: chat.chatId, type: chat.chatType, name: chat.name, avatarUrl: chat.avatarUrl });
            },
            onSignOut: (reason: string) => { this.signOut(reason); },
            onChatDetail: (target: DetailTarget) => { this.openDetail(target); }
          })
        }
      }
      .hideTitleBar(true)
      .backgroundColor($r('app.color.start_window_background'))
    }
  }

  onBackPress(): boolean {
    if (this.video.item) {
      this.video.back?.();
      return true;
    }
    if (this.windowWidth < 600 && this.activeChatKey && this.paths.size() === 1) {
      this.activeChatKey = '';
      return true;
    }
    return false;
  }

  build() {
    Stack() {
      Navigation(this.paths) {
      }
      .mode(NavigationMode.Stack)
      .hideNavBar(true)
      .navDestination(this.destination)
      if (this.video.item) {
        VideoViewer({ video: this.video })
      }
    }
    .width('100%').height('100%')
    .backgroundColor($r('app.color.start_window_background'))
    .onKeyEvent((event: KeyEvent) => this.video.onKey?.(event) ?? false)
    .onAreaChange((_old: Area, area: Area) => { this.windowWidth = Number(area.width); })
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
