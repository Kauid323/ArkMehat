import type { GroupTagListResultListItem, GroupTagMembersGroupMember } from 'yhclient';
import { DetailViewModel } from '../viewmodel/DetailViewModel';
import { freshRows } from '../viewmodel/Actions';
import { ActionIcon } from './ActionIcon';
import { Avatar } from './Avatar';

@ComponentV2
export struct GroupTags {
  @Require @Param model: DetailViewModel;
  @Local tags: GroupTagListResultListItem[] = [];
  @Local members: GroupTagMembersGroupMember[] = [];
  @Local selected: number = 0;
  @Local name: string = '';
  @Local color: string = '#3975D7';
  @Local desc: string = '';
  @Local sort: string = '0';
  @Local user: string = '';
  @Local more: boolean = false;
  @Local moreTags: boolean = false;
  private memberPage: number = 0;
  private page: number = 0;

  aboutToAppear(): void {
    this.refresh();
  }

  private async loadTags(page: number): Promise<void> {
    const data = await this.model.session.api.groupTag.list.execute({ groupId: this.model.target.id, page: page, size: 30, tag: '' });
    const old: GroupTagListResultListItem[] = page === 1 ? [] : this.tags;
    const fresh = freshRows<GroupTagListResultListItem>(old, data.list ?? [], item => item.id ? String(item.id) : '');
    this.tags = old.concat(fresh);
    this.page = page;
    this.moreTags = fresh.length > 0 && data.list?.length === 30;
  }

  private refresh(page: number = 1): void {
    this.model.perform(async () => { await this.loadTags(page); }, '');
  }

  private async loadMembers(page: number): Promise<void> {
    const data = await this.model.session.api.groupTag.members.execute({ groupId: this.model.target.id,
      tagId: this.selected, page: page, size: 30 });
    const old: GroupTagMembersGroupMember[] = page === 1 ? [] : this.members;
    const fresh = freshRows<GroupTagMembersGroupMember>(old, data.members, item => item.user?.userId || '');
    this.members = old.concat(fresh);
    this.memberPage = page;
    this.more = fresh.length > 0 && (data.membersTotal ? page * 30 < data.membersTotal : data.members.length === 30);
  }

  private edit(tag?: GroupTagListResultListItem): void {
    this.selected = tag?.id ?? 0;
    this.name = tag?.tag ?? '';
    this.desc = tag?.desc ?? '';
    this.color = tag?.color || '#3975D7';
    this.sort = String(tag?.sort ?? 0);
    this.user = '';
    this.members = [];
    this.more = false;
    if (this.selected) {
      this.model.perform(async () => { await this.loadMembers(1); }, '');
    }
  }

  private save(remove: boolean): void {
    const api = this.model.session.api.groupTag;
    const groupId = this.model.target.id;
    this.model.perform(async () => {
      if (remove) {
        await api.delete.execute({ id: this.selected });
      } else if (this.selected) {
        await api.edit.execute({ id: this.selected, groupId: groupId, tag: this.name.trim(), desc: this.desc,
          color: this.color, sort: Number(this.sort) });
      } else {
        await api.create.execute({ groupId: groupId, tag: this.name.trim(), desc: this.desc,
          color: this.color, sort: Number(this.sort) });
      }
      this.edit();
      await this.loadTags(1);
    }, remove ? '已删除标签' : '已保存标签');
  }

  private assign(id: string, remove: boolean): void {
    const api = this.model.session.api.groupTag;
    this.model.perform(async () => {
      if (remove) {
        await api.relateCancel.execute({ tagGroupId: this.selected, userId: id });
      } else {
        await api.relate.execute({ tagGroupId: this.selected, userId: id });
      }
      this.user = '';
      await this.loadMembers(1);
    }, remove ? '已取消关联' : '已关联成员');
  }

  build() {
    Column({ space: 10 }) {
      Row() {
        Text(this.selected ? '编辑标签' : '新建标签').layoutWeight(1)
        if (this.selected) {
          Button('新建').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.edit(); })
        }
        ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '刷新标签' }).onClick(() => { this.refresh(); })
      }.width('100%')
      TextInput({ text: this.name, placeholder: '标签名称' }).onChange((value: string) => { this.name = value; })
      TextInput({ text: this.desc, placeholder: '描述（选填）' }).onChange((value: string) => { this.desc = value; })
      Row({ space: 6 }) {
        TextInput({ text: this.color, placeholder: '#RRGGBB' }).layoutWeight(2).accessibilityText('标签颜色')
          .onChange((value: string) => { this.color = value; })
        Text('排序')
        TextInput({ text: this.sort }).layoutWeight(1).type(InputType.Number).onChange((value: string) => { this.sort = value; })
      }
      Row({ space: 10 }) {
        Button('保存标签').layoutWeight(1).enabled(!!this.name.trim() && /^#[0-9a-fA-F]{6}$/.test(this.color) && /^\d+$/.test(this.sort))
          .onClick(() => { this.save(false); })
        if (this.selected) {
          Button('删除').role(ButtonRole.ERROR).buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => {
            this.getUIContext().showAlertDialog({ message: '确认删除当前标签？', primaryButton: { value: '取消', action: () => {} },
              secondaryButton: { value: '删除', action: () => { this.save(true); } } });
          })
        }
      }
      Divider()
      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.tags, (tag: GroupTagListResultListItem) => {
          Button(tag.tag || '').margin(4).buttonStyle(ButtonStyleMode.NORMAL).fontColor(tag.color || Color.Blue)
            .onClick(() => { this.edit(tag); })
        })
      }
      if (this.moreTags) {
        Button('加载更多标签').onClick(() => { this.refresh(this.page + 1); })
      }
      if (this.selected) {
        Row({ space: 8 }) {
          TextInput({ text: this.user, placeholder: '群成员云湖 ID' }).layoutWeight(1).onChange((value: string) => { this.user = value; })
          Button('关联').enabled(!!this.user.trim()).onClick(() => { this.assign(this.user.trim(), false); })
        }
        ForEach(this.members, (member: GroupTagMembersGroupMember) => {
          Row({ space: 8 }) {
            Avatar({ name: member.user?.nickname || '', url: member.user?.avatarUrl || '' })
            Text(member.user?.nickname || member.user?.userId || '').layoutWeight(1)
            Button('取消关联').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.assign(member.user?.userId || '', true); })
          }.width('100%')
        }, (member: GroupTagMembersGroupMember) => member.user?.userId || '')
        if (this.more) {
          Button('加载更多成员').onClick(() => {
            this.model.perform(async () => { await this.loadMembers(this.memberPage + 1); }, '');
          })
        }
      }
    }.width('100%')
  }
}