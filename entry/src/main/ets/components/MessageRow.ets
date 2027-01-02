import { HostConfig } from 'yhclient';
import { videoTime } from '../pages/VideoViewer';
import { common } from '@kit.AbilityKit';
import { markdownRuns } from '../markdown/Bubble';
import type { MarkdownRun } from '../markdown/Bubble';
import { Motion } from './Motion';
import type { ChatMessage } from 'yhclient';
import type { Mention, MessagePart } from '../store/Mentions';
import type { ChatViewModel } from '../viewmodel/ChatViewModel';
import { PendingMessage, messageKey } from '../store/MessageStore';
import { UploadPreview } from './UploadPreview';
import { Avatar } from './Avatar';
import { ChatImage } from './ChatImage';
import { FileCard } from './FileCard';
import { fileTransfer, parseFileInfo } from '../store/FileTransfer';
import type { FileInfo, FileTransferTask } from '../store/FileTransfer';

interface MessageAction {
  key: string;
  label: string;
}

class QuoteParts {
  author: string = '';
  text: string = '';

  constructor(raw: string) {
    const value = raw.trim();
    const ascii = value.indexOf(': ');
    const wide = value.indexOf('：');
    let at = -1;
    let sep = 0;
    if (ascii > 0 && (wide < 0 || ascii < wide)) {
      at = ascii;
      sep = 2;
    } else if (wide > 0) {
      at = wide;
      sep = 1;
    }
    const tail = at > 0 ? value.slice(at + sep).trim() : '';
    if (at > 0 && at <= 24 && tail && !tail.startsWith('//')) {
      this.author = value.slice(0, at).trim();
      this.text = tail;
    } else {
      this.text = value;
    }
  }
}

@ComponentV2
export struct MessageRow {
  @Require @Param item: ChatMessage;
  @Require @Param model: ChatViewModel;
  @Event onMention: (target: Mention) => void = () => {};
  @Local parts: MessagePart[] = [];
  private mentionVersion: number = 0;

  aboutToAppear(): void {
    this.resolveMentions();
  }

  aboutToDisappear(): void {
    this.mentionVersion++;
  }

  @Monitor('item')
  resolveMentions(): void {
    const version = ++this.mentionVersion;
    const row = this.item;
    if (this.parts.length) {
      this.parts = [];
    }
    if (!row.recalled && (row.text.includes('@') || row.text.includes('＠'))) {
      this.model.mentions.resolve(row, this.model.store.mentionIndex, (parts: MessagePart[]) => {
        if (version === this.mentionVersion) {
          this.parts = parts;
        }
      });
    }
  }
  @Require @Param selfId: string;
  @Param groupChat: boolean = false;
  @Param peerAvatar: string = '';
  @Param showTime: boolean = false;
  @Param pending: PendingMessage | undefined = undefined;
  @Event onAction: (action: string, item: ChatMessage) => void = () => {};
  @Param failed: boolean = false;
  @Event onVideo: (url: string, poster: string, item: ChatMessage, canForward: boolean) => void = () => {};
  @Event onImage: (item: ChatMessage) => void = () => {};
  @Event onSender: (item: ChatMessage) => void = () => {};

  @Computed
  get aspect(): number {
    const w = this.item.imageWidth ?? 0;
    const h = this.item.imageHeight ?? 0;
    return w > 0 && h > 0 ? Math.max(0.45, Math.min(2.6, w / h)) : 1;
  }

  @Computed
  get rightSide(): boolean {
    // Yunhu explicitly assigns a side per message. Sender IDs alone are ambiguous for bots.
    const position = this.item.position.trim().toLowerCase();
    if (position === 'right' || position === 'left') {
      return position === 'right';
    }
    return this.item.senderType !== 3 && !!this.selfId && this.item.senderId === this.selfId;
  }

  private timestamp(ms: number): string {
    const date = new Date(ms);
    const now = new Date();
    const year = now.getFullYear() === date.getFullYear() ? '' : `${date.getFullYear()}/`;
    const day = date.toDateString() === now.toDateString() ? '' : `${year}${date.getMonth() + 1}/${date.getDate()} `;
    return day + String(date.getHours()).padStart(2, '0') + ':' + String(date.getMinutes()).padStart(2, '0');
  }

