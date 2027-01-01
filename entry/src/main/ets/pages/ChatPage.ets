import { BlurStrategy, HdsNavDestination, ScrollEffectType, hdsEffect, hdsMaterial } from '@kit.UIDesignKit';
import { uiMaterial } from '@kit.ArkUI';
import { deviceInfo } from '@kit.BasicServicesKit';
import type { ChatMessage } from 'yhclient';
import { MessageRow } from '../components/MessageRow';
import { RowFrame } from '../components/RowFrame';
import { HISTORY_PAGE_SIZE } from '../sync/ChatSync';
import { ChatViewModel } from '../viewmodel/ChatViewModel';
import type { DetailTarget } from '../viewmodel/DetailViewModel';
import { common } from '@kit.AbilityKit';
import { AttachmentAction } from '../storage/AttachmentPicker';
import { Delivery, messageKey } from '../store/MessageStore';

const DRAWER_HEIGHT: number = 104;

class ComposerMaterial implements AttributeModifier<RowAttribute> {
  applyNormalAttribute(row: RowAttribute): void {
    if (deviceInfo.apiAvailable('26.0.0')) {
      row.systemMaterial(new uiMaterial.ImmersiveMaterial({
        style: uiMaterial.ImmersiveStyle.REGULAR, interactive: true, applyShadow: true, colorInvert: true
      }));
    }
  }
}

@ComponentV2
export struct ChatPage {
  @Require @Param model: ChatViewModel;
  @Event onImage: (key: string) => void = () => {};
  @Event onDetail: (target: DetailTarget) => void = () => {};
  @Local awayFromEnd: boolean = false;
  private scroller: ListScroller = new ListScroller();
  private active: boolean = false;
  private retryEarlier: boolean = false;

  private mounted: boolean = false;
  private visible: boolean = false;
  @Local hasNew: boolean = false;
  private readonly material: ComposerMaterial = new ComposerMaterial();
  @Consumer() statusInset: number = 0;
  @Consumer() bottomInset: number = 0;
  @Consumer() keyboardVisible: boolean = false;
  @Local lightX: number = 0;
  @Local lightY: number = 0;
  @Local glow: number = 0;
  @Local drawerOpen: boolean = false;
  @Local composerHeight: number = 48;

  @Computed
  get composerInset(): number {
    return this.composerHeight + (this.drawerOpen ? DRAWER_HEIGHT : 0) + (this.keyboardVisible ? 4 : this.bottomInset + 2);
  }
  private readTimer: number = -1;
  private initialLoad: boolean = true;
  private touching: boolean = false;
  private scrolling: boolean = false;
  private firstVisible: number = -1;
  @Local entering: Set<string> = new Set<string>();

  private playSend(id: string): void {
    if (!this.entering.has(id)) {
      return;
    }
    this.getUIContext().postFrameCallback(new RowFrame(() => {
      if (!this.active || !this.entering.has(id)) {
        return;
      }
      this.getUIContext().animateTo({ duration: 320, curve: Curve.EaseOut }, () => {
        this.entering.delete(id);
      });
    }));
  }

