import type { Conversation } from 'yhclient';
import { ConversationList } from './ConversationList';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';

@ComponentV2
export struct ConversationTab {
  @Param endOffset: number = 0;
  @Require @Param viewModel: ConversationViewModel;
  @Event onSignOut: (reason: string) => void = () => {};
  @Local conversations: Conversation[] = [];
  @Local loading: boolean = false;
  @Local message: string = '';

  private active: boolean = false;

  aboutToDisappear(): void {
    this.active = false;
  }

  aboutToAppear(): void {
    this.active = true;
    this.refresh();
  }

  private async refresh(): Promise<void> {
    if (this.loading) {
      return;
    }
    this.loading = true;
    this.message = '';
    await this.viewModel.load((items: Conversation[]) => {
      this.conversations = items;
    });
    if (!this.active) {
      return;
    }
    this.loading = false;
    if (this.viewModel.expired) {
      this.onSignOut('登录已失效，请重新登录');
      return;
    }
    this.message = this.viewModel.message;
  }

  @Builder
  titleActions() {
    Row() {
      if (this.loading) {
        LoadingProgress().width(18).height(18).margin({ right: 12 })
      } else {
        Button('刷新').buttonStyle(ButtonStyleMode.TEXTUAL).fontSize(14)
          .onClick(() => { this.refresh(); })
      }
    }
  }

  build() {
    Navigation() {
      Column() {
        if (this.message.length > 0) {
          Text(this.message).fontColor($r('sys.color.ohos_id_color_warning')).fontSize(13)
            .padding({ left: 14, right: 14, top: 4, bottom: 4 })
        }
        if (this.conversations.length > 0) {
          ConversationList({ conversations: this.conversations, endOffset: this.endOffset }).layoutWeight(1)
        } else {
          Column() {
            if (this.message.length > 0) {
              Button('重新加载').onClick(() => { this.refresh(); })
            } else {
              Text(this.loading ? '正在加载会话…' : '暂无会话').fontSize(14).opacity(0.6)
            }
          }.layoutWeight(1).justifyContent(FlexAlign.Center).padding({ bottom: this.endOffset })
        }
      }.width('100%').height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], this.endOffset > 0 ? [SafeAreaEdge.BOTTOM] : [])
    }
    .mode(NavigationMode.Stack)
    .title('会话', { backgroundColor: $r('app.color.start_window_background') })
    .titleMode(NavigationTitleMode.Free)
    .menus(this.titleActions)
    .backgroundColor($r('app.color.start_window_background'))
  }
}
