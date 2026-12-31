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
  private accountId: string = '';

  aboutToAppear(): void {
    this.paths.pushPath({ name: 'Login' });
  }

  aboutToDisappear(): void {
    this.conversations.detach();
  }

  @Builder
  destination(name: string) {
    // The route owns the native transition; each page owns its large Navigation title.
    NavDestination() {
      if (name === 'Login') {
        LoginPage({
          initialMessage: this.loginMessage,
          onLogin: (session: SessionScope) => {
            this.accountId = session.accountId;
            this.conversations.attach(session);
            this.paths.replacePath({ name: 'Main' });
          }
        })
      } else if (name === 'Main') {
        MainPage({
          viewModel: this.conversations,
          accountId: this.accountId,
          onSignOut: (reason: string) => {
            this.conversations.detach();
            this.accountId = '';
            this.loginMessage = reason;
            this.paths.replacePath({ name: 'Login' });
          }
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