  aboutToAppear(): void {
    this.active = true;
    this.model.store.onLocalInsert = (id: string) => {
      if (this.visible) {
        this.entering.add(id);
      }
    };
    this.model.store.onAppend = (apply: () => void) => {
      if (this.visible && this.mounted && this.model.store.items.length && !this.scroller.isAtEnd()) {
        this.awayFromEnd = true;
      }
      if (this.initialLoad || !this.visible || !this.mounted || !this.following()) {
        apply();
        return;
      }
      // Repeat needs the data change and bottom alignment in the same layout transaction.
      this.getUIContext().animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
        apply();
        this.bottom();
      });
    };
    this.model.store.onLive = () => {
      if (!this.following()) {
        this.hasNew = true;
      }
    };
    this.load(false).finally(() => { this.initialLoad = false; });
  }

  aboutToDisappear(): void {
    this.model.store.onLive = undefined;
    this.model.store.onLocalInsert = undefined;
    this.model.store.onAppend = undefined;
    this.active = false;
    clearTimeout(this.readTimer);
  }

  private following(): boolean {
    return !this.touching && !this.scrolling && !this.awayFromEnd;
  }

  private updatePosition(): void {
    if (!this.mounted || !this.visible) {
      return;
    }
    if (!this.scroller.isAtEnd()) {
      this.awayFromEnd = true;
    } else if (!this.touching && !this.scrolling) {
      this.reachedEnd();
    }
  }

  private reachedEnd(): void {
    this.awayFromEnd = false;
    this.hasNew = false;
    if (this.readTimer < 0) {
      this.readTimer = setTimeout(() => {
        this.readTimer = -1;
        if (this.active && this.visible && this.mounted && this.following() &&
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
    if (await this.model.load(earlier) && this.following()) {
      if (!earlier && hadMessages) {
        this.bottom();
      } else if (this.active && this.visible && this.mounted && this.scroller.isAtEnd()) {
        this.reachedEnd();
      }
    }
  }

  private async submit(): Promise<void> {
    this.retryEarlier = false;
    const wasReadingHistory = this.awayFromEnd;
    if (await this.model.send() && wasReadingHistory && this.visible && this.awayFromEnd) {
      this.bottom(true);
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
        Repeat<ChatMessage>(this.model.store.items)
          .each((row: RepeatItem<ChatMessage>) => {
            ListItem() {
              MessageRow({ item: row.item, selfId: this.model.selfId, groupChat: this.model.chat.chatType === 2,
                pending: this.model.store.pendingMedia?.row === row.item ? this.model.store.pendingMedia : undefined,
                failed: !!this.model.store.sendError && row.item.msgId === this.model.store.outgoingId,
                entering: this.entering.has(row.item.msgId), onEnter: (id: string) => { this.playSend(id); },
                showTime: this.timeBreak(row.index), onImage: (item: ChatMessage) => { this.onImage(messageKey(item)); },
                onSender: (item: ChatMessage) => {
                  this.onDetail({ id: item.senderId, type: item.senderType, name: item.nickname, avatarUrl: item.avatarUrl });
                } })
            }
            .transition(TransitionEffect.asymmetric(
              TransitionEffect.scale({ x: 0.98, y: 0.98, centerX: '50%', centerY: '100%' })
                .combine(TransitionEffect.opacity(0.8)), TransitionEffect.IDENTITY))
          })
          .key((item: ChatMessage) => messageKey(item))
          .virtualScroll()
      }.width('100%').height('100%').stackFromEnd(true).maintainVisibleContentPosition(true)
      .contentEndOffset(this.composerInset + 4).contentStartOffset(this.model.error ? 4 : this.statusInset + 56)
      .onAppear(() => { this.mounted = true; })
      .onDisAppear(() => { this.mounted = false; })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.touching = true;
          this.setDrawer(false);
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.touching = false;
          this.updatePosition();
        }
      })
      .onScrollStart(() => { this.scrolling = true; })
      .onScrollStop(() => {
        this.scrolling = false;
        this.updatePosition();
      })
      .onReachEnd(() => { this.updatePosition(); })
      .onDidScroll(() => { this.updatePosition(); })
      .onScrollIndex((first: number, last: number) => {
        const movingUp = first < this.firstVisible;
        this.firstVisible = first;
        // Count scrollable rows on the initial page, then at most one page per prepend.
        const range = Math.min(HISTORY_PAGE_SIZE, this.model.store.items.length - (last - first + 1));
        if (movingUp && first >= 0 && first <= Math.floor(range / 5) && !this.scroller.isAtEnd() &&
          !this.model.loading && !this.model.error && this.model.store.hasEarlier) {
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
        }.margin({ right: 14, bottom: this.composerInset + 10 })
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 10 }))
          .combine(TransitionEffect.scale({ x: 0.85, y: 0.85 })).animation({ duration: 180, curve: Curve.EaseOut }))
      }
    }.width('100%').height('100%')
  }

  private touchComposer(event: TouchEvent): void {
    const touch = event.touches[0];
    if (touch && (event.type === TouchType.Down || event.type === TouchType.Move)) {
      this.lightX = touch.x;
      this.lightY = touch.y;
    }
    if (event.type === TouchType.Move) {
      return;
    }
    const down = event.type === TouchType.Down;
    this.getUIContext().animateTo({ duration: down ? 140 : 260, curve: Curve.EaseOut }, () => {
      this.glow = down ? 1 : 0;
    });
  }

  @Builder
  touchLight() {
    Row().width('100%').height('100%').borderRadius(22).clip(true)
      .radialGradient({ center: [this.lightX, this.lightY], radius: 104,
        colors: [['#526DA8FF', 0], ['#2576AAFF', 0.45], ['#0076AAFF', 1]] })
      .opacity(this.glow).hitTestBehavior(HitTestMode.None)
  }

  private editDraft(text: string): void {
    const store = this.model.store;
    store.draft = text;
    if (store.delivery !== Delivery.Sending && !store.sendError && text !== store.outgoingText) {
      store.delivery = Delivery.Pending;
    }
  }

  private setDrawer(open: boolean): void {
    if (this.drawerOpen === open) {
      return;
    }
    if (open) {
      this.getUIContext().getFocusController().clearFocus();
    }
    this.getUIContext().animateTo({ duration: open ? 300 : 230, curve: Curve.EaseInOut }, () => {
      this.drawerOpen = open;
    });
  }

  @Builder
  attachment(label: string, icon: Resource, tint: string, action: AttachmentAction) {
    Button({ type: ButtonType.Normal }) {
      Column({ space: 6 }) {
        SymbolGlyph(icon).fontSize(25).fontColor([tint])
        Text(label).fontSize(13).fontColor($r('sys.color.ohos_id_color_text_primary'))
      }
    }.height(76).layoutWeight(1).padding(0).borderRadius(18)
    .backgroundColor($r('app.color.profile_card')).accessibilityText(label)
    .enabled(!this.model.loading && !this.model.preparing && this.model.store.delivery !== Delivery.Sending)
    .onClick(() => {
      this.setDrawer(false);
      this.model.sendAttachment(this.getUIContext().getHostContext() as common.UIAbilityContext, action);
    })
  }

  @Builder
  attachments() {
    // Keep the panel mounted so closing and reversing mid-animation use the same clipping edge.
    Stack({ alignContent: Alignment.Top }) {
      Row({ space: 8 }) {
        this.attachment('发图', $r('sys.symbol.picture'), '#367DF0', AttachmentAction.Picture)
        this.attachment('视频', $r('sys.symbol.video'), '#8965DB', AttachmentAction.Video)
        this.attachment('拍照', $r('sys.symbol.camera'), '#169980', AttachmentAction.Camera)
        this.attachment('文件', $r('sys.symbol.folder'), '#D98A27', AttachmentAction.File)
      }.width('100%').height(96).padding(10).borderRadius(22)
      .backgroundBlurStyle(BlurStyle.BACKGROUND_REGULAR).backgroundColor($r('app.color.composer_surface'))
      .margin({ top: 8 }).opacity(this.drawerOpen ? 1 : 0)
      .translate({ y: this.drawerOpen ? 0 : -16 })
    }.width('100%').height(this.drawerOpen ? DRAWER_HEIGHT : 0).clip(true)
    .enabled(this.drawerOpen).accessibilityLevel(this.drawerOpen ? 'auto' : 'no-hide-descendants')
  }

  @Builder
  composerAction() {
    Stack() {
      if (this.model.preparing || this.model.store.delivery === Delivery.Sending) {
        LoadingProgress().width(22).height(22).accessibilityText(this.model.preparing ? '正在准备和上传附件' : '发送中')
      } else if (this.model.store.draft.trim().length > 0) {
        Button({ type: ButtonType.Circle }) {
          if (this.model.store.sendError && this.model.store.draft === this.model.store.outgoingText) {
            Text('重试').fontSize(12).fontColor(Color.White)
          } else {
            SymbolGlyph($r('sys.symbol.arrow_up')).fontSize(20).fontWeight(FontWeight.Bold).fontColor([Color.White])
          }
        }.width(36).height(36).padding(0).backgroundColor('#315ECF')
        .accessibilityText(this.model.store.delivery === Delivery.Sending ? '发送中' :
          this.model.store.sendError && this.model.store.draft === this.model.store.outgoingText ? '重试' : '发送')
        .enabled(!this.model.loading && !this.model.store.outgoingAttachment)
        .focusOnTouch(false)
        .onClick(() => { this.submit(); })
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.scale({ x: 0.65, y: 0.65 }))
          .combine(TransitionEffect.translate({ y: 5 })).animation({ duration: 180, curve: Curve.EaseOut }))
      } else {
        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.plus')).fontSize(22).fontWeight(FontWeight.Medium)
            .fontColor([$r('sys.color.ohos_id_color_text_primary')])
        }.width(36).height(36).padding(0).backgroundColor(Color.Transparent)
        .accessibilityText(this.drawerOpen ? '收起附件' : '展开附件')
        .enabled(!this.model.store.outgoingAttachment)
        .rotate({ angle: this.drawerOpen ? 45 : 0 })
        .focusOnTouch(false).onClick(() => { this.setDrawer(!this.drawerOpen); })
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.scale({ x: 0.7, y: 0.7 }))
          .combine(TransitionEffect.rotate({ z: 1, angle: 45 })).animation({ duration: 180, curve: Curve.EaseOut }))
      }
    }.width(36).height(36)
  }

  @Builder
  composer() {
    if (this.model.attachmentError) {
      Text(this.model.attachmentError).fontSize(13).fontColor($r('sys.color.ohos_id_color_warning')).padding(6)
        .onClick(() => { this.model.attachmentError = ''; })
    }
    if (this.model.store.sendError && this.model.store.outgoingAttachment) {
      Row() {
        Text(this.model.store.sendError + ' · ' + this.model.store.outgoingAttachment.name)
          .layoutWeight(1).fontSize(13).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
        Button('重试').buttonStyle(ButtonStyleMode.TEXTUAL).enabled(!this.model.loading)
          .onClick(() => { this.model.send(this.model.store.outgoingAttachment); })
        Button('放弃').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.model.store.confirm(); })
      }.padding({ left: 10 }).backgroundColor($r('app.color.profile_card')).borderRadius(12)
    } else if (this.model.store.sendError) {
      Text(this.model.store.draft === this.model.store.outgoingText ? this.model.store.sendError :
        '上一条：' + this.model.store.sendError + ' · ' + this.model.store.outgoingText)
        .copyOption(CopyOptions.LocalDevice).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
        .fontSize(13).fontColor($r('sys.color.ohos_id_color_warning'))
        .padding({ top: 4, bottom: 4, left: 12, right: 12 })
        .backgroundColor($r('app.color.profile_card')).borderRadius(12)
    }
    Stack() {
      Row({ space: 4 }) {
        TextArea({ text: this.model.store.draft, placeholder: '输入消息' })
          .layoutWeight(1).fontSize(15).lineHeight(22).maxLines(5)
          .padding({ left: 12, right: 4, top: 7, bottom: 7 }).backgroundColor(Color.Transparent)
          .onFocus(() => { this.setDrawer(false); })
          .onChange((text: string) => { this.setDrawer(false); this.editDraft(text); })
        this.composerAction()
      }.alignItems(VerticalAlign.Bottom).padding(4).borderRadius(22)
      .attributeModifier(this.material)
      .visualEffect(new hdsEffect.HdsEffectBuilder().pointLight({
        sourceType: this.glow > 0 ? hdsEffect.PointLightSourceType.SOFT : hdsEffect.PointLightSourceType.NONE,
        illuminatedType: hdsEffect.PointLightIlluminatedType.DEFAULT_FEATHERING_BORDER
      }).buildEffect())
      .overlay(this.touchLight(), { align: Alignment.Center })
      .onTouch((event: TouchEvent) => { this.touchComposer(event); })
    }.borderRadius(22).clip(true)
    .backgroundBlurStyle(BlurStyle.BACKGROUND_REGULAR)
    .backgroundColor($r('app.color.composer_surface'))
    .shadow({ radius: 9, color: '#24000000', offsetY: 2 })
    .margin({ top: 4 })
  }

  private titleOptions(): Record<string, Object> {
    const title: Record<string, Object> = { 'mainTitle': this.model.chat.name };
    const latest: Record<string, Object> = {
      'label': '回到最新消息', 'icon': $r('sys.symbol.arrow_down'), 'action': () => { this.bottom(true); }
    };
    const sync: Record<string, Object> = {
      'label': '同步消息', 'icon': $r('sys.symbol.arrow_clockwise'), 'action': () => { this.load(false); }
    };
    const detail: Record<string, Object> = {
      'label': '会话详情', 'icon': $r('sys.symbol.person'), 'action': () => {
        const chat = this.model.chat;
        this.onDetail({ id: chat.chatId, type: chat.chatType, name: chat.name, avatarUrl: chat.avatarUrl });
      }
    };
    const items: Record<string, Object>[] = [{ 'content': detail }, { 'content': latest }, { 'content': sync }];
    const menu: Record<string, Object> = { 'value': items, 'maxCount': 1 };
    const content: Record<string, Object> = { 'title': title, 'menu': menu };
    const material: Record<string, Object> = {
      'materialType': hdsMaterial.MaterialType.ADAPTIVE, 'materialLevel': hdsMaterial.MaterialLevel.ADAPTIVE
    };
    const scroll: Record<string, Object> = {
      'enableScrollEffect': true, 'scrollEffectType': ScrollEffectType.GRADIENT_BLUR
    };
    const style: Record<string, Object> = {
      'blurStrategy': BlurStrategy.ENABLE, 'systemMaterialEffect': material, 'scrollEffectOpts': scroll
    };
    return { 'avoidLayoutSafeArea': true, 'enableComponentSafeArea': false, 'content': content, 'style': style };
  }

  build() {
    HdsNavDestination() {
      Column() {
        if (this.model.error) {
          Row({ space: 6 }) {
            Text(this.model.error).layoutWeight(1).fontSize(13).fontColor($r('sys.color.ohos_id_color_warning'))
            Button('重试').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.load(this.retryEarlier); })
          }.width('100%').padding({ left: 16, right: 8, top: this.statusInset + 56 })
        }
        Stack({ alignContent: Alignment.Bottom }) {
          this.messageListView()
          if (!this.model.store.items.length) {
            Column() {
              if (this.model.loading) {
                LoadingProgress().width(28).height(28)
              } else if (!this.model.error) {
                Text('暂无消息').fontSize(14).opacity(0.6)
              }
            }.width('100%').height('100%').justifyContent(FlexAlign.Center)
            .onClick(() => { this.setDrawer(false); })
          }
          Column() {
            Column() {
              this.composer()
            }.width('100%').onAreaChange((_old: Area, area: Area) => {
              this.composerHeight = Number(area.height);
            })
            this.attachments()
          }.margin({ left: 12, right: 12, bottom: this.keyboardVisible ? 4 : this.bottomInset + 2 })
        }.width('100%').layoutWeight(1)
      }.width('100%').height(LayoutPolicy.matchParent)
      .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.TOP, LayoutSafeAreaEdge.BOTTOM])
    }
    .onBackPressed(() => {
      if (!this.drawerOpen) {
        return false;
      }
      this.setDrawer(false);
      return true;
    })
    .onShown(() => {
      this.visible = true;
      if (!this.awayFromEnd) {
        this.bottom();
      }
    })
    .onHidden(() => {
      this.visible = false;
      this.drawerOpen = false;
      this.entering.clear();
      this.touching = false;
      this.scrolling = false;
      this.glow = 0;
    })
    .titleBar(this.titleOptions())
    .bindToScrollable([this.scroller])
    .backgroundColor($r('app.color.start_window_background'))
  }
}
