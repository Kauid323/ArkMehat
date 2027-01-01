import { HdsNavigation, HdsNavigationTitleMode, HdsNavDestination } from '@kit.UIDesignKit';
import { gradientTitle, pullTitle, titleAction } from './GradientTitle';
import { UIUtils } from '@kit.ArkUI';
import { i18n } from '@kit.LocalizationKit';
import { addressBook, ContactEntry, ContactIndex, sortContacts } from '../viewmodel/ContactIndex';
import { SegmentBar } from './SegmentBar';
import { ActionIcon } from './ActionIcon';
import { PageTail } from './PageTail';
import { Motion, LoadingRows } from './Motion';
import { freshRows, actionError, conversation } from '../viewmodel/Actions';
import { Avatar } from './Avatar';
import type { Conversation, SessionScope } from 'yhclient';
import type { FriendRequestListFriendRequestItem } from 'yhclient';

@ComponentV2
export struct ContactsTab {
  @Require @Param session: SessionScope;
  @Param endOffset: number = 0;
  @Event onDetail: (item: Conversation) => void = () => {};
  @Event onExpired: () => void = () => {};
  @Local busy: boolean = false;
  @Local error: string = '';
  @Local query: string = '';
  @Event onOpen: (item: Conversation) => void = () => {};
  @Local contacts: ContactEntry[] = [];
  @Local category: number = 0;
  @Local slideOffset: number = 0;
  @Local selectedLetter: number = 0;
  private toolsScroller: ListScroller = new ListScroller();
  @Consumer() statusInset: number = 0;
  private paths: NavPathStack = new NavPathStack();
  private scroller: ListScroller = new ListScroller();
  private reload: boolean = false;
  @Consumer() bookRevision: number = 0;

  @Monitor('bookRevision')
  refreshBook(): void {
    this.load();
  }

  aboutToAppear(): void {
    this.load();
  }

  @Computed
  get directory(): ContactIndex {
    return new ContactIndex(this.contacts, this.category, this.query);
  }

  private async load(): Promise<void> {
    if (this.busy) {
      this.reload = true;
      return;
    }
    this.busy = true;
    this.error = '';
    try {
      const rows = await addressBook(this.session);
      const index = i18n.getInstance('zh-CN');
      this.contacts = sortContacts(rows, (name: string) => name ? index.getIndex(name) : '#');
      this.resetPosition();
    } catch (error) {
      this.error = actionError(this.session, error as Error, this.onExpired);
    } finally {
      this.busy = false;
      if (this.reload && this.session.isActive()) {
        this.reload = false;
        this.load();
      }
    }
  }

