import type { ChatMessage } from 'yhclient';
import { Avatar } from './Avatar';

@ComponentV2
export struct MessageRow {
  @Require @Param item: ChatMessage;
  @Require @Param selfId: string;
  @Param groupChat: boolean = false;
  @Param showTime: boolean = false;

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
    Avatar({ name: this.item.nickname || (this.rightSide ? '我' : '云'), url: this.item.avatarUrl, avatarSize: 36 })
  }

  @Builder
  bubble() {
    Column({ space: 4 }) {
      if (!this.rightSide && this.groupChat && this.item.nickname) {
        Text(this.item.nickname).fontSize(12).opacity(0.65).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      Column({ space: 5 }) {
        if (this.item.quote) {
          Text(this.item.quote).fontSize(13).opacity(0.7).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
            .fontColor(this.rightSide ? Color.White : $r('sys.color.ohos_id_color_text_primary'))
            .padding({ left: 7 }).borderWidth({ left: 2 }).borderColor(this.rightSide ? '#AAFFFFFF' : '#808A93A8')
        }
        Text(this.item.text).fontSize(16).copyOption(CopyOptions.LocalDevice).wordBreak(WordBreak.BREAK_WORD)
          .fontColor(this.rightSide ? Color.White : $r('sys.color.ohos_id_color_text_primary'))
      }.alignItems(HorizontalAlign.Start).padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .borderRadius({ topLeft: this.rightSide ? 16 : 5, topRight: this.rightSide ? 5 : 16, bottomLeft: 16, bottomRight: 16 })
      .backgroundColor(this.rightSide ? '#315ECF' : $r('app.color.profile_card'))
      if (this.item.edited) {
        Text('已编辑').fontSize(11).opacity(0.5)
      }
    }.alignItems(this.rightSide ? HorizontalAlign.End : HorizontalAlign.Start).constraintSize({ maxWidth: '74%' })
  }

  build() {
    Column({ space: 8 }) {
      if (this.showTime && this.item.sendTime > 0) {
        Text(this.timestamp(this.item.sendTime)).fontSize(12).opacity(0.55).margin({ top: 6, bottom: 2 })
      }
      if (this.item.recalled || this.item.contentType === 9 || this.item.position === 'center') {
        Text(this.item.recalled ? (this.rightSide ? '你' : this.item.nickname || '对方') + '撤回了一条消息' : this.item.text)
          .fontSize(13).opacity(0.62).textAlign(TextAlign.Center).constraintSize({ maxWidth: '88%' })
      } else {
        Row({ space: 8 }) {
          if (!this.rightSide) {
            this.avatar()
          }
          this.bubble()
          if (this.rightSide) {
            this.avatar()
          }
        }.width('100%').alignItems(VerticalAlign.Top).justifyContent(this.rightSide ? FlexAlign.End : FlexAlign.Start)
      }
    }.width('100%').padding({ left: 12, right: 12, top: 6, bottom: 6 })
  }
}
