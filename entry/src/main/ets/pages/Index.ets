import { SessionFactory } from 'yhclient';
import type { SessionScope } from 'yhclient';
import { LoginPage } from './LoginPage';
import { MainPage } from './MainPage';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';

@Entry
@ComponentV2
struct Index {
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
      this.loginMessage = reason;
      this.paths.replacePath({ name: 'Login' });
    }
  }

  aboutToDisappear(): void {
    this.active = false;
    this.conversations.detach();
    this.session = undefined;
  }

  @Builder
  destination(name: string) {
    // The route owns the native transition; each page owns its large Navigation title.
    NavDestination() {
      if (name === 'Login') {
        LoginPage({
          initialMessage: this.loginMessage,
          onLogin: (session: SessionScope) => {
            this.session = session;
            this.conversations.attach(session);
            this.paths.replacePath({ name: 'Main' });
          }
        })
      } else if (name === 'Main' && this.session) {
        MainPage({
          viewModel: this.conversations,
          session: this.session,
          onSignOut: (reason: string) => { this.signOut(reason); }
        })
      }
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.start_window_background'))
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
