import { VideoViewer } from './VideoViewer';
import { gradientTitle, titleAction } from '../components/GradientTitle';
import { ActionIcon } from '../components/ActionIcon';
import { Avatar } from '../components/Avatar';
import { ImageViewer } from './ImageViewer';
import type { ViewerPhoto } from './ImageViewer';
import { StickerPanel, STICKER_PANEL_HEIGHT } from '../components/StickerPanel';
import type { Sticker, StickerPack } from '../store/Stickers';
import { Motion } from '../components/Motion';
import { HdsNavDestination, hdsEffect } from '@kit.UIDesignKit';
import { curves, uiMaterial } from '@kit.ArkUI';
import { deviceInfo } from '@kit.BasicServicesKit';
import type { ChatMessage, ChatSearchItem, Conversation } from 'yhclient';
import { PlusButton } from '../components/PlusButton';
import { MessageRow } from '../components/MessageRow';
import { MentionChip } from '../components/MentionChip';
import { updateMentions } from '../store/Mentions';
import type { DraftMention, Mention } from '../store/Mentions';
import { HISTORY_PAGE_SIZE } from '../sync/ChatSync';
import { ChatViewModel } from '../viewmodel/ChatViewModel';
import type { DetailTarget } from '../viewmodel/DetailViewModel';
import { common } from '@kit.AbilityKit';
import { AttachmentAction } from '../storage/AttachmentPicker';
import { Delivery, messageKey } from '../store/MessageStore';
import { notifications } from '../notification/NotificationService';

const DRAWER_HEIGHT: number = 104;

class ComposerMaterial implements AttributeModifier<ColumnAttribute> {
  applyNormalAttribute(column: ColumnAttribute): void {
    if (deviceInfo.apiAvailable('26.0.0')) {
      column.systemMaterial(new uiMaterial.ImmersiveMaterial({
        style: uiMaterial.ImmersiveStyle.REGULAR, interactive: true, applyShadow: true, colorInvert: true
      }));
    }
  }
}

@ComponentV2
export struct ChatPage {
  @Require @Param model: ChatViewModel;
  @Local preview: boolean = false;
  @Local videoUrl: string = '';
  private videoPoster: string = '';
  private forwardVideo?: ChatMessage;
  @Local previewKey: string = '';
  @Local stickerGallery?: ViewerPhoto[];
  @Event onDetail: (target: DetailTarget) => void = () => {};
  @Local awayFromEnd: boolean = false;
  private scroller: ListScroller = new ListScroller();
  private composerController: TextAreaController = new TextAreaController();
  private mentionScroller: Scroller = new Scroller();
  private active: boolean = false;
  private retryEarlier: boolean = false;

  private arrivalTimer: number = -1;
  private autoFollow: boolean = false;
  private followSmooth: boolean = false;
  private initialPosition: boolean = true;
  private initialTail: string = '';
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
  @Local stickersOpen: boolean = false;
  @Local chatHeight: number = 760;
  @Computed
  get stickerHeight(): number {
    return Math.max(150, Math.min(STICKER_PANEL_HEIGHT,
      this.chatHeight - this.statusInset - this.bottomInset - 164));
  }
  @Computed
  get stickerInset(): number {
    return this.stickersOpen ? this.stickerHeight : 0;
  }

  @Local composerHeight: number = 48;

  @Computed
  get composerInset(): number {
    return this.composerHeight + (this.drawerOpen ? DRAWER_HEIGHT : 0) + (this.keyboardVisible ? 4 : this.bottomInset + 2);
  }
  private readTimer: number = -1;
  private touching: boolean = false;
  private scrolling: boolean = false;
  private firstVisible: number = -1;
  private pendingFocus: string = '';
  private locating: boolean = false;
  private focusTimer: number = -1;

  aboutToAppear(): void {
    this.active = true;
    notifications.setActiveChat(this.model.chat.chatType, this.model.chat.chatId);
    this.applyFocusRequest();
    // Local sends always return to the latest message; live inserts only follow while already at the bottom.
    this.model.store.onLocalSend = () => {
      if (this.visible && !this.preview) {
        this.bottom(true);
      }
    };
    this.model.store.onRecall = (apply: () => void) => {
      if (this.visible && !this.preview) {
        Motion.change(this.getUIContext(), apply);
      } else {
        apply();
      }
    };
    this.model.store.onLive = (appended: boolean) => {
      this.hasNew = true;
      if (this.canFollow()) {
        if (appended) {
          this.scheduleFollow(true);
        } else if (!this.autoFollow || !this.scrolling) {
          this.scheduleFollow(false);
        }
      }
    };
    this.load(false);
  }