  private selectCategory(index: number): void {
    const offset = index > this.category ? 14 : -14;
    UIUtils.applySync(() => {
      this.category = index;
      this.slideOffset = offset;
    });
    this.resetPosition();
    this.getUIContext().animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
      UIUtils.applySync(() => { this.slideOffset = 0; });
    });
  }

  private resetPosition(): void {
    this.selectedLetter = 0;
    this.scroller.scrollEdge(Edge.Top);
  }

  @Builder
  tools(name: string) {
    HdsNavDestination() {
      ContactTools({ endOffset: this.endOffset, session: this.session, mode: 1, scroller: this.toolsScroller, onDetail: this.onDetail,
        onExpired: this.onExpired, onChanged: () => { this.load(); } })
    }.titleBar(gradientTitle(name))
    .bindToScrollable([this.toolsScroller])
    .backgroundColor($r('app.color.start_window_background'))
  }

  @Builder
  addressBook() {
    Row() {
      List({ scroller: this.scroller }) {
        Repeat<ContactEntry>(this.directory.rows).each((row: RepeatItem<ContactEntry>) => {
          ListItem() {
            Column() {
              if (row.index === 0 || this.directory.rows[row.index - 1]?.letter !== row.item.letter) {
                Text(row.item.letter).fontSize(14).fontWeight(FontWeight.Medium).opacity(0.65)
                  .width('100%').padding({ top: 8, bottom: 4 })
              }
              // Repeat recycles rows across filters. Read row.item in each binding, including click handlers.
              Row({ space: 10 }) {
                Avatar({ name: row.item.item.name, url: row.item.item.avatarUrl })
                  .accessibilityText(row.item.item.name + '的资料').onClick(() => { this.onDetail(row.item.item); })
                Column({ space: 4 }) {
                  Text(row.item.item.name).fontSize(16).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text((['', '用户', '群聊', '机器人'][row.item.item.chatType] || '联系人') + ' · ' + row.item.item.chatId)
                    .fontSize(12).opacity(0.6).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                }.alignItems(HorizontalAlign.Start).layoutWeight(1).accessibilityGroup(true)
                .constraintSize({ minHeight: 48 }).justifyContent(FlexAlign.Center)
                .accessibilityDescription('打开会话').onClick(() => { this.onOpen(row.item.item); })
                ActionIcon({ icon: $r('sys.symbol.person'), label: row.item.item.name + '的资料' })
                  .onClick(() => { this.onDetail(row.item.item); })
              }.width('100%').padding({ top: 5, bottom: 5 })
            }.width('100%')
          }
        }).key((entry: ContactEntry) => entry.item.chatType + ':' + entry.item.chatId).virtualScroll()
      }.height('100%').layoutWeight(1).contentEndOffset(this.endOffset).scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
      .onScrollIndex((first: number) => {
        const entry = this.directory.rows[first];
        if (entry) {
          this.selectedLetter = this.directory.letters.indexOf(entry.letter);
        }
      })
      if (this.directory.letters.length > 1) {
        AlphabetIndexer({ arrayValue: this.directory.letters, selected: this.selectedLetter })
          .height(`calc(100% - ${this.endOffset}vp)`).alignSelf(ItemAlign.Start)
          .itemSize(18).autoCollapse(true).usingPopup(true)
          .selected(this.selectedLetter).alignStyle(IndexerAlign.Right)
          .onSelect((index: number) => {
            if (index >= 0 && index < this.directory.starts.length) {
              this.selectedLetter = index;
              this.scroller.scrollToIndex(this.directory.starts[index], false, ScrollAlign.START);
            }
          })
      }
    }.width('100%').layoutWeight(1)
  }

  build() {
    HdsNavigation(this.paths) {
      Column({ space: 10 }) {
        Search({ value: this.query, placeholder: '搜索名称或云湖 ID' })
          .onChange((value: string) => { this.query = value; this.resetPosition(); })
        SegmentBar({ labels: ['全部', '用户', '群聊', '机器人'], selected: this.category,
          onSelect: (index: number) => { this.selectCategory(index); } })
        if (this.error) {
          Row() {
            Text(this.error).fontSize(14).fontColor($r('sys.color.ohos_id_color_warning')).layoutWeight(1)
            ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重试加载通讯录' }).onClick(() => { this.load(); })
          }
        }
        Column() {
          if (this.directory.rows.length) {
            this.addressBook()
          } else if (this.busy) {
            LoadingRows({ label: '正在加载联系人' })
          } else if (!this.error) {
            Text(this.query.trim() ? '暂无匹配结果' : ['暂无联系人', '暂无用户', '暂无群聊', '暂无机器人'][this.category])
              .opacity(0.6).margin({ top: 40 })
          }
        }.width('100%').layoutWeight(1)
        .translate({ x: this.slideOffset }).opacity(this.slideOffset === 0 ? 1 : 0.55)
      }.height('100%').padding({ left: 16, right: 16 })
    }.titleBar(gradientTitle('联系人', [
      titleAction('好友与入群申请', $r('sys.symbol.person_badge_plus'), () => {
        this.paths.pushPath({ name: '好友与入群申请' });
      }),
      titleAction('刷新通讯录', $r('sys.symbol.arrow_clockwise'), () => { this.load(); }, !this.busy)
    ]))
    .bindToScrollable([this.scroller]).navDestination(this.tools)
    .mode(NavigationMode.Stack)
    .titleMode(HdsNavigationTitleMode.FREE)
    .parallelGesture(PanGesture({ direction: PanDirection.Down, distance: 24 })
      .onActionStart((event: GestureEvent) => {
        if (this.directory.rows.length > 0) {
          pullTitle(event, this.statusInset, this.paths, this.scroller);
        }
      }))
    .backgroundColor($r('app.color.start_window_background'))
  }
}

