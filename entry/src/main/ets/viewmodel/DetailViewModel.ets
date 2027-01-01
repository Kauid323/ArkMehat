import { actionError } from './Actions';
import type { Conversation, GroupDetail, UserMedalMedal } from 'yhclient';
import { addressBook } from './ContactIndex';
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
  @Trace owner: boolean = false;
  @Trace admin: boolean = false;
  readonly session: SessionScope;
  onBookChanged: () => void = () => {};
  readonly expired: () => void;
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

  @Trace contacts: Conversation[] = [];
  @Trace bookReady: boolean = false;
  @Trace bookError: string = '';
  @Trace applied: boolean = false;
  @Trace group: GroupDetail | undefined = undefined;
  @Trace medals: UserMedalMedal[] = [];
  @Trace closed: boolean = false;

  get self(): boolean {
    return this.target.type === 1 && this.target.id === this.session.accountId;
  }

  get known(): boolean {
    return this.contacts.some(item => item.chatType === this.target.type && item.chatId === this.target.id);
  }

  get canManage(): boolean {
    return !!this.group && this.known && !this.closed && (this.owner || this.admin);
  }

  async loadBook(): Promise<void> {
    const generation = this.generation;
    this.bookError = '';
    try {
      const rows = await addressBook(this.session);
      if (this.session.isActive() && generation === this.session.generation()) {
        this.contacts = rows;
        this.bookReady = true;
      }
    } catch (error) {
      this.bookReady = false;
      this.bookError = actionError(this.session, error as Error, this.expired);
    }
  }

  async perform(task: () => Promise<void>, message: string, refresh: boolean = false): Promise<void> {
    const request = this.request;
    if (this.busy || !this.current(request) || this.closed) {
      return;
    }
    this.busy = true;
    this.notice = '';
    try {
      await task();
      if (this.current(request)) {
        if (message) {
          this.notice = message;
        }
        if (refresh) {
          await this.load();
        }
      }
    } catch (error) {
      if (this.current(request)) {
        this.notice = actionError(this.session, error as Error, this.expired);
      }
    } finally {
      this.busy = false;
    }
  }

  async run(action: string, text: string = ''): Promise<void> {
    if (!this.bookReady || this.self || this.closed) {
      return;
    }
    const api = this.session.api;
    const id = this.target.id;
    const type = this.target.type;
    if (action === 'apply' && !this.known && !this.applied) {
      await this.perform(async () => {
        await api.friend.apply.execute({ chatId: id, chatType: type, remark: text.trim() });
        this.applied = true;
        await this.loadBook();
        this.onBookChanged();
      }, '申请已发送');
    } else if (this.known && (action === 'delete' || action === 'dismiss')) {
      if (type === 2 && (!this.group || this.owner !== (action === 'dismiss'))) {
        return;
      }
      await this.perform(async () => {
        if (action === 'dismiss' && type === 2) {
          await api.group.dismissGroup.execute({ groupId: id });
          this.closed = true;
        } else {
          await api.friend.deleteFriend.execute({ chatId: id, chatType: type });
        }
        this.contacts = this.contacts.filter(item => item.chatId !== id || item.chatType !== type);
        this.applied = false;
        this.onBookChanged();
      }, action === 'dismiss' ? '群聊已解散' : type === 2 ? '已退出群聊' : '已删除联系人');
    } else if (this.known && type === 2 && action === 'nickname') {
      await this.perform(async () => {
        await api.group.editMyGroupNickname.execute({ groupId: id, nickname: text.trim() });
      }, '已修改群昵称', true);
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
        if (!this.current(request) || profileId !== id) {
          throw new Error('群资料不匹配');
        }
        this.group = group;
        this.owner = group.level === 100 || group.ownerId === this.session.accountId;
        this.admin = group.level === 2;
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
        if (this.current(request) && profileId === id) {
          this.medals = user.medals.sort((a: UserMedalMedal, b: UserMedalMedal) => a.sort - b.sort);
        }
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
