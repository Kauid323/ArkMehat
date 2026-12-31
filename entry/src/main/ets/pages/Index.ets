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

  aboutToAppear(): void {
    this.paths.pushPath({ name: 'Login' }, false);
  }

  aboutToDisappear(): void {
    this.conversations.detach();
  }

  @Builder
  destination(name: string) {
    if (name === 'Login') {
      LoginPage({
        initialMessage: this.loginMessage,
        onLogin: (session: SessionScope) => {
          this.conversations.attach(session);
          this.paths.replacePath({ name: 'Main' }, false);
        }
      })
    } else if (name === 'Main') {
      MainPage({
        viewModel: this.conversations,
        onSignOut: (reason: string) => {
          this.conversations.detach();
          this.loginMessage = reason;
          this.paths.replacePath({ name: 'Login' }, false);
        }
      })
    }
  }

  build() {
    Navigation(this.paths) {
    }
    .mode(NavigationMode.Stack)
    .hideNavBar(true)
    .navDestination(this.destination)
    .backgroundColor($r('app.color.start_window_background'))
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
