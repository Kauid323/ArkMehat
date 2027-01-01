import { ActionIcon } from './ActionIcon';
import { Motion, LoadingRows } from './Motion';
import { PlusButton } from './PlusButton';
import type { Conversation } from 'yhclient';
import { ConversationList } from './ConversationList';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';

@ComponentV2
export struct ConversationTab {
  @Param endOffset: number = 0;
  @Require @Param viewModel: ConversationViewModel;
  @Event onOpen: (item: Conversation) => void = () => {};
  @Event onDetail: (item: Conversation) => void = () => {};
  @Local searching: boolean = false;

  aboutToAppear(): void {
    this.viewModel.store.loadPins();
    if (!this.viewModel.store.items.length) {
      this.viewModel.load();
    }
  }

  @Builder
  titleActions() {
    Row() {
      PlusButton({ label: '会话操作' })
        .bindMenu([
          { value: '查找会话', action: () => { Motion.change(this.getUIContext(), () => { this.searching = true; }); } },
          { value: '同步会话', action: () => { this.viewModel.store.loadPins(); this.viewModel.load(); } }
        ])
    }.padding({ left: 8, right: 16 })
  }

  build() {
    Navigation() {
      Column() {
        if (this.searching) {
          Row({ space: 6 }) {
            Search({ value: this.viewModel.query, placeholder: '搜索名称或云湖 ID' })
              .layoutWeight(1).constraintSize({ minHeight: 40 }).onChange((value: string) => { this.viewModel.query = value; })
            ActionIcon({ icon: $r('sys.symbol.xmark'), label: '取消' }).onClick(() => {
              this.viewModel.query = '';
              Motion.change(this.getUIContext(), () => { this.searching = false; });
            })
          }.width('100%').padding({ left: 14, right: 6, bottom: 6 }).transition(Motion.reveal())
        }
        if (this.viewModel.store.message || this.viewModel.store.reconnecting) {
          Text(this.viewModel.store.message || '正在重新连接…')
            .fontColor($r('sys.color.ohos_id_color_warning')).fontSize(Motion.caption)
            .padding({ left: 14, right: 14, top: 4, bottom: 4 })
        }
        if (this.viewModel.conversations.length > 0) {
          ConversationList({ viewModel: this.viewModel, endOffset: this.endOffset, onOpen: this.onOpen, onDetail: this.onDetail }).layoutWeight(1)
        } else if (this.viewModel.store.loading) {
          LoadingRows({ label: '正在加载会话' })
        } else {
          Column() {
            if (this.viewModel.store.message) {
              ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重新加载' }).onClick(() => { this.viewModel.load(); })
            } else {
              Text(this.viewModel.query ? '未找到会话' : '暂无会话')
                .fontSize(14).opacity(0.6)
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