  aboutToDisappear(): void {
    this.pendingFocus = '';
    this.focusId = '';
    this.initialPosition = true;
    this.firstVisible = -1;
    this.awayFromEnd = false;
    this.hasNew = false;
    this.model.clearPosition();
    notifications.clearActiveChat(this.model.chat.chatType, this.model.chat.chatId);
    this.model.store.onLive = undefined;
    this.model.store.onLocalSend = undefined;
    this.model.store.onRecall = undefined;
    clearTimeout(this.arrivalTimer);
    this.arrivalTimer = -1;
    clearTimeout(this.focusTimer);
    this.focusTimer = -1;
    this.locating = false;
    this.autoFollow = false;
    this.followSmooth = false;
    this.active = false;
    clearTimeout(this.readTimer);
  }

  @Monitor('model.focusTick')
  onFocusTick(): void {
    if (this.visible && this.active) {
      this.applyFocusRequest();
    }
  }

  @Monitor('model.loading')
  onLoadingChanged(): void {
    if (this.active && !this.model.loading) {
      this.positionInitial();
    }
  }

  private applyFocusRequest(): void {
    const msgId = this.model.takeFocus();
    if (!msgId) {
      return;
    }
    clearTimeout(this.focusTimer);
    this.pendingFocus = msgId;
    this.focusId = msgId;
    if (this.visible && this.mounted && !this.model.loading) {
      this.locatePending();
    }
  }

  private showVideo(url: string, poster: string, item: ChatMessage, canForward: boolean): void {
    this.getUIContext().getFocusController().clearFocus();
    this.setDrawer(false);
    this.previewKey = messageKey(item);
    this.videoPoster = poster;
    this.forwardVideo = canForward ? item : undefined;
    Motion.expand(this.getUIContext(), () => {
      this.videoUrl = url;
      this.preview = true;
    });
  }

  private showImage(key: string, pack?: StickerPack): void {
    if (this.preview) {
      return;
    }
    this.getUIContext().getFocusController().clearFocus();
    this.previewKey = key;
    this.stickerGallery = pack?.items.map((item: Sticker): ViewerPhoto => {
      return { key: item.previewKey, imageUrl: item.imageUrl, sticker: item };
    });
    if (!pack) {
      this.setDrawer(false);
    }
    Motion.expand(this.getUIContext(), () => { this.preview = true; });
  }

  private closePreview(): void {
    Motion.expand(this.getUIContext(), () => {
      this.preview = false;
      this.videoUrl = '';
    });
    this.forwardVideo = undefined;
    if (this.mounted && this.visible) {
      this.updatePosition();
    }
  }


  private following(): boolean {
    return !this.panel && !this.preview && !this.touching && !this.scrolling && !this.awayFromEnd;
  }

  private canFollow(): boolean {
    return this.active && this.visible && this.mounted && !this.pendingFocus && !this.panel && !this.preview &&
      !this.touching && !this.awayFromEnd && (this.autoFollow || !this.scrolling);
  }

  private scheduleFollow(smooth: boolean): void {
    // Let Repeat apply the data change before targeting the new last row.
    this.autoFollow = true;
    if (smooth) {
      this.followSmooth = true;
    }
    if (this.arrivalTimer < 0) {
      this.arrivalTimer = setTimeout(() => { this.flushFollow(); }, 32);
    }
  }

  private flushFollow(): void {
    this.arrivalTimer = -1;
    if (!this.autoFollow) {
      return;
    }
    if (!this.active || !this.visible || !this.mounted || this.panel || this.preview ||
      this.touching || this.awayFromEnd || !this.model.store.items.length) {
      this.autoFollow = false;
      this.followSmooth = false;
      this.updatePosition();
      return;
    }
    const smooth = this.followSmooth;
    this.followSmooth = false;
    this.scroller.scrollToIndex(this.model.store.items.length - 1, smooth, ScrollAlign.END);
    if (!smooth) {
      // Streaming growth pins the bottom without replaying a new-message animation.
      this.autoFollow = false;
      this.reachedEnd();
    } else if (this.scroller.isAtEnd()) {
      // A short thread may not scroll at all, so no scroll callback would settle it.
      this.autoFollow = false;
      this.reachedEnd();
    }
  }

  private updatePosition(): void {
    if (!this.mounted || !this.visible || this.panel || this.preview) {
      return;
    }
    if (!this.scroller.isAtEnd()) {
      if (!this.autoFollow) {
        this.awayFromEnd = true;
      }
    } else if (!this.touching && !this.scrolling) {
      this.autoFollow = false;
      this.followSmooth = false;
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
      if (smooth) {
        this.autoFollow = true;
        this.followSmooth = true;
        this.scroller.scrollToIndex(this.model.store.items.length - 1, true, ScrollAlign.END);
      } else {
        this.autoFollow = false;
        this.followSmooth = false;
        this.scroller.scrollToIndex(this.model.store.items.length - 1, false, ScrollAlign.END);
        this.reachedEnd();
      }
    }
  }

