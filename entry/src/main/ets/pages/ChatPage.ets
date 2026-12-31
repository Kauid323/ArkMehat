import type { ChatMessage } from 'yhclient';
import { MessageRow } from '../components/MessageRow';
import { ChatViewModel } from '../viewmodel/ChatViewModel';
import { Delivery, messageKey } from '../store/MessageStore';

@ComponentV2
export struct ChatPage {
  @Require @Param model: ChatViewModel;
  @Local awayFromEnd: boolean = false;
  private scroller: ListScroller = new ListScroller();
  private active: boolean = false;
  private retryEarlier: boolean = false;

  aboutToAppear(): void {
    this.active = true;
    this.load(false);
  }

  aboutToDisappear(): void {
    this.active = false;
  }

  private bottom(): void {
    if (this.active && this.model.store.items.length) {
      this.scroller.scrollToIndex(this.model.store.items.length - 1, false, ScrollAlign.END);
    }
  }

  private async load(earlier: boolean): Promise<void> {
    if (this.model.loading || !this.active) {
      return;
    }
    this.retryEarlier = earlier;
    const hadMessages = this.model.store.items.length > 0;
    if (await this.model.load(earlier) && !earlier && hadMessages) {
      this.bottom();
    }
  }

  private async submit(): Promise<void> {
    this.retryEarlier = false;
    const hadMessages = this.model.store.items.length > 0;
    if (await this.model.send() && hadMessages) {
      this.bottom();
    }
  }

  private timeBreak(index: number): boolean {
    const items = this.model.store.items;
    return index <= 0 || (index < items.length && items[index].sendTime - items[index - 1].sendTime >= 300000);
  }

  @Builder
  messages() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      List({ scroller: this.scroller }) {
        Repeat<ChatMessage>(this.model.store.items)
          .each((row: RepeatItem<ChatMessage>) => {
            ListItem() {
              MessageRow({ item: row.item, selfId: this.model.selfId, groupChat: this.model.chat.chatType === 2,
                showTime: this.timeBreak(row.index) })
            }
          })
          .key((item: ChatMessage) => messageKey(item))
          .virtualScroll()
      }.width('100%').height('100%').stackFromEnd(true).maintainVisibleContentPosition(true)
      .contentEndOffset(6).contentStartOffset(6)
      .onScrollIndex((first: number, last: number) => {
        this.awayFromEnd = last < this.model.store.items.length - 1;
        if (first <= 2 && !this.model.error && this.model.store.hasEarlier) {
          this.load(true);
        }
      })
      if (this.awayFromEnd) {
        Button('回到底部').fontSize(13).height(34).margin(12).onClick(() => { this.bottom(); })
      }
    }.width('100%').layoutWeight(1)
  }

  @Builder
  composer() {
    Divider().opacity(0.55)
    if (this.model.store.sendError) {
      Text(this.model.store.sendError).fontSize(13).fontColor($r('sys.color.ohos_id_color_warning'))
        .padding({ top: 6, left: 12, right: 12 })
    }
    Row({ space: 8 }) {
      TextArea({ text: this.model.store.draft, placeholder: '输入消息' })
        .layoutWeight(1).fontSize(16).maxLines(5).borderRadius(18).backgroundColor($r('app.color.profile_card'))
        .enabled(this.model.store.delivery !== Delivery.Sending)
        .onChange((text: string) => {
          this.model.store.draft = text;
          if (text !== this.model.store.outgoingText) {
            this.model.store.sendError = '';
            this.model.store.delivery = Delivery.Pending;
          }
        })
      Button(this.model.store.delivery === Delivery.Sending ? '发送中' :
        (this.model.store.sendError ? '重试' : '发送')).height(38).fontSize(15)
        .enabled(!this.model.loading && this.model.store.delivery !== Delivery.Sending && !!this.model.store.draft.trim())
        .onClick(() => { this.submit(); })
    }.width('100%').alignItems(VerticalAlign.Bottom).padding({ left: 12, right: 12, top: 8, bottom: 8 })
  }

  @Builder
  actions() {
    if (this.model.loading) {
      LoadingProgress().width(20).height(20).margin({ right: 12 })
    } else {
      Button('刷新').buttonStyle(ButtonStyleMode.TEXTUAL).fontSize(14).onClick(() => { this.load(false); })
    }
  }

  build() {
    NavDestination() {
      Column() {
        if (this.model.error) {
          Row({ space: 6 }) {
            Text(this.model.error).layoutWeight(1).fontSize(13).fontColor($r('sys.color.ohos_id_color_warning'))
            Button('重试').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.load(this.retryEarlier); })
          }.width('100%').padding({ left: 16, right: 8 })
        }
        if (this.model.store.items.length) {
          this.messages()
        } else {
          Column() {
            if (this.model.loading) {
              LoadingProgress().width(28).height(28)
            } else if (!this.model.error) {
              Text('暂无消息').fontSize(14).opacity(0.6)
            }
          }.layoutWeight(1).justifyContent(FlexAlign.Center)
        }
        this.composer()
      }.width('100%').height('100%')
    }.title(this.model.chat.name).menus(this.actions).backgroundColor($r('app.color.start_window_background'))
  }
}
