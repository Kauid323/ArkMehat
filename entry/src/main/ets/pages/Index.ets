import { ChatPage } from './ChatPage';
import { ChatViewModel } from '../viewmodel/ChatViewModel';
import { AvatarStore } from '../store/AvatarStore';
import { SessionFactory } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';
import { LoginPage } from './LoginPage';
import { MainPage } from './MainPage';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';

@Entry
@ComponentV2
struct Index {
  @Provider() avatars: AvatarStore = new AvatarStore();
  private chats: Map<string, ChatViewModel> = new Map();
  private paths: NavPathStack = new NavPathStack();
  private conversations: ConversationViewModel = new ConversationViewModel();
  private loginMessage: string = '';
  private session: SessionScope | undefined = undefined;
  private factory: SessionFactory = new SessionFactory();
  private active: boolean = false;
  private signingOut: boolean = false;

  aboutToAppear(): void {
    this.active = true;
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
      this.session = session;
      this.avatars.attach(session);
      this.conversations.attach(session);
    }
    this.paths.pushPath({ name: session ? 'Main' : 'Login' });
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
      this.conversations.detach();
      this.session = undefined;
      this.chats.clear();
      if (this.paths.size() > 1) {
        this.paths.popToIndex(0, false);
      }
      this.loginMessage = reason;
      this.paths.replacePath({ name: 'Login' });
    }
  }

  aboutToDisappear(): void {
    this.active = false;
    this.chats.clear();
    this.conversations.detach();
    this.session = undefined;
  }

  private openChat(chat: Conversation): void {
    const session = this.session;
    if (!session || !session.isActive() || this.signingOut || this.paths.size() !== 1) {
      return;
    }
    const key = `${chat.chatType}:${chat.chatId}`;
    if (!this.chats.has(key)) {
      this.chats.set(key, new ChatViewModel(session, chat, () => {
        if (this.session === session) {
          this.signOut('登录已失效，请重新登录');
        }
      }, (text: string) => { this.conversations.sent(chat, text); }));
    }
    this.paths.pushPath({ name: 'Chat', param: key });
  }

  @Builder
  destination(name: string, param: Object) {
    if (name === 'Chat' && this.chats.has(param as string)) {
      ChatPage({ model: this.chats.get(param as string) as ChatViewModel })
    } else {
      NavDestination() {
        if (name === 'Login') {
          LoginPage({
            initialMessage: this.loginMessage,
            onLogin: (session: SessionScope) => {
              this.session = session;
              this.avatars.attach(session);
              this.conversations.attach(session);
              this.paths.replacePath({ name: 'Main' });
            }
          })
        } else if (name === 'Main' && this.session) {
          MainPage({
            viewModel: this.conversations,
            session: this.session,
            onOpen: (chat: Conversation) => { this.openChat(chat); },
            onSignOut: (reason: string) => { this.signOut(reason); }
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
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
