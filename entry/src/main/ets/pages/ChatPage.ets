import { hdsEffect } from '@kit.UIDesignKit';
import { RowFrame } from '../components/RowFrame';
import type { ChatMessage } from 'yhclient';
import { MessageRow } from '../components/MessageRow';
import { ChatViewModel } from '../viewmodel/ChatViewModel';
import { Delivery, messageKey, compareMessages } from '../store/MessageStore';

@ComponentV2
export struct ChatPage {
  @Require @Param model: ChatViewModel;
  @Event onImage: (key: string) => void = () => {};
  @Local awayFromEnd: boolean = false;
  private scroller: ListScroller = new ListScroller();
  private active: boolean = false;
  private retryEarlier: boolean = false;

  private mounted: boolean = false;
  private visible: boolean = false;
  @Local hasNew: boolean = false;
  @Local glow: number = 0;
  @Local lightX: number = 0;
  @Local lightY: number = 0;
  private readTimer: number = -1;

  @Local entering: Set<string> = new Set();
  private initialLoad: boolean = true;
  private frame: number = 0;

  @Computed
  get messages(): ChatMessage[] {
    return this.model.store.items;
  }

  // History prepends splice the existing array. Animate only genuinely new tail rows.
  @Monitor('messages')
  onMessagesChanged(monitor: IMonitor): void {
    if (this.initialLoad || !this.visible || this.awayFromEnd) {
      return;
    }
    const before = monitor.value('messages')?.before as ChatMessage[];
    const after = this.messages;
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
  messageListView() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      List({ scroller: this.scroller }) {
        Repeat<ChatMessage>(this.messages)
          .each((row: RepeatItem<ChatMessage>) => {
            ListItem() {
              MessageRow({ item: row.item, selfId: this.model.selfId, groupChat: this.model.chat.chatType === 2,
                showTime: this.timeBreak(row.index), onImage: (item: ChatMessage) => { this.onImage(messageKey(item)); } })
            }
            .translate({ y: this.entering.has(messageKey(row.item)) ? 14 : 0 })
            .opacity(this.entering.has(messageKey(row.item)) ? 0.15 : 1)
          })
          .key((item: ChatMessage) => messageKey(item))
          .virtualScroll()
      }.width('100%').height('100%').stackFromEnd(true).maintainVisibleContentPosition(true)
      .contentEndOffset(4).contentStartOffset(this.model.error ? 4 : 60)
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
            Row().width(10).height(10).borderRadius(5).backgroundColor('#315ECF').margin(2).hitTestBehavior(HitTestMode.None)
              .transition(TransitionEffect.scale({ x: 0.4, y: 0.4 }).animation({ duration: 160 }))
          }
        }.margin({ right: 14, bottom: 10 })
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 10 }))
          .combine(TransitionEffect.scale({ x: 0.85, y: 0.85 })).animation({ duration: 180, curve: Curve.EaseOut }))
      }
    }.width('100%').layoutWeight(1)
  }

  private touchComposer(event: TouchEvent): void {
    if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      this.getUIContext().animateTo({ duration: 270, curve: Curve.EaseOut }, () => {
        this.glow = 0;
      });
      return;
    }
    const touch = event.touches[0];
    if (touch) {
      this.lightX = touch.x;
      this.lightY = touch.y;
      if (event.type === TouchType.Down) {
        this.getUIContext().animateTo({ duration: 180, curve: Curve.EaseInOut }, () => {
          this.glow = 1;
        });
      }
    }
  }

  private editDraft(text: string): void {
    const store = this.model.store;
    store.draft = text;
    if (store.delivery !== Delivery.Sending && !store.sendError && text !== store.outgoingText) {
      store.delivery = Delivery.Pending;
    }
  }

  @Builder
  composerAction() {
    Stack() {
      if (this.model.store.draft.trim().length > 0) {
        Button({ type: ButtonType.Circle }) {
          if (this.model.store.delivery === Delivery.Sending) {
            LoadingProgress().width(19).height(19).color(Color.White)
          } else if (this.model.store.sendError && this.model.store.draft === this.model.store.outgoingText) {
            Text('重试').fontSize(12).fontColor(Color.White)
          } else {
            SymbolGlyph($r('sys.symbol.arrow_up')).fontSize(20).fontWeight(FontWeight.Bold).fontColor([Color.White])
          }
        }.width(36).height(36).padding(0).backgroundColor('#315ECF')
        .accessibilityText(this.model.store.delivery === Delivery.Sending ? '发送中' :
          this.model.store.sendError && this.model.store.draft === this.model.store.outgoingText ? '重试' : '发送')
        .enabled(!this.model.loading && this.model.store.delivery !== Delivery.Sending)
        .focusOnTouch(false)
        .onClick(() => { this.submit(); })
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.scale({ x: 0.65, y: 0.65 }))
          .combine(TransitionEffect.translate({ y: 5 })).animation({ duration: 180, curve: Curve.EaseOut }))
      } else {
        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.plus')).fontSize(22).fontWeight(FontWeight.Medium)
            .fontColor([$r('sys.color.ohos_id_color_text_primary')])
        }.width(36).height(36).padding(0).backgroundColor(Color.Transparent)
        .accessibilityText('添加常用语')
        .bindMenu([
          { value: '你好', action: () => { this.editDraft('你好'); } },
          { value: '收到', action: () => { this.editDraft('收到'); } },
          { value: '谢谢', action: () => { this.editDraft('谢谢'); } }
        ])
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.scale({ x: 0.7, y: 0.7 }))
          .combine(TransitionEffect.rotate({ z: 1, angle: 45 })).animation({ duration: 180, curve: Curve.EaseOut }))
      }
    }.width(36).height(36)
  }

  @Builder
  composer() {
    if (this.model.store.sendError) {
      Text(this.model.store.draft === this.model.store.outgoingText ? this.model.store.sendError :
        '上一条：' + this.model.store.sendError + ' · ' + this.model.store.outgoingText)
        .copyOption(CopyOptions.LocalDevice).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
        .fontSize(13).fontColor($r('sys.color.ohos_id_color_warning'))
        .padding({ top: 6, left: 16, right: 16 })
    }
    Row({ space: 4 }) {
      TextArea({ text: this.model.store.draft, placeholder: '输入消息' })
        .layoutWeight(1).fontSize(15).lineHeight(22).maxLines(5)
        .padding({ left: 12, right: 4, top: 7, bottom: 7 }).backgroundColor(Color.Transparent)
        .onChange((text: string) => { this.editDraft(text); })
      this.composerAction()
    }.alignItems(VerticalAlign.Bottom).padding(4).borderRadius(22)
    .backgroundColor($r('app.color.profile_card'))
    .overlay(this.touchLight(), { align: Alignment.Center })
    .onTouch((event: TouchEvent) => { this.touchComposer(event); })
    .margin({ left: 12, right: 12, top: 4, bottom: 2 })
  }

  @Builder
  touchLight() {
    Row().width('100%').height('100%').borderRadius(22).clip(true)
      .radialGradient({ center: [this.lightX, this.lightY], radius: 110,
        colors: [['#286497FF', 0], ['#006497FF', 1]] })
      .visualEffect(new hdsEffect.HdsEffectBuilder().pointLight({
        sourceType: this.glow > 0 ? hdsEffect.PointLightSourceType.SOFT : hdsEffect.PointLightSourceType.NONE,
        illuminatedType: hdsEffect.PointLightIlluminatedType.BORDER
      }).buildEffect())
      .opacity(this.glow).hitTestBehavior(HitTestMode.None)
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
          }.width('100%').padding({ left: 16, right: 8, top: 56 })
        }
        if (this.model.store.items.length) {
          this.messageListView()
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
    .onHidden(() => { this.visible = false; this.glow = 0; })
    .title(this.model.chat.name, {
      barStyle: BarStyle.STACK,
      backgroundColor: Color.Transparent,
      backgroundBlurStyle: BlurStyle.BACKGROUND_THIN
    })
    .menus(this.actions).backgroundColor($r('app.color.start_window_background'))
  }
}
