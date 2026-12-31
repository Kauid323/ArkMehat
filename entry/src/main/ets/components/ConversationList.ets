import type { Conversation } from 'yhclient';

@ComponentV2
export struct ConversationList {
  @Param endOffset: number = 0;
  @Require @Param conversations: Conversation[];

  private timeLabel(timestamp: number): string {
    if (timestamp <= 0) {
      return '';
    }
    const date = new Date(timestamp < 100000000000 ? timestamp * 1000 : timestamp);
    const now = new Date();
    if (date.toDateString() === now.toDateString()) {
      return `${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
    }
    return `${date.getMonth() + 1}/${date.getDate()}`;
  }

  build() {
    List() {
      Repeat<Conversation>(this.conversations)
        .each((row: RepeatItem<Conversation>) => {
          ListItem() {
            Row({ space: 10 }) {
              if (row.item.avatarUrl.startsWith('https://')) {
                Image(row.item.avatarUrl).width(38).height(38).borderRadius(19).alt($r('app.media.app_icon'))
              } else {
                Text(Array.from(row.item.name)[0] || '#').fontSize(16).fontColor('#3458DB')
                  .width(38).height(38).textAlign(TextAlign.Center).backgroundColor('#E9EDFF').borderRadius(19)
              }
              Column({ space: 3 }) {
                Row({ space: 8 }) {
                  Text(row.item.name).fontSize(15).fontWeight(FontWeight.Medium).layoutWeight(1)
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(this.timeLabel(row.item.msgTime || row.item.updateTime)).fontSize(11).opacity(0.55)
                }.width('100%')
                Row({ space: 8 }) {
                  Text((row.item.isAt ? '[有人@我] ' : '') + (row.item.content || '暂无消息'))
                    .fontSize(13).opacity(0.62).layoutWeight(1).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  if (row.item.unreadCount > 0) {
                    Text(row.item.unreadCount > 99 ? '99+' : String(row.item.unreadCount))
                      .fontSize(11).fontColor(Color.White).padding({ left: 5, right: 5, top: 1, bottom: 1 })
                      .borderRadius(10).backgroundColor(row.item.noNotify ? '#8A919D' : '#DA3444')
                  }
                }.width('100%')
              }.layoutWeight(1)
            }.width('100%').constraintSize({ minHeight: 54 }).padding({ left: 14, right: 14, top: 6, bottom: 6 })
          }
        })
        .key((item: Conversation) => `${item.chatType}:${item.chatId}`)
        .virtualScroll()
    }.width('100%').contentEndOffset(this.endOffset)
    .divider({ strokeWidth: 0.5, startMargin: 62, color: $r('sys.color.ohos_id_color_list_separator') })
  }
}