  @Builder
  avatar() {
    Avatar({ name: this.item.nickname || (this.rightSide ? '我' : '云'), url: this.item.avatarUrl || (!this.rightSide && !this.groupChat ? this.peerAvatar : ''), avatarSize: 30 })
      .accessibilityText(this.item.senderType === 3 ? '查看机器人详情' : '查看用户详情')
      .onClick(() => {
        if (this.item.senderId && (this.item.senderType === 1 || this.item.senderType === 3)) {
          this.onSender(this.item);
        }
      })
  }

  @Computed
  get quoteParts(): QuoteParts {
    return new QuoteParts(this.item.quote || '');
  }

  @Computed
  get hasVisual(): boolean {
    return !!(this.pending?.uri || this.videoUrl || this.item.imageUrl);
  }

  @Computed
  get videoUrl(): string {
    return this.item.contentType === 10 ? HostConfig.messageVideoUrl(this.item.content?.videoUrl ?? '') : '';
  }

  @Computed
  get poster(): string {
    const content = this.item.content;
    const cover = HostConfig.messageImageUrl(content?.imageUrl ?? '') || HostConfig.messageImageUrl(content?.imageName ?? '');
    return cover || (this.videoUrl.includes('?') ? '' : this.videoUrl + '?vframe/jpg/offset/0/w/360');
  }

  @Builder
  videoCard() {
    Stack() {
      if (this.poster) {
        ChatImage({ url: this.poster, thumbnail: true }).hitTestBehavior(HitTestMode.None)
      }
      SymbolGlyph($r('sys.symbol.play_fill')).fontColor([Color.White]).fontSize(22)
        .padding(11).borderRadius(24).backgroundColor('#88000000')
      if (this.item.content?.videoDuration) {
        Text(videoTime(this.item.content.videoDuration)).fontSize(12).fontColor(Color.White)
          .padding({ left: 5, right: 5, top: 2, bottom: 2 }).borderRadius(5).backgroundColor('#99000000')
          .position({ right: 6, bottom: 6 })
      }
    }.width(180).aspectRatio(this.item.imageHeight && this.item.imageWidth && this.item.imageHeight > this.item.imageWidth ? 0.75 : 1.5)
    .backgroundColor('#20242C').borderRadius(Motion.field).clip(true).accessibilityText('播放视频')
    .geometryTransition('video:' + messageKey(this.item), { follow: true }).transition(TransitionEffect.OPACITY)
    .onClick(() => { this.onVideo(this.videoUrl, this.poster, this.item, !!this.item.msgId && !this.pending && !this.failed); })
    .bindContextMenu(this.messageMenu(), ResponseType.LongPress)
  }
  @Computed
  get fileInfo(): FileInfo | undefined {
    return parseFileInfo(this.item);
  }

  @Computed
  get fileTask(): FileTransferTask | undefined {
    const info = this.fileInfo;
    return info ? fileTransfer.task(info, this.item.msgId, this.item.fileDownloadRecord?.downloadPath ?? '') : undefined;
  }

  @Computed
  get hasFile(): boolean {
    return !(this.pending && this.pending.uri) && !!this.fileInfo;
  }

  @Computed
  get hasSurface(): boolean {
    return this.hasVisual || this.hasFile;
  }

  @Builder
  quoteBlock() {
    Column({ space: 2 }) {
      if (this.quoteParts.author) {
        Text(this.quoteParts.author).fontSize(11).fontWeight(FontWeight.Medium)
          .fontColor($r('sys.color.ohos_id_color_text_primary')).maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      Text(this.quoteParts.text).fontSize(Motion.caption).lineHeight('18fp').maxLines(2)
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 9, right: 9, top: 6, bottom: 6 })
    .constraintSize({ maxWidth: '100%' })
    .borderRadius(10)
    .backgroundColor($r('app.color.accent_soft'))
    .borderWidth({ left: 2 })
    .borderColor($r('app.color.accent_solid'))
  }

  @Computed
  get formatted(): MarkdownRun[] {
    return this.item.contentType === 3 ? markdownRuns(this.item.text, this.parts.map(part => part.target ? part.text : '')) : [];
  }

