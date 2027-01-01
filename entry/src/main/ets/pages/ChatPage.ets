import { RowFrame } from '../components/RowFrame';
import type { ChatMessage } from 'yhclient';
import { MessageRow } from '../components/MessageRow';
import { ChatViewModel } from '../viewmodel/ChatViewModel';
import { Delivery, messageKey, compareMessages } from '../store/MessageStore';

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

  @Local entering: Set<string> = new Set();
  private initialLoad: boolean = true;
  private frame: number = 0;

  // History prepends splice the existing array. Animate only genuinely new tail rows.
  @Monitor('model.store.items')
  onMessagesChanged(monitor: IMonitor): void {
    if (this.initialLoad || !this.visible || this.awayFromEnd) {
      return;
    }
    const before = monitor.value('model.store.items')?.before as ChatMessage[];
    const after = this.model.store.items;
    if (!before || after.length <= before.length) {
      return;
    }
    const tail = before[before.length - 1];
    const keys = new Set<string>();
    for (let i = after.length - 1; i >= Math.max(0, after.length - 6); i--) {
      const item = after[i];
      if (tail && (messageKey(item) === messageKey(tail) || compareMessages(item, tail) <= 0)) {
        break;
      }
      keys.add(messageKey(item));
    }
    if (keys.size) {
      this.entering = keys;
      const frame = ++this.frame;
      this.getUIContext().postFrameCallback(new RowFrame(() => {
        if (this.active && this.frame === frame) {
          this.getUIContext().animateTo({ duration: 210, curve: Curve.EaseOut }, () => {
            this.entering = new Set<string>();
          });
        }
      }));
    }
  }

  aboutToAppear(): void {
    this.active = true;
    this.model.store.onLive = () => {
      if (this.awayFromEnd) {
        this.hasNew = true;
      } else if (this.visible) {
        this.bottom();
      }
    };
    this.load(false).finally(() => { this.initialLoad = false; });
  }

  aboutToDisappear(): void {
    this.model.store.onLive = undefined;
    this.active = false;
    this.frame++;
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

  private bottom(smooth: boolean = false): void {
    if (this.active && this.model.store.items.length && this.mounted) {
      this.scroller.scrollToIndex(this.model.store.items.length - 1, smooth, ScrollAlign.END);
      if (!smooth) {
        this.reachedEnd();
      }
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
            .translate({ y: this.entering.has(messageKey(row.item)) ? 14 : 0 })
            .opacity(this.entering.has(messageKey(row.item)) ? 0.15 : 1)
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
        Stack({ alignContent: Alignment.TopEnd }) {
          Button({ type: ButtonType.Circle }) {
            SymbolGlyph($r('sys.symbol.arrow_down')).fontSize(21).fontWeight(FontWeight.Medium)
              .fontColor([$r('sys.color.ohos_id_color_text_primary')])
          }.width(40).height(40).padding(0).backgroundColor($r('app.color.start_window_background'))
          .shadow({ radius: 10, color: '#24000000', offsetY: 2 })
          .accessibilityText(this.hasNew ? '有新消息，回到底部' : '回到底部')
          .onClick(() => { this.bottom(true); })
          if (this.hasNew) {
            Circle().width(10).height(10).fill('#315ECF').margin(2).hitTestBehavior(HitTestMode.None)
              .transition(TransitionEffect.scale({ x: 0.4, y: 0.4 }).animation({ duration: 160 }))
          }
        }.margin({ right: 14, bottom: 10 })
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 10 }))
          .combine(TransitionEffect.scale({ x: 0.85, y: 0.85 })).animation({ duration: 180, curve: Curve.EaseOut }))
      }
    }.width('100%').layoutWeight(1)
  }

  @Builder
  composer() {
    if (this.model.store.sendError) {
      Text(this.model.store.sendError).fontSize(13).fontColor($r('sys.color.ohos_id_color_warning'))
        .padding({ top: 6, left: 16, right: 16 })
    }
    Row({ space: 4 }) {
      TextArea({ text: this.model.store.draft, placeholder: '输入消息' })
        .layoutWeight(1).fontSize(15).lineHeight(22).maxLines(5)
        .padding({ left: 12, right: 4, top: 7, bottom: 7 }).backgroundColor(Color.Transparent)
        .enabled(this.model.store.delivery !== Delivery.Sending)
        .onChange((text: string) => {
          this.model.store.draft = text;
          if (text !== this.model.store.outgoingText) {
            this.model.store.sendError = '';
            this.model.store.delivery = Delivery.Pending;
          }
        })
      Button({ type: ButtonType.Circle }) {
        if (this.model.store.delivery === Delivery.Sending) {
          LoadingProgress().width(19).height(19).color(Color.White)
        } else if (this.model.store.sendError) {
          Text('重试').fontSize(12).fontColor(Color.White)
        } else {
          SymbolGlyph($r('sys.symbol.arrow_up')).fontSize(20).fontWeight(FontWeight.Bold).fontColor([Color.White])
        }
      }.width(36).height(36).padding(0).backgroundColor('#315ECF')
        .accessibilityText(this.model.store.delivery === Delivery.Sending ? '发送中' : this.model.store.sendError ? '重试' : '发送')
        .enabled(!this.model.loading && this.model.store.delivery !== Delivery.Sending && !!this.model.store.draft.trim())
        .onClick(() => { this.submit(); })
    }.alignItems(VerticalAlign.Bottom).padding(4).borderRadius(22)
    .backgroundColor($r('app.color.profile_card')).margin({ left: 12, right: 12, top: 5, bottom: 8 })
  }

  @Builder
  actions() {
    SymbolGlyph($r('sys.symbol.more')).fontSize(22).padding(10).accessibilityText('更多')
      .bindMenu([
        { value: '回到最新消息', action: () => { this.bottom(true); } },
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
