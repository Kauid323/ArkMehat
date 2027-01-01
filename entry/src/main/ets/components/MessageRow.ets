import type { ChatMessage } from 'yhclient';
import { PendingMedia } from '../store/MessageStore';
import { UploadPreview } from './UploadPreview';
import { Avatar } from './Avatar';
import { ChatImage } from './ChatImage';

@ComponentV2
export struct MessageRow {
  @Require @Param item: ChatMessage;
  @Require @Param selfId: string;
  @Param groupChat: boolean = false;
  @Param showTime: boolean = false;
  @Param pending: PendingMedia | undefined = undefined;
  @Param failed: boolean = false;
  @Param entering: boolean = false;
  @Event onEnter: (id: string) => void = () => {};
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
    Avatar({ name: this.item.nickname || (this.rightSide ? '我' : '云'), url: this.item.avatarUrl, avatarSize: 30 })
      .accessibilityText(this.item.senderType === 3 ? '查看机器人详情' : '查看用户详情')
      .onClick(() => {
        if (this.item.senderId && (this.item.senderType === 1 || this.item.senderType === 3)) {
          this.onSender(this.item);
        }
      })
  }

  @Builder
  bubble() {
    Column({ space: 2 }) {
      if (!this.rightSide && this.groupChat && this.item.nickname) {
        Text(this.item.nickname).fontSize(12).opacity(0.65).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      Column({ space: 3 }) {
        if (this.item.quote) {
          Text(this.item.quote).fontSize(13).opacity(0.7).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
            .fontColor(this.rightSide ? Color.White : $r('sys.color.ohos_id_color_text_primary'))
            .padding({ left: 7 }).borderWidth({ left: 2 }).borderColor(this.rightSide ? '#AAFFFFFF' : '#808A93A8')
        }
        if (this.pending) {
          UploadPreview({ pending: this.pending, failed: this.failed })
        } else if (this.item.imageUrl) {
          Stack() {
            ChatImage({ url: this.item.imageUrl, preview: true, onOpen: () => { this.onImage(this.item); } })
          }.width(Math.min(170, 196 * this.aspect)).aspectRatio(this.aspect).borderRadius(10).clip(true)
        } else {
          Text(this.item.text).fontSize(15).copyOption(CopyOptions.LocalDevice).wordBreak(WordBreak.BREAK_WORD)
            .fontColor(this.rightSide ? Color.White : $r('sys.color.ohos_id_color_text_primary'))
        }
      }.alignItems(HorizontalAlign.Start).padding(this.pending || (this.item.imageUrl && !this.item.quote) ? 0 : { left: 9, right: 9, top: 5, bottom: 5 })
      .borderRadius({ topLeft: this.rightSide ? 12 : 4, topRight: this.rightSide ? 4 : 12, bottomLeft: 12, bottomRight: 12 })
      .backgroundColor(this.item.imageUrl && !this.item.quote ? '#128995AD' : this.rightSide ? '#315ECF' : $r('app.color.profile_card'))
      if (this.item.edited) {
        Text('已编辑').fontSize(11).opacity(0.5)
      }
    }.alignItems(this.rightSide ? HorizontalAlign.End : HorizontalAlign.Start).constraintSize({ maxWidth: '80%' })
  }

  build() {
    Column({ space: 4 }) {
      if (this.showTime && this.item.sendTime > 0) {
        Text(this.timestamp(this.item.sendTime)).fontSize(12).opacity(0.55).margin({ top: 4, bottom: 1 })
      }
      if (this.item.recalled || this.item.contentType === 9 || this.item.position === 'center') {
        Text(this.item.recalled ? (this.rightSide ? '你' : this.item.nickname || '对方') + '撤回了一条消息' : this.item.text)
          .fontSize(13).opacity(0.62).textAlign(TextAlign.Center).constraintSize({ maxWidth: '88%' })
      } else {
        Row({ space: 6 }) {
          if (!this.rightSide) {
            this.avatar()
          }
          this.bubble()
          if (this.rightSide) {
            this.avatar()
          }
        }.width('100%').alignItems(VerticalAlign.Top).justifyContent(this.rightSide ? FlexAlign.End : FlexAlign.Start)
        .translate({ y: this.entering ? 26 : 0 })
        .scale({ x: this.entering ? 0.88 : 1, y: this.entering ? 0.88 : 1, centerX: '100%', centerY: '100%' })
        .opacity(this.entering ? 0.15 : 1)
        .onVisibleAreaChange([0], (visible: boolean) => {
          if (visible && this.entering) {
            this.onEnter(this.item.msgId);
          }
        })
      }
    }.width('100%').padding({ left: 10, right: 10, top: 3, bottom: 3 })
  }
}
