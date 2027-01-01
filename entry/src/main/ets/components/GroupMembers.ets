import type { Conversation, GroupListMemberGroupMember } from 'yhclient';
import { DetailViewModel, DetailTarget } from '../viewmodel/DetailViewModel';
import { actionError, freshRows } from '../viewmodel/Actions';
import { Avatar } from './Avatar';
import { ActionIcon } from './ActionIcon';
import { PageTail } from './PageTail';
import { Motion } from './Motion';

@ComponentV2
export struct GroupMembers {
  @Require @Param model: DetailViewModel;
  @Require @Param scroller: ListScroller;
  @Param invite: boolean = false;
  @Param endOffset: number = 0;
  @Event onMember: (target: DetailTarget) => void = () => {};
  @Local query: string = '';
  @Local members: GroupListMemberGroupMember[] = [];
  @Local invited: string[] = [];
  @Local busy: boolean = false;
  @Local error: string = '';
  @Local more: boolean = false;
  @Local total: number = 0;
  private disposed: boolean = false;
  private version: number = 0;
  private page: number = 0;
  private timer: number = -1;

  aboutToAppear(): void {
    if (!this.invite) {
      this.search('');
    }
  }

  aboutToDisappear(): void {
    this.disposed = true;
    this.version++;
    clearTimeout(this.timer);
  }

  @Computed
  get candidates(): Conversation[] {
    const word = this.query.trim().toLowerCase();
    return this.model.contacts.filter(item => (item.chatType === 1 || item.chatType === 3) &&
      (item.name.toLowerCase().includes(word) || item.chatId.includes(word)));
  }

  private search(word: string, delay: number = 0): void {
    this.query = word;
    this.model.notice = '';
    if (this.members.length || this.invite) {
      this.scroller.scrollToIndex(0);
    }
    if (this.invite) {
      return;
    }
    this.version++;
    clearTimeout(this.timer);
    this.members = [];
    this.page = 0;
    this.total = 0;
    this.more = false;
    this.busy = true;
    this.error = '';
    this.timer = setTimeout(() => { this.load(); }, delay);
  }

  private async load(): Promise<void> {
    clearTimeout(this.timer);
    const version = ++this.version;
    const page = this.page + 1;
    this.busy = true;
    this.error = '';
    try {
      const data = await this.model.session.api.group.listMember.execute({ groupId: this.model.target.id,
        memberName: this.query.trim(), page: page, size: 30 });
      if (version !== this.version || !this.model.session.isActive()) {
        return;
      }
      const fresh = freshRows<GroupListMemberGroupMember>(this.members, data.members, item => item.user?.userId || '');
      this.members = this.members.concat(fresh);
      this.page = page;
      this.total = data.membersTotal || this.members.length;
      this.more = fresh.length > 0 && (data.membersTotal ? page * 30 < data.membersTotal : data.members.length === 30);
    } catch (error) {
      if (version === this.version) {
        this.error = actionError(this.model.session, error as Error, this.model.expired);
      }
    } finally {
      if (version === this.version) {
        this.busy = false;
      }
    }
  }

  private manage(item: GroupListMemberGroupMember, seconds: number): void {
    const user = item.user;
    if (!user || !this.model.canManage || user.userId === this.model.session.accountId || item.userLevel !== 0) {
      return;
    }
    const groupId = this.model.target.id;
    const api = this.model.session.api.group;
    this.model.perform(async () => {
      if (seconds === -2) {
        await api.removeMember.execute({ groupId: groupId, userId: user.userId });
      } else {
        await api.gagMember.execute({ groupId: groupId, userId: user.userId, gag: seconds });
      }
      if (!this.disposed) {
        this.search(this.query);
      }
    }, seconds === -2 ? '已移出群聊' : seconds === 0 ? '已解除禁言' : '已禁言', seconds === -2);
  }

  private menu(item: GroupListMemberGroupMember): Array<MenuElement> {
    const options: MenuElement[] = [];
    if (item.isGagging) {
      options.push({ value: '解除禁言', action: () => { this.manage(item, 0); } });
    }
    const labels = ['10 分钟', '1 小时', '6 小时', '12 小时', '永久'];
    [600, 3600, 21600, 43200, -1].forEach((seconds: number, index: number) => {
      options.push({ value: '禁言 · ' + labels[index], action: () => { this.manage(item, seconds); } });
    });
    options.push({ value: '移出群聊', action: () => {
      this.getUIContext().showAlertDialog({ message: '将 ' + (item.user?.nickname || item.user?.userId) + ' 移出群聊？',
        primaryButton: { value: '取消', action: () => {} },
        secondaryButton: { value: '移出', action: () => { this.manage(item, -2); } } });
    } });
    return options;
  }