  private async openMarkdownLink(url: string): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      await context.openLink(url);
    } catch (_) {
      this.getUIContext().getPromptAction().showToast({ message: '无法打开链接' });
    }
  }

  @Builder
  markdownBody() {
    ForEach(this.formatted, (run: MarkdownRun) => {
      if (run.image) {
        ImageSpan(run.href).width(156).height(112).objectFit(ImageFit.Contain)
          .onClick(() => { this.openMarkdownLink(run.href); })
      } else if (run.href || run.mention >= 0) {
        Span(run.text).fontWeight(run.bold ? FontWeight.Bold : FontWeight.Medium)
          .fontStyle(run.italic ? FontStyle.Italic : FontStyle.Normal)
          .fontColor(this.rightSide ? Color.White : $r('app.color.accent_solid'))
          .decoration({ type: TextDecorationType.Underline })
          .onClick(() => {
            if (run.href) {
              this.openMarkdownLink(run.href);
            } else {
              const target = this.parts[run.mention]?.target;
              if (target) { this.onMention(target); }
            }
          })
      } else if (run.code) {
        Span(run.text).fontFamily('monospace').fontSize(14)
          .textBackgroundStyle({ color: this.rightSide ? '#26000000' : $r('app.color.accent_soft'), radius: 3 })
      } else {
        Span(run.text).fontSize(run.heading ? Math.max(Motion.body, 24 - 2 * run.heading) : Motion.body)
          .fontWeight(run.bold ? FontWeight.Bold : FontWeight.Normal)
          .fontStyle(run.italic ? FontStyle.Italic : FontStyle.Normal)
          .decoration({ type: run.strike ? TextDecorationType.LineThrough : TextDecorationType.None })
      }
    })
  }
  @Builder
  bubble() {
    Column({ space: 2 }) {
      if (!this.rightSide && this.groupChat && this.item.nickname) {
        Text(this.item.nickname).fontSize(12).opacity(0.65).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      Column({ space: 4 }) {
        if (this.item.quote) {
          this.quoteBlock()
        }
        Column({ space: 3 }) {
          if (this.pending && this.pending.uri) {
            UploadPreview({ pending: this.pending, failed: this.failed })
              .bindContextMenu(this.messageMenu(), ResponseType.LongPress)
          } else if (this.videoUrl) {
            this.videoCard()
          } else if (this.item.imageUrl) {
            Stack() {
              ChatImage({ url: this.item.imageUrl, preview: true, menu: () => { this.messageMenu(); },
                onOpen: () => { this.onImage(this.item); } })
            }.width(this.item.contentType === 7 ? 120 : Math.min(170, 196 * this.aspect))
            .aspectRatio(this.aspect).borderRadius(Motion.field).clip(true)
            .geometryTransition('photo:' + messageKey(this.item), { follow: true }).transition(TransitionEffect.OPACITY)
          } else if (this.fileInfo && this.fileTask) {
            FileCard({ info: this.fileInfo, task: this.fileTask, mine: this.rightSide })
              .bindContextMenu(this.messageMenu(), ResponseType.LongPress)
          } else {
            Text(undefined, { controller: this.textController }) {
              if (this.item.contentType === 3 && this.formatted.length) {
                this.markdownBody()
              } else if (this.parts.length) {
                ForEach(this.parts, (part: MessagePart) => {
                  if (part.target) {
                    Span(part.text).fontWeight(FontWeight.Medium)
                      .fontColor(this.rightSide ? Color.White : $r('app.color.accent_solid'))
                      .decoration({ type: TextDecorationType.Underline })
                      .onClick(() => {
                        if (part.target) {
                          this.onMention(part.target);
                        }
                      })
                  } else {
                    Span(part.text)
                  }
                }, (part: MessagePart, index: number) => index + ':' + (part.target?.id ?? '') + ':' + (part.target?.type ?? 0) + ':' + (part.target?.name ?? '') + ':' + part.text)
              } else {
                Span(this.item.text)
              }
            }
              .fontSize(Motion.body).wordBreak(WordBreak.BREAK_WORD)
              .copyOption(CopyOptions.LocalDevice).textSelectable(TextSelectableMode.SELECTABLE_FOCUSABLE)
              .draggable(true).editMenuOptions(this.textMenu)
              .fontColor(this.rightSide ? Color.White : $r('sys.color.ohos_id_color_text_primary'))
          }
        }.alignItems(HorizontalAlign.Start)
        .padding(this.hasSurface ? 0 : { left: 9, right: 9, top: 5, bottom: 5 })
        .borderRadius({ topLeft: this.rightSide ? 12 : 4, topRight: this.rightSide ? 4 : 12, bottomLeft: 12, bottomRight: 12 })
        .backgroundColor(this.hasSurface ? Color.Transparent :
          this.rightSide ? $r('app.color.accent_solid') : $r('app.color.profile_card'))
      }.alignItems(this.rightSide ? HorizontalAlign.End : HorizontalAlign.Start)
      .constraintSize({ maxWidth: '100%' })
      if (this.item.edited) {
        Text('已编辑').fontSize(11).opacity(0.5)
      }
    }.alignItems(this.rightSide ? HorizontalAlign.End : HorizontalAlign.Start).constraintSize({ maxWidth: '80%' })
  }

  private textController: TextController = new TextController();

  private actions(): MessageAction[] {
    const actions: MessageAction[] = [];
    if (this.item.msgId && !this.pending && !this.failed) {
      actions.push({ key: 'reply', label: '引用' }, { key: 'forward', label: '转发' });
      if (this.item.senderId === this.selfId && this.item.senderType === 1) {
        if (this.item.contentType === 1 && !this.item.instructionInfo) {
          actions.push({ key: 'edit', label: '编辑' });
        }
        actions.push({ key: 'recall', label: '撤回' });
      }
    }
    actions.push({ key: 'search', label: '查找聊天记录' });
    return actions;
  }

  private textMenu: EditMenuOptions = {
    onCreateMenu: (items: TextMenuItem[]): TextMenuItem[] => {
      this.actions().forEach((action: MessageAction) => {
        items.push({ id: TextMenuItemId.of('ark.message.' + action.key), content: action.label });
      });
      return items;
    },
    onMenuItemClick: (item: TextMenuItem, _range: TextRange): boolean => {
      const action = this.actions().find((entry: MessageAction) =>
        item.id.equals(TextMenuItemId.of('ark.message.' + entry.key)));
      if (!action) {
        return false;
      }
      // System commands operate on the selection; chat commands always target the whole message.
      this.textController.closeSelectionMenu();
      this.onAction(action.key, this.item);
      return true;
    }
  };

  @Builder
  messageMenu() {
    Menu() {
      ForEach(this.actions(), (action: MessageAction) => {
        MenuItem({ content: action.label }).onClick(() => { this.onAction(action.key, this.item); })
      }, (action: MessageAction) => action.key)
    }
  }

  build() {
    Column({ space: 4 }) {
      if (this.showTime && this.item.sendTime > 0) {
        Text(this.timestamp(this.item.sendTime)).fontSize(12).opacity(0.55).margin({ top: 4, bottom: 1 })
      }
      if (this.item.recalled || this.item.contentType === 9 || this.item.position === 'center') {
        Text(this.item.recalled ? (this.rightSide ? '你' : this.item.nickname || '对方') + '撤回了一条消息' : this.item.text)
          .fontSize(Motion.caption).opacity(0.62).textAlign(TextAlign.Center).constraintSize({ maxWidth: '88%' })
          .margin({ top: 4, bottom: 4 })
          .transition(this.item.recalled ? TransitionEffect.asymmetric(
            TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 4 })),
            TransitionEffect.IDENTITY) : Motion.reveal())
      } else {
        Row({ space: 6 }) {
          if (!this.rightSide) {
            this.avatar()
          }
          if (this.pending && !this.pending.uri) {
            LoadingProgress().width(16).height(16).color($r('sys.color.ohos_id_color_text_secondary')).margin({ top: 8 }).accessibilityText('发送中')
          }
          this.bubble()
          if (this.rightSide) {
            this.avatar()
          }
        }.width('100%').alignItems(VerticalAlign.Top).justifyContent(this.rightSide ? FlexAlign.End : FlexAlign.Start)
        .transition(TransitionEffect.asymmetric(TransitionEffect.IDENTITY,
          TransitionEffect.OPACITY.combine(TransitionEffect.scale({
            x: 0.82, y: 0.82, centerX: this.rightSide ? '100%' : '0%', centerY: '50%'
          }))))
      }
    }.width('100%').padding({ left: 10, right: 10, top: 3, bottom: 3 })
  }
}
