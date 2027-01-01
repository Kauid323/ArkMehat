import { common } from '@kit.AbilityKit';
import type { GroupDetail, GroupEditGroupRequest, UploadSource } from 'yhclient';
import { AttachmentAction, selectAttachment, Selection, withAttachment } from '../storage/AttachmentPicker';
import { DetailViewModel } from '../viewmodel/DetailViewModel';
import { Avatar } from './Avatar';
import { PageLink } from './PageLink';
import { GroupTags } from './GroupTags';
import { GroupBots } from './GroupBots';

interface MessageKind {
  code: string;
  label: string;
}

const KINDS: MessageKind[] = [
  { code: '1', label: '文本' }, { code: '2', label: '图片' }, { code: '3', label: 'Markdown' },
  { code: '4', label: '文件' }, { code: '6', label: '帖子' }, { code: '7', label: '表情' },
  { code: '8', label: 'HTML' }, { code: '10', label: '视频' }, { code: '11', label: '语音' },
  { code: '13', label: '语音通话' }
];

@ComponentV2
export struct GroupSettings {
  @Require @Param model: DetailViewModel;
  @Require @Param group: GroupDetail;
  @Require @Param mode: string;
  @Event onOpen: (mode: string) => void = () => {};
  @Local name: string = '';
  @Local intro: string = '';
  @Local picture: Selection | undefined = undefined;
  @Local category: string = '';
  @Local categoryId: number = 0;
  @Local options: SelectOption[] = [];
  private ids: number[] = [];
  @Local agree: boolean = false;
  @Local history: boolean = false;
  @Local hidden: boolean = false;
  @Local hideMembers: boolean = false;
  @Local limits: string[] = [];
  @Local keyword: string = '';
  @Local shop: number = -1;

  aboutToAppear(): void {
    const group = this.group;
    this.name = group.name;
    this.intro = group.introduction;
    this.category = group.category;
    this.categoryId = group.categoryId;
    this.agree = group.alwaysAgree === 1;
    this.history = group.readHistory === 1;
    this.hidden = group.private === 1;
    this.hideMembers = group.hideMember === 1;
    this.limits = group.msgTypeLimit.split(',').filter((code: string) => !!code);
    this.keyword = group.keyword;
    if (this.mode === '群资料') {
      this.categories();
    }
  }

  private async categories(): Promise<void> {
    try {
      const data = await this.model.session.api.group.category.execute();
      const options: SelectOption[] = [];
      for (const parent of data.category ?? []) {
        if (!parent.subItems?.length && parent.name && parent.id) {
          options.push({ value: parent.name });
          this.ids.push(parent.id);
        }
        for (const item of parent.subItems ?? []) {
          if (item.name && item.id) {
            options.push({ value: item.name });
            this.ids.push(item.id);
          }
        }
      }
      this.options = options;
    } catch (_) {
      this.model.notice = '分类加载失败，将保留原分类';
    }
  }

