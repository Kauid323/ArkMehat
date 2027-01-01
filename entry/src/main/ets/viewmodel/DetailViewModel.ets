import { freshRows, actionError } from './Actions';
import type { GroupListMemberGroupMember } from 'yhclient';
import { ApiError, ApiErrorKind } from 'yhclient';
import type { SessionScope } from 'yhclient';

export interface DetailTarget {
  id: string;
  type: number;
  name: string;
  avatarUrl: string;
}

export interface DetailRow {
  label: string;
  value: string;
}

@ObservedV2
export class DetailViewModel {
  readonly target: DetailTarget;
  readonly kind: string;
  @Trace name: string;
  @Trace avatarUrl: string;
  @Trace introduction: string = '';
  @Trace rows: DetailRow[] = [];
  @Trace loading: boolean = false;
  @Trace error: string = '';
  @Trace busy: boolean = false;
  @Trace notice: string = '';
  @Trace members: GroupListMemberGroupMember[] = [];
  @Trace more: boolean = false;
  @Trace memberRetry: string = '';
  @Trace owner: boolean = false;
  @Trace admin: boolean = false;
  @Trace memberSearch: string = '';
  private page: number = 0;
  private keyword: string = '';
  private readonly session: SessionScope;
  private readonly expired: () => void;
  private readonly generation: number;
  private request: number = 0;

  constructor(session: SessionScope, target: DetailTarget, expired: () => void) {
    this.session = session;
    this.generation = session.generation();
    this.expired = expired;
    this.target = target;
    this.name = target.name;
    this.avatarUrl = target.avatarUrl;
    this.kind = target.type === 2 ? '群聊' : target.type === 3 ? '机器人' : '用户';
  }

  cancel(): void {
    this.request++;
    this.loading = false;
  }

  private current(request: number): boolean {
    return request === this.request && this.session.isActive() && this.generation === this.session.generation();
  }

  async run(action: string, text: string = ''): Promise<void> {
    if (this.busy || !this.session.isActive() || (action === 'more' && !this.more)) {
      return;
    }
    const api = this.session.api;
    const id = this.target.id;
    this.busy = true;
    this.notice = '';
    try {
      if (action === 'apply') {
        await api.friend.apply.execute({ chatId: id, chatType: this.target.type, remark: text.trim() });
        this.notice = '申请已发送';
      } else if (action === 'delete') {
        await api.friend.deleteFriend.execute({ chatId: id, chatType: this.target.type });
        this.notice = '已删除联系人';
      } else if (action === 'invite') {
        await api.group.invite.execute({ groupId: id, chatId: text.trim(), chatType: 1 });
        this.notice = '已邀请好友';
      } else if (action === 'nickname') {
        await api.group.editMyGroupNickname.execute({ groupId: id, nickname: text.trim() });
        this.notice = '已修改群昵称';
        await this.load();
      } else if (action === 'members' || action === 'more') {
        this.memberRetry = '';
        const page = action === 'more' ? this.page + 1 : 1;
        const word = page === 1 ? this.memberSearch.trim() : this.keyword;
        const data = await api.group.listMember.execute({ groupId: id, memberName: word, page: page, size: 30 });
        this.page = page;
        this.keyword = word;
        const fresh = freshRows<GroupListMemberGroupMember>(page === 1 ? [] : this.members, data.members,
          item => item.user?.userId || '');
        this.members = page === 1 ? fresh : this.members.concat(fresh);
        this.more = fresh.length > 0 && (data.membersTotal ? page * 30 < data.membersTotal : data.members.length === 30);
        if (!this.members.length) {
          this.notice = '未找到成员';
        }
        if (data.members.some(item => item.user?.userId === this.session.accountId && item.userLevel >= 2)) {
          this.admin = true;
        }
      } else if ((this.owner || this.admin) && text && text !== this.session.accountId) {
        if (action === 'remove') {
          await api.group.removeMember.execute({ groupId: id, userId: text });
          this.members = this.members.filter(item => item.user?.userId !== text);
          this.notice = '已移出群聊';
        } else {
          await api.group.gagMember.execute({ groupId: id, userId: text, gag: action === 'mute' ? 600 : 0 });
          this.notice = action === 'mute' ? '已禁言 10 分钟' : '已解除禁言';
        }
      }
    } catch (error) {
      if (action === 'members' || action === 'more') {
        this.memberRetry = action;
      }
      this.notice = actionError(this.session, error as Error, this.expired);
    } finally {
      this.busy = false;
    }
  }

  async load(): Promise<void> {
    if (this.loading || !this.session.isActive()) {
      return;
    }
    const request = ++this.request;
    this.loading = true;
    this.error = '';
    const api = this.session.api;
    const id = this.target.id;
    const rows: DetailRow[] = [];
    try {
      let profileId = '';
      let name = '';
      let avatar = '';
      let introduction = '';
      if (this.target.type === 2) {
        const group = await api.group.info.execute(id);
        profileId = group.id;
        this.owner = group.ownerId === this.session.accountId;
        name = group.name;
        avatar = group.avatarUrl;
        introduction = group.introduction;
        rows.push({ label: '群成员', value: group.members + ' 人' });
        rows.push({ label: '群主 ID', value: group.ownerId });
        rows.push({ label: '群分类', value: group.category });
        rows.push({ label: '我的群昵称', value: group.nickname });
      } else if (this.target.type === 3) {
        const bot = await api.bot.botInfo.execute(id);
        profileId = bot.id;
        name = bot.name;
        avatar = bot.avatarUrl;
        introduction = bot.introduction;
        rows.push({ label: '状态', value: bot.stopped ? '已停用' : '已启用' });
        rows.push({ label: '使用人数', value: bot.users + ' 人' });
        rows.push({ label: '创建者 ID', value: bot.creatorId });
      } else {
        const user = await api.user.getUser.execute(id);
        profileId = user.id;
        name = user.name;
        avatar = user.avatarUrl;
        introduction = user.introduction;
        rows.push({ label: '备注', value: user.remark });
        rows.push({ label: '注册时间', value: user.registered });
        rows.push({ label: '上次活跃', value: user.lastActive });
        rows.push({ label: '在线天数', value: user.onlineDays + ' 天' });
        rows.push({ label: '连续在线', value: user.streak + ' 天' });
      }
      if (!this.current(request)) {
        return;
      }
      if (profileId !== id) {
        this.error = '返回的资料与当前会话不匹配';
        return;
      }
      this.name = name || this.target.name;
      this.avatarUrl = avatar || this.target.avatarUrl;
      this.introduction = introduction;
      this.rows = rows.filter((row: DetailRow) => !!row.value);
    } catch (error) {
      if (this.current(request)) {
        if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
          this.expired();
        } else {
          this.error = error instanceof ApiError ? error.message : '暂时无法获取资料';
        }
      }
    } finally {
      if (this.current(request)) {
        this.loading = false;
      }
    }
  }
}
