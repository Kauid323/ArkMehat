import { PageLink } from './PageLink';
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
  @Local contacts: Conversation[] = [];
  @Local results: Conversation[] = [];
  @Local requests: FriendRequestListFriendRequestItem[] = [];
  @Local mode: number = 0;
  @Local page: number = 0;
  @Local more: boolean = false;
  @Local searched: string = '';
  @Local loaded: boolean = false;
  private lastRequestPage: string = '';
  private retryNext: boolean = false;

  aboutToAppear(): void {
    this.load();
  }

  @Computed
  get rows(): Conversation[] {
    const word = this.query.trim().toLowerCase();
    if (this.mode === 2) {
      return this.searched === word ? this.results : [];
    }
    return this.contacts.filter(item => (this.category === 0 || item.chatType === this.category) &&
      (item.name.toLowerCase().includes(word) || item.chatId.includes(word)));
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
      if (this.mode === 0) {
        const seen = new Set<string>();
        const book = await api.friend.addressBookList.execute({});
        for (const section of book.list) {
          for (const entry of section.list) {
            const key = section.chatType + ':' + entry.id;
            if (!entry.id || seen.has(key)) {
              continue;
            }
            seen.add(key);
            rows.push(conversation(entry.id, section.chatType, entry.name || entry.nickname, entry.avatarUrl));
          }
        }
        this.contacts = rows;
        this.loaded = true;
      } else if (this.mode === 1) {
        const page = next ? this.page + 1 : 1;
        const data = await api.friend.requestList.execute({ page: page, size: 30 });
        const signature = data.friendRequests.map(item => item.requestId).join(',');
        const visible = freshRows<FriendRequestListFriendRequestItem>(next ? this.requests : [],
          data.friendRequests.filter(item => item.ignore !== 1), item => String(item.requestId));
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
        await this.session.api.friend.agreeApply.execute({ id: id, agree: choice });
        this.loaded = false;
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

  private paths: NavPathStack = new NavPathStack();
  @Local category: number = 0;

  @Builder
  link(title: string, icon: Resource, type: number) {
    PageLink({ title: title, icon: icon,
      count: type >= 0 && this.loaded ? this.contacts.filter(item => !type || item.chatType === type).length : -1,
      onOpen: () => {
        this.category = type;
        this.query = '';
        this.error = '';
        this.mode = type === -1 ? 1 : type === -2 ? 2 : 0;
        this.paths.pushPath({ name: title });
        if (this.mode === 1 || (this.mode === 0 && !this.loaded)) {
          this.load();
        }
      } })
  }

  @Builder
  directory(name: string) {
    NavDestination() {
      Column({ space: 10 }) {
        if (this.mode !== 1) {
          Search({ value: this.query, placeholder: this.mode === 0 ? '筛选联系人' : '搜索用户、群聊、机器人' })
            .onChange((value: string) => { this.query = value; })
            .onSubmit(() => { if (this.mode === 2) { this.load(); } })
            .searchButton(this.mode === 2 ? '搜索' : '').transition(Motion.reveal())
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
          List({ space: 8 }) {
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
          List({ space: 8 }) {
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
              }.onClick(() => { this.mode === 0 ? this.onOpen(row.item) : this.onDetail(row.item); })
            }).key((item: Conversation) => item.chatType + ':' + item.chatId).virtualScroll()
          }.layoutWeight(1).width('100%').contentEndOffset(this.endOffset)
        }
      }.padding({ left: 16, right: 16 }).height('100%')
    }.title(name).backgroundColor($r('app.color.start_window_background'))
  }

  build() {
    Navigation(this.paths) {
      Scroll() {
        Column({ space: 8 }) {
          this.link('全局搜索', $r('sys.symbol.magnifyingglass'), -2)
          this.link('好友与入群申请', $r('sys.symbol.plus'), -1)
          Text('通讯录').fontSize(14).opacity(0.65).margin({ top: 14, left: 8 })
          this.link('好友', $r('sys.symbol.person'), 1)
          this.link('群聊', $r('sys.symbol.person_2'), 2)
          this.link('机器人', $r('sys.symbol.desktop'), 3)
          this.link('全部联系人', $r('sys.symbol.message'), 0)
          if (this.busy) {
            LoadingProgress().width(28).height(28)
          } else if (this.error && this.mode === 0) {
            Text(this.error).fontColor($r('sys.color.ohos_id_color_warning'))
          }
        }.alignItems(HorizontalAlign.Start).padding(16).width('100%').enabled(!this.busy)
      }.height('100%').width('100%').align(Alignment.Top)
    }.title('联系人').navDestination(this.directory)
    .menus([{ value: '刷新', icon: $r('sys.symbol.arrow_clockwise'), action: () => {
      if (!this.busy) {
        this.mode = 0;
        this.load();
      }
    } }])
    .mode(NavigationMode.Stack)
    .titleMode(NavigationTitleMode.Free)
    .backgroundColor($r('app.color.start_window_background'))
  }
}
