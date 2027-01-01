import { UIUtils } from '@kit.ArkUI';
import { Motion } from './Motion';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';
import { chatKey } from '../store/ConversationStore';
import { RowFrame } from './RowFrame';
import { Avatar } from './Avatar';
import type { Conversation } from 'yhclient';

@ComponentV2
export struct ConversationList {
  @Event onOpen: (item: Conversation) => void = () => {};
  @Event onDetail: (item: Conversation) => void = () => {};
  @Require @Param scroller: ListScroller;
  @Event onTopChange: (show: boolean) => void = () => {};
  @Param endOffset: number = 0;
  @Require @Param viewModel: ConversationViewModel;
  @Local offsets: Map<string, number> = new Map();
  @Local changed: Set<string> = new Set();
  private frame: number = 0;
  private first: number = 0;
  private last: number = -1;
  private scrolling: boolean = false;
  private showingTop: boolean = false;

  private updateTopAction(): void {
    // Count actual rows so larger fonts don't change the threshold.
    const show = this.first >= 4 && this.scroller.currentOffset().yOffset > 0;
    if (show !== this.showingTop) {
      this.showingTop = show;
      this.onTopChange(show);
    }
  }

  aboutToAppear(): void {
    this.viewModel.store.onRefresh = (apply: () => void) => {
      const before = this.viewModel.resolve();
      apply();
      if (!this.scrolling && this.last >= this.first) {
        this.animateRows(before, this.viewModel.resolve());
      }
    };
  }

  aboutToDisappear(): void {
    this.frame++;
    this.viewModel.store.onRefresh = undefined;
    if (this.showingTop) {
      this.showingTop = false;
      this.onTopChange(false);
    }
  }

  private animateRows(before: Conversation[], after: Conversation[]): void {
    // Repeat reuses the same key for a promoted chat and for in-place preview updates.
    const previous = new Map<string, number>();
    for (let i = this.first; i <= this.last && i < before.length; i++) {
      previous.set(chatKey(before[i]), i);
    }
    const offsets = new Map<string, number>();
    const changed = new Set<string>();
    for (let i = this.first; i <= this.last && i < after.length; i++) {
      const row = after[i];
      const key = chatKey(row);
      const index = previous.get(key);
      if (index === undefined) {
        offsets.set(key, 28);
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
      if (frame !== this.frame) {
        return;
      }
      this.getUIContext().animateTo({ duration: this.scrolling ? 0 : 340, curve: Curve.EaseOut }, () => {
        // V2 marks state dirty asynchronously; flush the target frame synchronously for animateTo.
        UIUtils.applySync(() => {
          this.offsets = new Map<string, number>();
          this.changed = new Set<string>();
        });
      });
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

  @Builder
  actions(chat: Conversation) {
    Menu() {
      MenuItem({ content: this.viewModel.store.pinned.includes(chatKey(chat)) ? '取消置顶' : '置顶会话' })
        .onClick(() => { this.viewModel.store.change(chat, 'pin'); })
      MenuItem({ content: chat.noNotify ? '开启通知' : '消息免打扰' })
        .onClick(() => { this.viewModel.store.change(chat, 'mute'); })
      if (chat.unreadCount > 0) {
        MenuItem({ content: '标为已读' }).onClick(() => { this.viewModel.store.change(chat, 'read'); })
      }
      MenuItem({ content: '查看资料' }).onClick(() => { this.onDetail(chat); })
      MenuItem({ content: '删除会话' }).onClick(() => {
        this.getUIContext().showAlertDialog({ title: '删除会话？', message: chat.name,
          primaryButton: { value: '取消', action: () => {} },
          secondaryButton: { value: '删除', action: () => { this.viewModel.store.change(chat, 'remove'); } } });
      })
    }
  }

  build() {
    List({ scroller: this.scroller }) {
      Repeat<Conversation>(this.viewModel.conversations)
        .each((row: RepeatItem<Conversation>) => {
          ListItem() {
            Row({ space: 10 }) {
              Avatar({ url: row.item.avatarUrl, name: row.item.name })
                .accessibilityText('查看' + row.item.name + '的资料')
                .onClick(() => { this.onDetail(row.item); })
              Column({ space: 3 }) {
                Row({ space: 8 }) {
                  Text(row.item.name).fontSize(Motion.body).fontWeight(FontWeight.Medium).layoutWeight(1)
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(this.timeLabel(row.item.msgTime || row.item.updateTime)).fontSize(11).opacity(0.55)
                }.width('100%')
                Row({ space: 8 }) {
                  Text((row.item.isAt ? '[有人@我] ' : '') + (row.item.content || '暂无消息'))
                    .fontSize(Motion.caption).opacity(0.62).layoutWeight(1).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  if (row.item.unreadCount > 0) {
                    Text(row.item.unreadCount > 99 ? '99+' : String(row.item.unreadCount))
                      .fontSize(11).fontColor(Color.White).padding({ left: 5, right: 5, top: 1, bottom: 1 })
                      .scale({ x: this.changed.has(chatKey(row.item)) ? 0.76 : 1, y: this.changed.has(chatKey(row.item)) ? 0.76 : 1 })
                      .accessibilityText(String(row.item.unreadCount) + ' 条未读消息')
                      .borderRadius(10).backgroundColor(row.item.noNotify ? $r('app.color.badge_muted') : $r('app.color.badge_unread'))
                  }
                }.width('100%')
                .translate({ y: this.changed.has(chatKey(row.item)) ? 6 : 0 })
                .opacity(this.changed.has(chatKey(row.item)) ? 0.2 : 1)
              }.layoutWeight(1)
            }.width('100%').constraintSize({ minHeight: 54 }).padding({ left: 14, right: 14, top: 6, bottom: 6 })
          }.onClick(() => { this.onOpen(row.item); })
          .transition(TransitionEffect.asymmetric(TransitionEffect.IDENTITY,
            TransitionEffect.OPACITY.combine(TransitionEffect.scale({ x: 0.98, y: 0.85 })).animation({ duration: 160 })))
          .bindContextMenu(this.actions(row.item), ResponseType.LongPress)
          .translate({ y: this.offsets.get(chatKey(row.item)) ?? 0 })
          .opacity(this.offsets.has(chatKey(row.item)) && this.changed.has(chatKey(row.item)) ? 0.45 : 1)
        })
        .key((item: Conversation) => chatKey(item))
        .virtualScroll()
    }.width('100%').contentEndOffset(this.endOffset)
    .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
    .onScrollIndex((first: number, last: number) => {
      this.first = Math.max(0, first);
      this.last = last;
      this.updateTopAction();
    })
    .onDidScroll(() => { this.updateTopAction(); })
    .onScrollStart(() => { this.scrolling = true; })
    .onScrollStop(() => { this.scrolling = false; })
    .divider({ strokeWidth: 0.5, startMargin: 62, color: $r('sys.color.ohos_id_color_list_separator') })
  }
}