  private async load(earlier: boolean): Promise<void> {
    if (this.model.loading || !this.active) {
      return;
    }
    this.retryEarlier = earlier;
    if (await this.model.load(earlier) && !earlier) {
      if (this.pendingFocus) {
        this.locatePending();
      } else {
        this.positionInitial();
      }
    }
  }

  private prepareList(): void {
    const items = this.model.store.items;
    this.initialTail = items.length ? messageKey(items[items.length - 1]) : '';
    // A cached notification target overrides the default end anchor before first layout.
    if (this.pendingFocus) {
      const index = this.model.store.indexOfId(this.pendingFocus);
      if (index >= 0) {
        this.scroller.scrollToIndex(index, false, ScrollAlign.CENTER);
      }
    }
  }

  private positionInitial(): void {
    if (this.initialPosition && this.visible && this.mounted && !this.model.loading && !this.model.error) {
      this.initialPosition = false;
      if (this.pendingFocus) {
        this.locatePending();
        return;
      }
      const items = this.model.store.items;
      if (items.length && messageKey(items[items.length - 1]) !== this.initialTail) {
        // The first pull supplied new rows after the list was attached.
        this.bottom();
      } else {
        this.updatePosition();
      }
    }
  }

  private async locatePending(): Promise<void> {
    const target = this.pendingFocus;
    if (!target || this.locating || this.model.loading || !this.active || !this.visible || !this.mounted) {
      return;
    }
    this.locating = true;
    let index = this.model.store.indexOfId(target);
    if (index < 0) {
      const hit = await this.model.locate(target);
      if (this.active && hit) {
        index = this.model.store.indexOfId(target);
      }
    }
    if (!this.active || this.pendingFocus !== target) {
      this.locating = false;
      if (this.active && this.pendingFocus) {
        this.locatePending();
      }
      return;
    }
    if (index >= 0) {
      this.pendingFocus = '';
      this.locating = false;
      this.focusId = target;
      this.initialPosition = false;
      this.autoFollow = false;
      this.followSmooth = false;
      this.awayFromEnd = true;
      this.hasNew = false;
      clearTimeout(this.focusTimer);
      // Wait for Repeat to mount the scrolled window before targeting the row.
      this.focusTimer = setTimeout(() => {
        this.focusTimer = -1;
        if (!this.active || !this.visible || !this.mounted) {
          return;
        }
        const at = this.model.store.indexOfId(target);
        if (at >= 0) {
          this.scroller.scrollToIndex(at, false, ScrollAlign.CENTER);
        }
      }, 32);
      return;
    }
    this.locating = false;
    this.pendingFocus = '';
    // Very old messages outside the loaded window: show the focused context view instead.
    const ok = await this.model.perform('locate', target);
    if (this.active && ok && this.model.contextRows.length > 0) {
      this.mode = 'search';
      this.panel = true;
    }
  }

  private async submit(): Promise<void> {
    this.retryEarlier = false;
    await this.model.send();
  }

  private timeBreak(index: number): boolean {
    const items = this.model.store.items;
    return index <= 0 || (index < items.length && items[index].sendTime - items[index - 1].sendTime >= 300000);
  }

  @Builder
  messageCell(row: RepeatItem<ChatMessage>) {
    ListItem() {
      MessageRow({ item: row.item, model: this.model, selfId: this.model.selfId, groupChat: this.model.chat.chatType === 2,
        onMention: (target: Mention) => { this.mentionMenu(target); },
        peerAvatar: this.model.chat.avatarUrl,
        onAction: (action: string, item: ChatMessage) => { this.messageAction(action, item); },
        pending: this.model.store.pendingMessage?.row.msgId === row.item.msgId ? this.model.store.pendingMessage : undefined,
        failed: !!this.model.store.sendError && row.item.msgId === this.model.store.outgoingId,
        onVideo: (url: string, poster: string, item: ChatMessage, canForward: boolean) => {
          this.showVideo(url, poster, item, canForward);
        },
        showTime: this.timeBreak(row.index), onImage: (item: ChatMessage) => { this.showImage(messageKey(item)); },
        onSender: (item: ChatMessage) => {
          this.onDetail({ id: item.senderId, type: item.senderType, name: item.nickname, avatarUrl: item.avatarUrl });
        } })
    }
    .backgroundColor(this.focusId && row.item.msgId === this.focusId ? $r('app.color.accent_soft') : Color.Transparent)
    .transition(TransitionEffect.asymmetric(
      TransitionEffect.scale({ x: 0.94, y: 0.94, centerX: '50%', centerY: '100%' })
        .combine(TransitionEffect.translate({ y: 5 })).combine(TransitionEffect.opacity(0.65))
        .animation({ curve: curves.springMotion(0.32, 0.86) }),
      TransitionEffect.IDENTITY))
  }

