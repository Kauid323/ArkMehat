import { RowFrame } from './RowFrame';
import { chatKey } from '../store/ConversationStore';
import { Avatar } from './Avatar';
import type { Conversation } from 'yhclient';

@ComponentV2
export struct ConversationList {
  @Event onOpen: (item: Conversation) => void = () => {};
  @Param endOffset: number = 0;
  @Require @Param conversations: Conversation[];

  @Local offsets: Map<string, number> = new Map();
  @Local changed: Set<string> = new Set();
  private frame: number = 0;
  private first: number = 0;
  private last: number = -1;
  private scrolling: boolean = false;

  aboutToDisappear(): void {
    this.frame++;
  }

  @Monitor('conversations')
  onRowsChanged(monitor: IMonitor): void {
    const before = monitor.value('conversations')?.before as Conversation[];
    if (!before || !before.length || this.scrolling || this.last < this.first) {
      return;
    }
    // Only compare the viewport. Scrolling and auto-pagination should not replay entrances.
    const previous = new Map<string, number>();
    for (let i = this.first; i <= this.last && i < before.length; i++) {
      previous.set(chatKey(before[i]), i);
    }
    const offsets = new Map<string, number>();
    const changed = new Set<string>();
    for (let i = this.first; i <= this.last && i < this.conversations.length; i++) {
      const row = this.conversations[i];
      const key = chatKey(row);
      const index = previous.get(key);
      if (index === undefined) {
        offsets.set(key, 12);
        changed.add(key);
        continue;
      }
      const old = before[index];
      if (index !== i) {
        offsets.set(key, Math.max(-54, Math.min(54, (index - i) * 54)));
      }
      if (old.content !== row.content || old.unreadCount !== row.unreadCount || old.isAt !== row.isAt ||
        old.msgTime !== row.msgTime || old.name !== row.name) {
        changed.add(key);
      }
    }
    if (!offsets.size && !changed.size) {
      return;
    }
    const frame = ++this.frame;
    this.offsets = offsets;
    this.changed = changed;
    this.getUIContext().postFrameCallback(new RowFrame(() => {
      if (this.frame === frame) {
        this.getUIContext().animateTo({ duration: 230, curve: Curve.EaseOut }, () => {
          this.offsets = new Map<string, number>();
          this.changed = new Set<string>();
        });
      }
    }));
  }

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
              Avatar({ url: row.item.avatarUrl, name: row.item.name })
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
            .translate({ y: this.offsets.get(chatKey(row.item)) ?? 0 })
            .opacity(this.changed.has(chatKey(row.item)) ? 0.52 : 1)
          }.onClick(() => { this.onOpen(row.item); })
        })
        .key((item: Conversation) => chatKey(item))
        .virtualScroll()
    }.width('100%').contentEndOffset(this.endOffset)
    .onScrollIndex((first: number, last: number) => {
      this.first = Math.max(0, first);
      this.last = last;
    })
    .onScrollStart(() => { this.scrolling = true; })
    .onScrollStop(() => { this.scrolling = false; })
    .expandSafeArea([SafeAreaType.SYSTEM], this.endOffset > 0 ? [SafeAreaEdge.BOTTOM] : [])
    .divider({ strokeWidth: 0.5, startMargin: 62, color: $r('sys.color.ohos_id_color_list_separator') })
  }
}