  private async avatar(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const selected = await selectAttachment(context, AttachmentAction.Picture);
      if (selected) {
        this.picture = selected;
      }
    } catch (_) {
      this.model.notice = '无法选择图片';
    }
  }

  private save(): void {
    const original = this.group;
    const profile = this.mode === '群资料';
    const api = this.model.session.api;
    this.model.perform(async () => {
      let avatar = original.avatarUrl;
      if (profile && this.picture) {
        const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
        await withAttachment(this.picture, context.cacheDir, async (source: UploadSource): Promise<void> => {
          avatar = (await api.media.upload.execute(source)).imageUrl;
        });
      }
      // edit-group replaces the entire record. Merge only the controls changed on this page.
      const group = await api.group.info.execute(original.id);
      if (group.id !== original.id || !this.model.canManage) {
        throw new Error('无法确认群资料');
      }
      const request: GroupEditGroupRequest = {
        chatId: group.id, name: profile && this.name !== original.name ? this.name.trim() : group.name,
        introduction: profile && this.intro !== original.introduction ? this.intro : group.introduction,
        avatarUrl: profile && this.picture ? avatar : group.avatarUrl,
        category: profile && this.categoryId !== original.categoryId ? this.category : group.category,
        categoryId: profile && this.categoryId !== original.categoryId ? this.categoryId : group.categoryId,
        alwaysAgree: profile || this.agree === (original.alwaysAgree === 1) ? group.alwaysAgree : Number(this.agree),
        readHistory: profile || this.history === (original.readHistory === 1) ? group.readHistory : Number(this.history),
        private: profile || this.hidden === (original.private === 1) ? group.private : Number(this.hidden),
        hideMember: profile || this.hideMembers === (original.hideMember === 1) ? group.hideMember : Number(this.hideMembers), blockFriends: group.blockFriends
      };
      await api.group.editGroup.execute(request);
      this.picture = undefined;
      this.model.onBookChanged();
    }, '已保存' + this.mode, true);
  }

  private expiration(days: number): void {
    if (days === this.group.autoDeleteMessage) {
      return;
    }
    this.getUIContext().showAlertDialog({ message: days ? '确认自动删除超过 ' + days + ' 天的群消息？' : '关闭消息自动删除？',
      primaryButton: { value: '取消', action: () => {} },
      secondaryButton: { value: '确定', action: () => {
        this.model.perform(async () => {
          await this.model.session.api.group.editAutoDeleteMessage.execute({ groupId: this.group.id, autoDeleteMessage: days });
        }, '已更新消息保留时间', true);
      } } });
  }

  @Builder
  toggle(label: string, value: boolean, change: (value: boolean) => void) {
    Row({ space: 12 }) {
      Text(label).layoutWeight(1)
      Toggle({ type: ToggleType.Switch, isOn: value }).accessibilityText(label).onChange(change)
    }.width('100%').constraintSize({ minHeight: 50 })
  }

  @Builder
  links() {
    PageLink({ title: '群资料', icon: $r('sys.symbol.square_and_pencil'), onOpen: () => { this.onOpen('群资料'); } })
    PageLink({ title: '入群与隐私', icon: $r('sys.symbol.eye'), onOpen: () => { this.onOpen('入群与隐私'); } })
    PageLink({ title: '入群申请', icon: $r('sys.symbol.person_badge_plus'), onOpen: () => { this.onOpen('入群申请'); } })
    PageLink({ title: '消息限制', icon: $r('sys.symbol.message'), onOpen: () => { this.onOpen('消息限制'); } })
    PageLink({ title: '成员标签', icon: $r('sys.symbol.star'), onOpen: () => { this.onOpen('成员标签'); } })
    PageLink({ title: '群机器人', icon: $r('sys.symbol.desktop'), onOpen: () => { this.onOpen('群机器人'); } })
    if (this.model.owner) {
      PageLink({ title: '群主设置', icon: $r('sys.symbol.gearshape'), onOpen: () => { this.onOpen('群主设置'); } })
      Button('解散群聊').role(ButtonRole.ERROR).buttonStyle(ButtonStyleMode.TEXTUAL).width('100%')
        .onClick(() => {
          this.getUIContext().showAlertDialog({ title: '解散「' + this.group.name + '」？', message: '所有成员将被移出，此操作无法撤销。',
            primaryButton: { value: '取消', action: () => {} },
            secondaryButton: { value: '确认解散', action: () => { this.model.run('dismiss'); } } });
        })
    }
  }

  @Builder
  profile() {
    Column({ space: 8 }) {
      if (this.picture) {
        Image(this.picture.uri).width(76).height(76).borderRadius(38).objectFit(ImageFit.Cover)
      } else {
        Avatar({ name: this.group.name, url: this.group.avatarUrl, avatarSize: 76 })
      }
      Button('更换群头像').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.avatar(); })
    }.width('100%')
    TextInput({ text: this.name, placeholder: '群名称' }).onChange((value: string) => { this.name = value; })
    TextArea({ text: this.intro, placeholder: '群简介' }).height(120).onChange((value: string) => { this.intro = value; })
    Row() {
      Text('群分类').layoutWeight(1)
      Select(this.options).value(this.category || '选择分类').enabled(this.options.length > 0)
        .onSelect((index: number, value: string) => { this.category = value; this.categoryId = this.ids[index]; })
    }.width('100%')
    Button('保存').width('100%').enabled(!!this.name.trim()).onClick(() => { this.save(); })
  }

  @Builder
  ownerSettings() {
    this.toggle('加入群推荐', this.group.recommended === 1, (value: boolean) => {
      this.model.perform(async () => {
        await this.model.session.api.group.switch.execute({ groupId: this.group.id, hide: value ? 0 : 1 });
      }, '已更新群推荐', true);
    })
    this.toggle('允许成员上传群文件', !this.group.stopMemberUploadGroupFile, (value: boolean) => {
      this.model.perform(async () => {
        await this.model.session.api.group.editStopMemberUploadGroupFile.execute({ groupId: this.group.id,
          stopMemberUploadGroupFile: value ? 0 : 1 });
      }, '已更新群文件权限', true);
    })
    Divider()
    Text('消息保留时间').width('100%')
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach([0, 90, 365, 730], (days: number) => {
        Button(days ? days + ' 天' : '永久').margin(4)
          .buttonStyle(this.group.autoDeleteMessage === days ? ButtonStyleMode.EMPHASIZED : ButtonStyleMode.NORMAL)
          .onClick(() => { this.expiration(days); })
      })
    }
    Divider()
    Text('群口令 · 需群主开通 VIP').width('100%')
    Row({ space: 8 }) {
      TextInput({ text: this.keyword, placeholder: '输入群口令' }).layoutWeight(1)
        .onChange((value: string) => { this.keyword = value; })
      Button('保存').onClick(() => {
        this.model.perform(async () => {
          await this.model.session.api.group.editGroupKeyword.execute({ groupId: this.group.id, keyword: this.keyword.trim() });
        }, '已更新群口令', true);
      })
    }
    Row() {
      Text('商城入口').layoutWeight(1)
      Select([{ value: '关闭' }, { value: '功能面板' }, { value: '悬浮' }]).selected(this.shop)
        .value(['关闭', '功能面板', '悬浮'][this.shop] || '设置位置').onSelect((index: number) => {
          this.model.perform(async () => {
            await this.model.session.api.group.editShopEntry.execute({ groupId: this.group.id, entryPosition: index });
            this.shop = index;
          }, '已设置商城入口');
        })
    }.width('100%')
  }

  build() {
    Column({ space: 10 }) {
      if (this.mode === '群管理') {
        this.links()
      } else if (this.mode === '群资料') {
        this.profile()
      } else if (this.mode === '入群与隐私') {
        this.toggle('入群免审核', this.agree, (value: boolean) => { this.agree = value; })
        this.toggle('新成员可查看历史消息', this.history, (value: boolean) => { this.history = value; })
        this.toggle('私有群聊', this.hidden, (value: boolean) => { this.hidden = value; })
        this.toggle('隐藏群成员', this.hideMembers, (value: boolean) => { this.hideMembers = value; })
        Button('保存').width('100%').onClick(() => { this.save(); })
      } else if (this.mode === '消息限制') {
        Text('开启后，群成员将无法发送对应类型的消息。').fontSize(14).opacity(0.65)
        ForEach(KINDS, (kind: MessageKind) => {
          this.toggle(kind.label, this.limits.includes(kind.code), (value: boolean) => {
            this.limits = this.limits.filter(code => code !== kind.code);
            if (value) {
              this.limits = this.limits.concat(kind.code);
            }
          })
        })
        Button('保存').width('100%').onClick(() => {
          this.model.perform(async () => {
            await this.model.session.api.group.msgTypeLimit.execute({ groupId: this.group.id, type: this.limits.join(',') });
          }, '已保存消息限制', true);
        })
      } else if (this.mode === '群主设置' && this.model.owner) {
        this.ownerSettings()
      } else if (this.mode === '成员标签') {
        GroupTags({ model: this.model })
      } else if (this.mode === '群机器人') {
        GroupBots({ model: this.model, onInvite: () => { this.onOpen('invite'); } })
      }
    }.width('100%').enabled(!this.model.busy)
  }
}