  @Builder
  messageListView() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      List({ scroller: this.scroller }) {
        Repeat<ChatMessage>(this.model.store.items)
          .each((row: RepeatItem<ChatMessage>) => { this.messageCell(row); })
          .templateId((item: ChatMessage): string => item.contentType === 2 || item.contentType === 7 ? 'image' : 'message')
          .template('message', (row: RepeatItem<ChatMessage>) => { this.messageCell(row); }, { cachedCount: 8 })
          .template('image', (row: RepeatItem<ChatMessage>) => { this.messageCell(row); }, { cachedCount: 4 })
          .key((item: ChatMessage) => messageKey(item))
          .virtualScroll()
      }.width('100%').height('100%').cachedCount(4).stackFromEnd(true).maintainVisibleContentPosition(true)
      .contentEndOffset(this.composerInset + 4)
      .contentStartOffset(this.stickerInset + (this.model.error ? 4 : this.statusInset + 56))
      .onAttach(() => { this.prepareList(); })
      .onAppear(() => { this.mounted = true; this.positionInitial(); })
      .onDisAppear(() => { this.mounted = false; })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.initialPosition = false;
          this.touching = true;
          this.autoFollow = false;
          this.followSmooth = false;
          clearTimeout(this.arrivalTimer);
          this.arrivalTimer = -1;
          this.setDrawer(false);
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.touching = false;
          this.updatePosition();
        }
      })
      .onScrollStart(() => { this.scrolling = true; })
      .onScrollStop(() => {
        this.scrolling = false;
        if (this.autoFollow && !this.scroller.isAtEnd()) {
          this.autoFollow = false;
          this.followSmooth = false;
        }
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
            Row().width(10).height(10).borderRadius(5).backgroundColor($r('app.color.accent_solid')).margin(2).hitTestBehavior(HitTestMode.None)
              .transition(TransitionEffect.scale({ x: 0.4, y: 0.4 }).animation({ duration: 160 }))
          }
        }.margin({ right: 14, bottom: this.composerInset + 10 })
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 10 }))
          .combine(TransitionEffect.scale({ x: 0.85, y: 0.85 })).animation({ duration: 180, curve: Curve.EaseOut }))
      }
    }.width('100%').height('100%')
    // Move the visible rows and jump button together, without changing the scroll anchor.
    .translate({ y: -this.stickerInset })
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

  private async mentionMenu(target: Mention): Promise<void> {
    const model = this.model;
    const ui = this.getUIContext();
    let index: number;
    try {
      const choice = await ui.getPromptAction().showActionMenu({ title: '@' + target.name, buttons: [
        { text: '@Ta', color: $r('app.color.accent_solid') },
        { text: '进入会话详情', color: $r('sys.color.ohos_id_color_text_primary') }
      ] });
      index = choice.index;
    } catch (_) {
      return;
    }
    if (!this.visible || model !== this.model) {
      return;
    }
    if (index === 1) {
      this.onDetail({ id: target.id, type: target.type, name: target.name, avatarUrl: target.avatarUrl });
    } else if (index === 0) {
      const store = model.store;
      const prefix = store.draft && !/\s$/.test(store.draft) ? store.draft + ' ' : store.draft;
      this.editDraft(prefix + '@' + target.name + ' ');
      store.draftMentions.push({ key: store.nextMentionKey(), offset: prefix.length, target: target });
      model.mentions.remember(target);
      this.setDrawer(false);
      ui.getFocusController().requestFocus('chat-composer-' + model.chat.chatId);
      this.composerController.caretPosition(store.draft.length);
    }
  }

  private removeMention(key: number): void {
    const store = this.model.store;
    const mark = store.draftMentions.find(item => item.key === key);
    if (!mark || !store.draft.startsWith('@' + mark.target.name, mark.offset)) {
      return;
    }
    // Remove this occurrence by range, even when two adjacent mentions have identical text.
    let start = mark.offset;
    let end = start + 1 + mark.target.name.length;
    if (store.draft[end] === ' ') {
      end++;
    }
    if (end === store.draft.length && start > 0 && store.draft[start - 1] === ' ') {
      start--;
    }
    const caret = this.composerController.getCaretOffset().index;
    const marks: DraftMention[] = [];
    for (const other of store.draftMentions) {
      if (other.key !== key) {
        marks.push({ key: other.key, target: other.target,
          offset: other.offset >= end ? other.offset - (end - start) : other.offset });
      }
    }
    this.editDraft(store.draft.slice(0, start) + store.draft.slice(end), marks);
    this.composerController.caretPosition(caret <= start ? caret : Math.max(start, caret - (end - start)));
  }

  private editDraft(text: string, marks?: DraftMention[]): void {
    const store = this.model.store;
    store.draftMentions = marks ?? updateMentions(store.draft, text, store.draftMentions);
    store.draft = text;
    if (store.delivery !== Delivery.Sending && !store.sendError && text !== store.outgoingText) {
      store.delivery = Delivery.Pending;
    }
  }

  private setDrawer(open: boolean, stickers: boolean = false): void {
    if (this.drawerOpen === open && this.stickersOpen === stickers) {
      return;
    }
    if (open || stickers) {
      this.getUIContext().getFocusController().clearFocus();
    }
    if (stickers) {
      this.model.loadStickers();
    }
    const follow = this.drawerOpen !== open && this.following();
    this.getUIContext().animateTo({ duration: open || stickers ? 300 : 230, curve: Curve.EaseInOut }, () => {
      this.drawerOpen = open;
      this.stickersOpen = stickers;
    });
    if (follow && this.model.store.items.length) {
      this.scheduleFollow(false);
    }
  }

  @Builder
  attachment(label: string, icon: Resource, tint: Resource, action: AttachmentAction) {
    Button({ type: ButtonType.Normal }) {
      Column({ space: 6 }) {
        SymbolGlyph(icon).fontSize(25).fontColor([tint])
        Text(label).fontSize(Motion.caption).fontColor($r('sys.color.ohos_id_color_text_primary'))
      }
    }.height(76).layoutWeight(1).padding(0).borderRadius(Motion.card)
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
        this.attachment('发图', $r('sys.symbol.picture'), $r('app.color.attachment_photo'), AttachmentAction.Picture)
        this.attachment('视频', $r('sys.symbol.video'), $r('app.color.attachment_video'), AttachmentAction.Video)
        this.attachment('拍照', $r('sys.symbol.camera'), $r('app.color.attachment_camera'), AttachmentAction.Camera)
        this.attachment('文件', $r('sys.symbol.folder'), $r('app.color.attachment_file'), AttachmentAction.File)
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
      if (this.model.store.draft.trim().length > 0) {
        Button({ type: ButtonType.Circle }) {
          if (this.model.store.sendError && this.model.store.draft === this.model.store.outgoingText) {
            Text('重试').fontSize(12).fontColor(Color.White)
          } else {
            SymbolGlyph($r('sys.symbol.arrow_up')).fontSize(20).fontWeight(FontWeight.Bold).fontColor([Color.White])
          }
        }.width(36).height(36).padding(0).backgroundColor($r('app.color.accent_solid'))
        .accessibilityText(this.model.store.sendError && this.model.store.draft === this.model.store.outgoingText ? '重试' : '发送')
        .enabled(!this.model.loading && !this.model.preparing && this.model.store.delivery !== Delivery.Sending &&
          !this.model.store.outgoingAttachment)
        .focusOnTouch(false)
        .onClick(() => { this.submit(); })
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.scale({ x: 0.65, y: 0.65 }))
          .combine(TransitionEffect.translate({ y: 5 })).animation({ duration: 180, curve: Curve.EaseOut }))
      } else {
        PlusButton({ label: this.drawerOpen ? '收起附件' : '展开附件', expanded: this.drawerOpen })
        .enabled(!this.model.store.outgoingAttachment)
        .onClick(() => { this.setDrawer(!this.drawerOpen); })
        .transition(TransitionEffect.OPACITY.combine(TransitionEffect.scale({ x: 0.7, y: 0.7 }))
          .combine(TransitionEffect.rotate({ z: 1, angle: 45 })).animation({ duration: 180, curve: Curve.EaseOut }))
      }
    }.width(36).height(36)
  }

  @Builder
  composer() {
    if (this.model.attachmentError) {
      Text(this.model.attachmentError).fontSize(Motion.caption).fontColor($r('sys.color.ohos_id_color_warning')).padding(6)
        .onClick(() => { this.model.attachmentError = ''; })
    }
    if (this.model.store.sendError && this.model.store.outgoingAttachment) {
      Row() {
        Text(this.model.store.sendError + (this.model.store.outgoingAttachment.name ?
          ' · ' + this.model.store.outgoingAttachment.name : ''))
          .layoutWeight(1).fontSize(Motion.caption).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
        ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重试' }).enabled(!this.model.loading)
          .onClick(() => { this.model.send(this.model.store.outgoingAttachment); })
        ActionIcon({ icon: $r('sys.symbol.xmark'), label: '放弃' }).onClick(() => { this.model.store.confirm(); })
      }.padding({ left: 10 }).backgroundColor($r('app.color.profile_card')).borderRadius(12)
    } else if (this.model.store.sendError) {
      Text(this.model.store.draft === this.model.store.outgoingText ? this.model.store.sendError :
        '上一条：' + this.model.store.sendError + ' · ' + this.model.store.outgoingText)
        .copyOption(CopyOptions.LocalDevice).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
        .fontSize(Motion.caption).fontColor($r('sys.color.ohos_id_color_warning'))
        .padding({ top: 4, bottom: 4, left: 12, right: 12 })
        .backgroundColor($r('app.color.profile_card')).borderRadius(12)
    }
    Stack() {
      Column() {
        Scroll(this.mentionScroller) {
          Row({ space: 6 }) {
            ForEach(this.model.store.draftMentions, (mark: DraftMention) => {
              MentionChip({ target: mark.target, onRemove: () => { this.removeMention(mark.key); } })
                .transition(Motion.reveal())
            }, (mark: DraftMention) => mark.key.toString())
          }.padding({ left: 6, right: 6 })
          .onAreaChange((before: Area, after: Area) => {
            if (Number(after.width) > Number(before.width)) {
              this.mentionScroller.scrollEdge(Edge.End);
            }
          })
        }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off)
        .align(Alignment.Start).width('100%').clip(true)
        .height(this.model.store.draftMentions.length ? 40 : 0)
        .opacity(this.model.store.draftMentions.length ? 1 : 0)
        .animation({ duration: 220, curve: Curve.EaseOut })
        Row({ space: 4 }) {
          TextArea({ text: this.model.store.draft, placeholder: '输入消息', controller: this.composerController })
            .id('chat-composer-' + this.model.chat.chatId)
            .layoutWeight(1).fontSize(Motion.body).lineHeight(22).maxLines(5)
            .padding({ left: 12, right: 4, top: 7, bottom: 7 }).backgroundColor(Color.Transparent)
            .onFocus(() => { this.setDrawer(false); })
            .onChange((text: string) => { this.setDrawer(false); this.editDraft(text); })
          Button({ type: ButtonType.Circle }) {
            SymbolGlyph(this.stickersOpen ? $r('sys.symbol.face_smiling_fill') : $r('sys.symbol.face_smiling'))
              .fontSize(22).fontWeight(FontWeight.Medium)
              .fontColor([this.stickersOpen ? $r('app.color.accent_solid') : $r('sys.color.ohos_id_color_text_primary')])
          }.width(36).height(36).padding(0).backgroundColor(Color.Transparent).focusOnTouch(false)
          .accessibilityText(this.stickersOpen ? '收起表情包' : '展开表情包')
          .onClick(() => { this.setDrawer(false, !this.stickersOpen); })
          this.composerAction()
        }.alignItems(VerticalAlign.Bottom).width('100%')
        Stack({ alignContent: Alignment.Top }) {
          if (this.stickersOpen) {
            StickerPanel({ model: this.model, onPreview: (pack: StickerPack, item: Sticker) => {
              this.showImage(item.previewKey, pack);
            } }).width('100%').height(this.stickerHeight).transition(TransitionEffect.OPACITY)
          }
        }.width('100%').height(this.stickerInset).clip(true)
      }.width('100%').padding(4).borderRadius(22)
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

  @Local panel: boolean = false;
  @Local mode: string = '';
  @Local input: string = '';
  @Local focusId: string = '';
  private chosen?: ChatMessage;

  private showPanel(mode: string, item?: ChatMessage): void {
    if (this.model.working) {
      return;
    }
    this.getUIContext().getFocusController().clearFocus();
    this.setDrawer(false);
    this.mode = mode;
    this.chosen = item;
    this.input = mode === 'edit' ? item?.text ?? '' : '';
    this.model.actionMessage = '';
    this.model.matches = [];
    this.model.contextRows = [];
    this.panel = true;
    if (mode === 'forward') {
      this.model.targets = [];
      this.model.perform('targets');
    }
  }

  private async applyAction(action: string, item?: ChatMessage, target?: Conversation): Promise<void> {
    const model = this.model;
    const ok = await model.perform(action, this.input, item, target);
    if (this.active && model === this.model) {
      if (ok) {
        this.panel = false;
      }
      if (action === 'recall' || action === 'forward') {
        this.getUIContext().getPromptAction().showToast({ message: ok ?
          (action === 'recall' ? '已撤回' : '已转发') : model.actionMessage || '操作失败' });
      }
    }
  }

  private locate(hit: ChatSearchItem): void {
    const index = this.model.store.indexOfId(hit.id);
    this.focusId = hit.id;
    if (index >= 0) {
      this.panel = false;
      this.awayFromEnd = true;
      this.scroller.scrollToIndex(index, true, ScrollAlign.CENTER);
    } else {
      // Keep disjoint search windows out of the continuous history cursor.
      this.model.perform('locate', hit.id);
    }
  }

  private messageAction(action: string, item: ChatMessage): void {
    if (action === 'reply') {
      Motion.change(this.getUIContext(), () => { this.model.store.replyTo = item; });
      this.setDrawer(false);
    } else if (action === 'recall') {
      this.getUIContext().showAlertDialog({ message: '撤回这条消息？',
        primaryButton: { value: '取消', action: () => {} },
        secondaryButton: { value: '撤回', action: () => { this.applyAction('recall', item); } } });
    } else {
      this.showPanel(action, item);
    }
  }

  @Builder
  actionPanel() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        ActionIcon({ icon: $r('sys.symbol.arrow_left'), label: '返回' }).onClick(() => { this.closeAction(); })
        Text(this.model.contextRows.length ? '消息上下文' : this.mode === 'edit' ? '编辑消息' :
          this.mode === 'forward' ? '转发到最近会话' : '查找聊天记录').fontSize(19).fontWeight(FontWeight.Medium).layoutWeight(1)
      }.width('100%')
      if (this.mode === 'edit') {
        TextArea({ text: this.input }).height(140).onChange((s: string) => { this.input = s; })
        ActionIcon({ icon: $r('sys.symbol.checkmark'), label: '保存' }).enabled(!!this.input.trim() && !this.model.working).onClick(() => { this.applyAction('edit', this.chosen); })
      } else if (this.mode === 'search') {
        Search({ value: this.input, placeholder: '输入关键词' }).searchButton('搜索')
          .onChange((s: string) => { this.input = s; })
          .onSubmit(() => { if (this.input.trim()) { this.model.perform('search', this.input); } })
      }
      if (this.model.actionMessage) {
        Text(this.model.actionMessage).fontSize(14).opacity(0.7)
      }
      if (this.model.working) {
        LoadingProgress().width(24).height(24)
      }
      List({ space: 8 }) {
        if (this.mode === 'forward') {
          ForEach(this.model.targets, (chat: Conversation) => {
            ListItem() {
              Row({ space: 10 }) {
                Avatar({ name: chat.name, url: chat.avatarUrl })
                Text(chat.name).layoutWeight(1)
              }.width('100%').padding(12)
            }.onClick(() => {
              this.getUIContext().showAlertDialog({ message: '转发给 ' + chat.name + '？',
                primaryButton: { value: '取消', action: () => {} },
                secondaryButton: { value: '发送', action: () => { this.applyAction('forward', this.chosen, chat); } } });
            })
          })
        } else if (this.model.contextRows.length) {
          ForEach(this.model.contextRows, (row: ChatMessage) => {
            ListItem() {
              Row({ space: 10 }) {
                Avatar({ name: row.nickname, url: row.avatarUrl, avatarSize: 32 })
                Text(row.nickname + '：' + (row.recalled ? '消息已撤回' : row.text)).layoutWeight(1)
              }.padding(12).width('100%')
              .backgroundColor(row.msgId === this.focusId ? $r('app.color.accent_soft') : Color.Transparent).borderRadius(12)
            }
          })
        } else {
          ForEach(this.model.matches, (hit: ChatSearchItem) => {
            ListItem() {
              Row({ space: 10 }) {
                Avatar({ name: hit.name, url: hit.avatarUrl, avatarSize: 32 })
                Column({ space: 6 }) {
                  Text(hit.name + ' · ' + hit.timeText).fontSize(12).opacity(0.65)
                  Text(hit.content).maxLines(3)
                }.alignItems(HorizontalAlign.Start).layoutWeight(1)
              }.width('100%').padding(10)
            }.onClick(() => { this.locate(hit); })
          })
        }
      }.layoutWeight(1).width('100%').enabled(!this.model.working)
    }.height('100%').width('100%').padding({ left: 16, right: 16, top: this.statusInset, bottom: this.bottomInset + 8 })
    .backgroundColor($r('app.color.start_window_background'))
  }

  private closeAction(): void {
    if (this.model.contextRows.length) {
      this.model.contextRows = [];
    } else {
      this.panel = false;
    }
  }

  build() {
    HdsNavDestination() {
      Stack() {
        Column() {
          if (this.model.error) {
            Row({ space: 6 }) {
              Text(this.model.error).layoutWeight(1).fontSize(Motion.caption).fontColor($r('sys.color.ohos_id_color_warning'))
              ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重试' }).onClick(() => { this.load(this.retryEarlier); })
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
                if (this.model.store.replyTo) {
                  Row() {
                    Text(this.model.store.replyTo.nickname + '：' + this.model.store.replyTo.text)
                      .layoutWeight(1).maxLines(1).fontSize(14).textOverflow({ overflow: TextOverflow.Ellipsis })
                    ActionIcon({ icon: $r('sys.symbol.xmark'), label: '取消引用' }).onClick(() => { Motion.change(this.getUIContext(), () => { this.model.store.replyTo = undefined; }); })
                  }.padding({ left: 14 }).backgroundColor($r('app.color.profile_card')).borderRadius(16)
                  .transition(Motion.reveal())
                }
                this.composer()
              }.width('100%').onAreaChange((_old: Area, area: Area) => {
                // The panel already lifts the list during the drawer animation.
                this.composerHeight = Number(area.height) - this.stickerInset;
              })
              this.attachments()
            }.margin({ left: 12, right: 12, bottom: this.keyboardVisible ? 4 : this.bottomInset + 2 })
          }.width('100%').layoutWeight(1)
        }.width('100%').height(LayoutPolicy.matchParent)
        if (this.videoUrl) {
          VideoViewer({ url: this.videoUrl, videoKey: this.previewKey, poster: this.videoPoster,
            canForward: !!this.forwardVideo, onClose: () => { this.closePreview(); },
            onForward: () => {
              const item = this.forwardVideo;
              if (item && !this.model.working) {
                this.closePreview();
                this.showPanel('forward', item);
              }
            } })
        } else if (this.preview) {
          ImageViewer({ store: this.model.store, initialKey: this.previewKey, gallery: this.stickerGallery,
            canSend: this.model.canSendSticker, onSend: (item: Sticker) => {
              if (this.preview && this.visible && this.model.canSendSticker) {
                this.closePreview();
                this.model.send(item);
              }
            },
            onClose: () => { this.closePreview(); } })
        }
      }.width('100%').height(LayoutPolicy.matchParent)
      .onAreaChange((_before: Area, area: Area) => { this.chatHeight = Number(area.height); })
      .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.TOP, LayoutSafeAreaEdge.BOTTOM])
    }
    .hideTitleBar(this.preview)
    .bindContentCover($$this.panel, this.actionPanel(), {
      onWillDismiss: (dismiss) => {
        if (this.model.contextRows.length) {
          this.model.contextRows = [];
        } else {
          dismiss.dismiss();
        }
      },
      onDisappear: () => { this.updatePosition(); }
    })
    .onBackPressed(() => {
      if (this.preview) {
        this.closePreview();
        return true;
      }
      if (!this.drawerOpen && !this.stickersOpen) {
        return false;
      }
      this.setDrawer(false);
      return true;
    })
    .onShown(() => {
      this.visible = true;
      notifications.setActiveChat(this.model.chat.chatType, this.model.chat.chatId);
      this.applyFocusRequest();
      if (this.pendingFocus && !this.model.loading && this.model.store.items.length) {
        this.initialPosition = false;
        this.locatePending();
      } else {
        this.positionInitial();
      }
      this.updatePosition();
    })
    .onHidden(() => {
      this.visible = false;
      if (this.videoUrl) { this.closePreview(); }
      notifications.clearActiveChat(this.model.chat.chatType, this.model.chat.chatId);
      this.drawerOpen = false;
      this.stickersOpen = false;
      this.touching = false;
      this.scrolling = false;
      this.autoFollow = false;
      this.followSmooth = false;
      clearTimeout(this.arrivalTimer);
      this.arrivalTimer = -1;
      clearTimeout(this.focusTimer);
      this.focusTimer = -1;
      this.glow = 0;
    })
    .titleBar(gradientTitle(this.model.chat.name, [
      titleAction('会话详情', $r('sys.symbol.person'), () => {
        const chat = this.model.chat;
        this.onDetail({ id: chat.chatId, type: chat.chatType, name: chat.name, avatarUrl: chat.avatarUrl });
      }),
      titleAction('查找聊天记录', $r('sys.symbol.magnifyingglass'), () => { this.showPanel('search'); }),
      titleAction('回到最新消息', $r('sys.symbol.arrow_down'), () => { this.bottom(true); }),
      titleAction('同步消息', $r('sys.symbol.arrow_clockwise'), () => { this.load(false); })
    ], 1, true))
    .bindToScrollable([this.scroller])
    .backgroundColor($r('app.color.start_window_background'))
  }
}
