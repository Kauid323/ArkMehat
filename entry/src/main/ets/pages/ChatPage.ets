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

  private mounted: boolean = false;
  private visible: boolean = false;
  @Local hasNew: boolean = false;
  private readTimer: number = -1;

  aboutToAppear(): void {
    this.active = true;
    this.model.store.onLive = () => {
      if (this.awayFromEnd) {
        this.hasNew = true;
      } else if (this.visible) {
        this.bottom();
      }
    };
    this.load(false);
  }

  aboutToDisappear(): void {
    this.model.store.onLive = undefined;
    this.active = false;
    clearTimeout(this.readTimer);
  }

  private reachedEnd(): void {
    this.awayFromEnd = false;
    this.hasNew = false;
    if (this.readTimer < 0) {
      this.readTimer = setTimeout(() => {
        this.readTimer = -1;
        if (this.active && this.visible && this.mounted && !this.awayFromEnd &&
          !this.model.loading && !this.model.error && this.model.store.items.length && this.scroller.isAtEnd()) {
          this.model.sync.markRead();
        }
      }, 250);
    }
  }

  private bottom(): void {
    if (this.active && this.model.store.items.length && this.mounted) {
      this.scroller.scrollToIndex(this.model.store.items.length - 1, false, ScrollAlign.END);
      this.reachedEnd();
    }
  }

  private async load(earlier: boolean): Promise<void> {
    if (this.model.loading || !this.active) {
      return;
    }
    this.retryEarlier = earlier;
    const hadMessages = this.model.store.items.length > 0;
    if (await this.model.load(earlier) && !this.awayFromEnd) {
      if (!earlier && hadMessages) {
        this.bottom();
      } else if (this.active && this.visible && this.mounted && this.scroller.isAtEnd()) {
        this.reachedEnd();
      }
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
      .contentEndOffset(4).contentStartOffset(4)
      .onAppear(() => { this.mounted = true; })
      .onDisAppear(() => { this.mounted = false; })
      .onReachEnd(() => { this.reachedEnd(); })
      .onDidScroll(() => {
        if (!this.scroller.isAtEnd()) {
          this.awayFromEnd = true;
        } else if (this.awayFromEnd) {
          this.reachedEnd();
        }
      })
      .onScrollIndex((first: number) => {
        if (first <= 2 && !this.model.error && this.model.store.hasEarlier) {
          this.load(true);
        }
      })
      if (this.awayFromEnd) {
        Button(this.hasNew ? '有新消息 ↓' : '回到底部').fontSize(13).height(34).margin(12).onClick(() => { this.bottom(); })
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
        .layoutWeight(1).fontSize(15).maxLines(5).borderRadius(18).backgroundColor($r('app.color.profile_card'))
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
    }.width('100%').alignItems(VerticalAlign.Bottom).padding({ left: 12, right: 12, top: 6, bottom: 6 })
  }

  @Builder
  actions() {
    SymbolGlyph($r('sys.symbol.more')).fontSize(22).padding(10).accessibilityText('更多')
      .bindMenu([
        { value: '回到最新消息', action: () => { this.bottom(); } },
        { value: '同步消息', action: () => { this.load(false); } }
      ])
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
    }
    .onShown(() => {
      this.visible = true;
      if (!this.awayFromEnd) {
        this.bottom();
      }
    })
    .onHidden(() => { this.visible = false; })
    .title(this.model.chat.name).menus(this.actions).backgroundColor($r('app.color.start_window_background'))
  }
}
