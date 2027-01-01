import { pasteboard } from '@kit.BasicServicesKit';
import { Motion } from './Motion';
import type { ChatMessage } from 'yhclient';
import { PendingMessage, messageKey } from '../store/MessageStore';
import { UploadPreview } from './UploadPreview';
import { Avatar } from './Avatar';
import { ChatImage } from './ChatImage';
import { FileCard } from './FileCard';
import { fileTransfer, parseFileInfo } from '../store/FileTransfer';
import type { FileInfo, FileTransferTask } from '../store/FileTransfer';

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
  @Require @Param selfId: string;
  @Param groupChat: boolean = false;
  @Param peerAvatar: string = '';
  @Param showTime: boolean = false;
  @Param pending: PendingMessage | undefined = undefined;
  @Event onAction: (action: string, item: ChatMessage) => void = () => {};
  @Param failed: boolean = false;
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
    return !!(this.pending?.uri || this.item.imageUrl);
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
          } else if (this.item.imageUrl) {
            Stack() {
              ChatImage({ url: this.item.imageUrl, preview: true, allowDrag: false, onOpen: () => { this.onImage(this.item); } })
            }.width(Math.min(170, 196 * this.aspect)).aspectRatio(this.aspect).borderRadius(Motion.field).clip(true)
            .geometryTransition('photo:' + messageKey(this.item), { follow: true }).transition(TransitionEffect.OPACITY)
          } else if (this.fileInfo && this.fileTask) {
            FileCard({ info: this.fileInfo, task: this.fileTask, mine: this.rightSide })
          } else {
            Text(this.item.text).fontSize(Motion.body).wordBreak(WordBreak.BREAK_WORD)
              .fontColor(this.rightSide ? Color.White : $r('sys.color.ohos_id_color_text_primary'))
          }
        }.alignItems(HorizontalAlign.Start)
        .padding(this.hasSurface ? 0 : { left: 9, right: 9, top: 5, bottom: 5 })
        .borderRadius({ topLeft: this.rightSide ? 12 : 4, topRight: this.rightSide ? 4 : 12, bottomLeft: 12, bottomRight: 12 })
        .backgroundColor(this.hasSurface ? Color.Transparent :
          this.rightSide ? $r('app.color.accent_solid') : $r('app.color.profile_card'))
      }.alignItems(this.rightSide ? HorizontalAlign.End : HorizontalAlign.Start)
      .constraintSize({ maxWidth: '100%' })
      .bindContextMenu(this.messageMenu(), ResponseType.LongPress)
      if (this.item.edited) {
        Text('已编辑').fontSize(11).opacity(0.5)
      }
    }.alignItems(this.rightSide ? HorizontalAlign.End : HorizontalAlign.Start).constraintSize({ maxWidth: '80%' })
  }

  private async copyText(): Promise<void> {
    const prompt = this.getUIContext().getPromptAction();
    try {
      await pasteboard.getSystemPasteboard().setData(pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.item.text));
      prompt.showToast({ message: '已复制' });
    } catch (error) {
      prompt.showToast({ message: '复制失败' });
    }
  }

  @Builder
  messageMenu() {
    Menu() {
      if (this.item.text && !this.item.imageUrl && !this.hasFile) {
        MenuItem({ content: '复制' }).onClick(() => { this.copyText(); })
      }
      if (this.item.msgId && !this.pending && !this.failed) {
        MenuItem({ content: '引用' }).onClick(() => { this.onAction('reply', this.item); })
        MenuItem({ content: '转发' }).onClick(() => { this.onAction('forward', this.item); })
        if (this.item.senderId === this.selfId && this.item.senderType === 1) {
          if (this.item.contentType === 1 && !this.item.instructionInfo) {
            MenuItem({ content: '编辑' }).onClick(() => { this.onAction('edit', this.item); })
          }
          MenuItem({ content: '撤回' }).onClick(() => { this.onAction('recall', this.item); })
        }
      }
      MenuItem({ content: '查找聊天记录' }).onClick(() => { this.onAction('search', this.item); })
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
          .margin({ top: 4, bottom: 4 }).transition(Motion.reveal())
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
      }
    }.width('100%').padding({ left: 10, right: 10, top: 3, bottom: 3 })
  }
}