@ComponentV2
export struct ContactTools {
  @Param groupId: string = '';
  @Require @Param scroller: ListScroller;
  @Require @Param session: SessionScope;
  @Param endOffset: number = 0;
  @Event onDetail: (item: Conversation) => void = () => {};
  @Event onExpired: () => void = () => {};
  @Local busy: boolean = false;
  @Local error: string = '';
  @Local query: string = '';
  @Event onChanged: () => void = () => {};
  @Local results: Conversation[] = [];
  @Local requests: FriendRequestListFriendRequestItem[] = [];
  @Require @Param mode: number;
  @Local page: number = 0;
  @Local more: boolean = false;
  @Local searched: string = '';
  private lastRequestPage: string = '';
  private retryNext: boolean = false;

  aboutToAppear(): void {
    if (this.mode === 1) {
      this.load();
    }
  }

  @Computed
  get rows(): Conversation[] {
    const word = this.query.trim().toLowerCase();
    return this.searched === word ? this.results : [];
  }

  private async load(next: boolean = false): Promise<void> {
    if (this.busy || (next && (this.mode !== 1 || !this.more))) {
      return;
    }
    this.retryNext = next;
    const api = this.session.api;
    const word = this.query.trim();
    this.error = '';
    this.busy = true;
    try {
      const rows: Conversation[] = [];
      if (this.mode === 1) {
        const page = next ? this.page + 1 : 1;
        const data = await api.friend.requestList.execute({ page: page, size: 30 });
        const signature = data.friendRequests.map(item => item.requestId).join(',');
        const visible = freshRows<FriendRequestListFriendRequestItem>(next ? this.requests : [],
          data.friendRequests.filter(item => item.ignore !== 1 && (!this.groupId ||
            (item.chatId === this.groupId && !item.agree && item.senderId !== this.session.accountId))), item => String(item.requestId));
        this.requests = next ? this.requests.concat(visible) : visible;
        this.page = page;
        this.more = !!signature && (!next || signature !== this.lastRequestPage) &&
          (data.total ? page * 30 < data.total : data.friendRequests.length === 30);
        this.lastRequestPage = signature;
      } else if (word) {
        const found = await api.search.home.execute({ word: word });
        for (const group of found.list) {
          for (const hit of group.list ?? []) {
            rows.push(conversation(hit.friendId, hit.friendType, hit.name || hit.nickname, hit.avatarUrl));
          }
        }
        this.results = freshRows<Conversation>([], rows.filter(item => !!item.chatId), item => item.chatType + ':' + item.chatId);
        this.searched = word.toLowerCase();
      }
    } catch (error) {
      this.error = actionError(this.session, error as Error, this.onExpired);
    } finally {
      this.busy = false;
    }
  }

  private async respond(id: number, choice: number): Promise<void> {
    if (this.busy) {
      return;
    }
    this.retryNext = false;
    this.busy = true;
    this.error = '';
    try {
      if (choice === 0) {
        await this.session.api.friend.ignoreApply.execute({ id: id, ignore: 1 });
      } else {
        if (this.groupId) {
          await this.session.api.group.agreeInvite.execute({ id: id, agree: choice });
        } else {
          await this.session.api.friend.agreeApply.execute({ id: id, agree: choice });
        }
        if (choice === 1) {
          this.onChanged();
        }
      }
      Motion.change(this.getUIContext(), () => {
        this.requests = this.requests.filter(item => item.requestId !== id);
      });
    } catch (error) {
      this.error = actionError(this.session, error as Error, this.onExpired);
    } finally {
      this.busy = false;
    }
  }