  private send(item: Conversation): void {
    const key = item.chatType + ':' + item.chatId;
    this.model.perform(async () => {
      await this.model.session.api.group.invite.execute({ groupId: this.model.target.id, chatId: item.chatId,
        chatType: item.chatType });
      this.invited = this.invited.concat(key);
    }, '已邀请 ' + item.name);
  }

  build() {
    Column({ space: 10 }) {
      Search({ value: this.query, placeholder: this.invite ? '搜索好友或机器人' : '搜索群成员' })
        .onChange((word: string) => { this.search(word, 280); }).onSubmit(() => { this.search(this.query); })
      Row() {
        Text(this.invite ? '可邀请 · ' + this.candidates.length : (this.query ? '搜索结果' : '全部成员') + ' · ' + this.total)
          .fontSize(14).opacity(0.65).layoutWeight(1)
        if (!this.invite) {
          ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '刷新成员' }).onClick(() => { this.search(this.query); })
        }
      }.width('100%')
      if (this.model.notice) {
        Text(this.model.notice).fontSize(14)
      }
      List({ scroller: this.scroller }) {
        if (this.invite) {
          Repeat<Conversation>(this.candidates).each((row: RepeatItem<Conversation>) => {
            ListItem() {
              Row({ space: 12 }) {
                Avatar({ name: row.item.name, url: row.item.avatarUrl, avatarSize: 42 })
                Column({ space: 4 }) {
                  Text(row.item.name).maxLines(1)
                  Text((row.item.chatType === 3 ? '机器人 · ' : '') + row.item.chatId).fontSize(13).opacity(0.6)
                }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                if (this.invited.includes(row.item.chatType + ':' + row.item.chatId)) {
                  Text('已邀请').fontSize(14).opacity(0.6)
                } else {
                  Button('邀请').buttonStyle(ButtonStyleMode.NORMAL).enabled(!this.model.busy)
                    .onClick(() => { this.send(row.item); })
                }
              }.width('100%').padding(10)
            }
          }).key((item: Conversation) => item.chatType + ':' + item.chatId).virtualScroll()
        } else {
          Repeat<GroupListMemberGroupMember>(this.members).each((row: RepeatItem<GroupListMemberGroupMember>) => {
            ListItem() {
              Row({ space: 10 }) {
                Avatar({ name: row.item.user?.nickname || '', url: row.item.user?.avatarUrl || '', avatarSize: 44 })
                Column({ space: 4 }) {
                  Text(row.item.user?.nickname || row.item.user?.userId || '').fontWeight(FontWeight.Medium).maxLines(1)
                  Text('ID ' + row.item.user?.userId + (row.item.isGagging ? ' · 禁言中' : '')).fontSize(13).opacity(0.6)
                }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                if (row.item.userLevel === 100 || row.item.userLevel === 2) {
                  Text(row.item.userLevel === 100 ? '群主' : '管理员').fontSize(12).padding(6).borderRadius(10)
                    .backgroundColor($r('app.color.accent_soft')).fontColor($r('sys.color.ohos_id_color_activated'))
                }
                if (row.item.user?.userId === this.model.session.accountId) {
                  Text('我').fontSize(13).opacity(0.6)
                } else if (this.model.canManage && !row.item.userLevel) {
                  ActionIcon({ icon: $r('sys.symbol.more'), label: '管理成员' }).enabled(!this.model.busy)
                    .bindMenu(this.menu(row.item))
                }
              }.width('100%').padding(10).onClick(() => {
                const user = row.item.user;
                if (user) {
                  this.onMember({ id: user.userId, type: 1, name: user.nickname, avatarUrl: user.avatarUrl });
                }
              })
            }
          }).key((item: GroupListMemberGroupMember) => item.user?.userId || '').virtualScroll()
        }
        if (this.busy) {
          ListItem() { LoadingProgress().width(28).height(28).margin(16) }
        } else if (this.error) {
          ListItem() { Button(this.error + ' · 重试').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.load(); }) }
        } else if (this.more) {
          ListItem() { PageTail({ onNext: () => { this.load(); } }) }
        } else if (!(this.invite ? this.candidates.length : this.members.length)) {
          ListItem() { Text('没有匹配的联系人').padding(24).opacity(0.6) }
        }
      }.width('100%').layoutWeight(1).contentEndOffset(this.endOffset).edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
      .backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
    }.width('100%').height('100%').padding({ left: 16, right: 16, top: 12 })
  }
}