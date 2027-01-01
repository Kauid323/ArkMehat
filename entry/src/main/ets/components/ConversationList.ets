import { ConversationViewModel } from '../viewmodel/ConversationViewModel';
import { chatKey } from '../store/ConversationStore';
import { Avatar } from './Avatar';
import type { Conversation } from 'yhclient';

@ComponentV2
export struct ConversationList {
  @Event onOpen: (item: Conversation) => void = () => {};
  @Event onDetail: (item: Conversation) => void = () => {};
  @Param endOffset: number = 0;
  @Require @Param viewModel: ConversationViewModel;
  private scrolling: boolean = false;

  aboutToAppear(): void {
    this.viewModel.store.onRefresh = (apply: () => void) => {
      if (this.scrolling || this.viewModel.query.trim()) {
        apply();
        return;
      }
      this.getUIContext().animateTo({ duration: 240, curve: Curve.EaseOut }, apply);
    };
  }

  aboutToDisappear(): void {
    this.viewModel.store.onRefresh = undefined;
  }

  private timeLabel(timestamp: number): string {
    if (timestamp <= 0) {
      return '';
    }
    const date = new Date(timestamp < 100000000000 ? timestamp * 1000 : timestamp);
    const now = new Date();
    if (date.toDateString() === now.toDateString()) {
      return `${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
    }
    return `${date.getMonth() + 1}/${date.getDate()}`;
  }

  build() {
    List() {
      Repeat<Conversation>(this.viewModel.conversations)
        .each((row: RepeatItem<Conversation>) => {
          ListItem() {
            Row({ space: 10 }) {
              Avatar({ url: row.item.avatarUrl, name: row.item.name })
                .accessibilityText('查看' + row.item.name + '的资料')
                .onClick(() => { this.onDetail(row.item); })
              Column({ space: 3 }) {
                Row({ space: 8 }) {
                  Text(row.item.name).fontSize(15).fontWeight(FontWeight.Medium).layoutWeight(1)
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(this.timeLabel(row.item.msgTime || row.item.updateTime)).fontSize(11).opacity(0.55)
                }.width('100%')
                Row({ space: 8 }) {
                  Text((row.item.isAt ? '[有人@我] ' : '') + (row.item.content || '暂无消息'))
                    .fontSize(13).opacity(0.62).layoutWeight(1).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  if (row.item.unreadCount > 0) {
                    Text(row.item.unreadCount > 99 ? '99+' : String(row.item.unreadCount))
                      .fontSize(11).fontColor(Color.White).padding({ left: 5, right: 5, top: 1, bottom: 1 })
                      .borderRadius(10).backgroundColor(row.item.noNotify ? '#8A919D' : '#DA3444')
                      .transition(TransitionEffect.OPACITY.combine(TransitionEffect.scale({ x: 0.8, y: 0.8 })))
                  }
                }.width('100%')
              }.layoutWeight(1)
            }.width('100%').constraintSize({ minHeight: 54 }).padding({ left: 14, right: 14, top: 6, bottom: 6 })
          }.onClick(() => { this.onOpen(row.item); })
          .transition(TransitionEffect.asymmetric(
            TransitionEffect.opacity(0.65).combine(TransitionEffect.translate({ y: -6 })),
            TransitionEffect.OPACITY))
        })
        .key((item: Conversation) => chatKey(item))
        .virtualScroll()
    }.width('100%').contentEndOffset(this.endOffset)
    .onScrollStart(() => { this.scrolling = true; })
    .onScrollStop(() => { this.scrolling = false; })
    .expandSafeArea([SafeAreaType.SYSTEM], this.endOffset > 0 ? [SafeAreaEdge.BOTTOM] : [])
    .divider({ strokeWidth: 0.5, startMargin: 62, color: $r('sys.color.ohos_id_color_list_separator') })
  }
}