  @Builder
  requestRow(item: FriendRequestListFriendRequestItem) {
    Column({ space: 6 }) {
      Row({ space: 10 }) {
        Avatar({ name: item.senderNickname, url: item.senderAvatarUrl || item.groupAvatarUrl, avatarSize: 34 })
        Text(item.senderNickname + (item.groupName ? ' · ' + item.groupName : '')).fontWeight(FontWeight.Medium).layoutWeight(1)
      }
      Text(item.remark || item.createTimeText).fontSize(14).opacity(0.7)
      if (!item.agree && item.senderId !== this.session.accountId) {
        Row({ space: 6 }) {
          ActionIcon({ icon: $r('sys.symbol.checkmark'), label: '同意' }).onClick(() => { this.respond(item.requestId, 1); })
          ActionIcon({ icon: $r('sys.symbol.xmark'), label: '拒绝' }).onClick(() => { this.respond(item.requestId, 2); })
          ActionIcon({ icon: $r('sys.symbol.eye_slash'), label: '忽略' }).onClick(() => { this.respond(item.requestId, 0); })
        }.enabled(!this.busy)
      } else {
        Text(['等待处理', '已同意', '已拒绝', '已过期', '已解散'][item.agree] || '已处理').fontSize(Motion.caption).opacity(0.6)
      }
    }.alignItems(HorizontalAlign.Start).width('100%').padding(14).backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
  }

  build() {
    Column({ space: 10 }) {
      if (this.mode !== 1) {
        Search({ value: this.query, placeholder: '搜索用户、群聊、机器人' })
          .onChange((value: string) => { this.query = value; })
          .onSubmit(() => { if (this.mode === 2) { this.load(); } })
          .defaultFocus(this.mode === 2).searchButton(this.mode === 2 ? '搜索' : '').transition(Motion.reveal())
      }
      if (this.error) {
        Row() {
          Text(this.error).fontSize(14).fontColor($r('sys.color.ohos_id_color_warning')).layoutWeight(1)
          ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重试加载' }).onClick(() => { this.load(this.retryNext); })
        }
      }
      if (this.busy && !(this.mode === 1 ? this.requests.length : this.rows.length)) {
        LoadingRows({ label: '正在加载联系人' })
      } else if (!this.error && !(this.mode === 1 ? this.requests.length : this.rows.length) && !(this.mode === 1 && this.more)) {
        Text(this.mode === 2 && (!this.query.trim() || this.searched !== this.query.trim().toLowerCase()) ?
          '输入名称或云湖 ID 后搜索' : this.mode === 1 ? '暂无申请' : '暂无匹配结果')
          .width('100%').textAlign(TextAlign.Center).margin({ top: 40 }).opacity(0.6)
      } else if (this.mode === 1) {
        List({ space: 8, scroller: this.scroller }) {
          ForEach(this.requests, (item: FriendRequestListFriendRequestItem) => {
            ListItem() { this.requestRow(item) }.transition(Motion.reveal())
          }, (item: FriendRequestListFriendRequestItem) => String(item.requestId))
          if (this.busy) {
            ListItem() { LoadingProgress().width(28).height(28) }
          } else if (this.more && !this.error) {
            ListItem() {
              PageTail({ onNext: () => { this.load(true); } })
            }
          }
        }.layoutWeight(1).width('100%').contentEndOffset(this.endOffset)
      } else {
        List({ space: 8, scroller: this.scroller }) {
          Repeat<Conversation>(this.rows).each((row: RepeatItem<Conversation>) => {
            ListItem() {
              Row({ space: 12 }) {
                Avatar({ name: row.item.name, url: row.item.avatarUrl })
                  .onClick(() => { this.onDetail(row.item); })
                Column({ space: 4 }) {
                  Text(row.item.name).maxLines(1).fontSize(16)
                  Text((['', '用户', '群聊', '机器人'][row.item.chatType] || '') + ' · ' + row.item.chatId)
                    .fontSize(12).opacity(0.6)
                }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                ActionIcon({ icon: $r('sys.symbol.person'), label: '资料' }).onClick(() => { this.onDetail(row.item); })
              }.width('100%').padding({ top: 6, bottom: 6 })
            }.onClick(() => { this.onDetail(row.item); })
          }).key((item: Conversation) => item.chatType + ':' + item.chatId).virtualScroll()
        }.layoutWeight(1).width('100%').contentEndOffset(this.endOffset)
      }
    }.padding({ left: 16, right: 16 }).height('100%')
  }
}
