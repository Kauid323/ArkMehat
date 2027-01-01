import type { GroupBotListBot } from 'yhclient';
import { DetailViewModel } from '../viewmodel/DetailViewModel';
import { Avatar } from './Avatar';
import { ActionIcon } from './ActionIcon';

@ComponentV2
export struct GroupBots {
  @Require @Param model: DetailViewModel;
  @Event onInvite: () => void = () => {};
  @Local bots: GroupBotListBot[] = [];
  @Local editing: string = '';
  @Local permissions: number[] = [];
  @Local loaded: boolean = false;

  aboutToAppear(): void {
    this.load();
  }

  private load(): void {
    this.model.perform(async () => {
      this.editing = '';
      this.bots = (await this.model.session.api.group.botList.execute({ groupId: this.model.target.id })).bot;
      this.loaded = true;
    }, '');
  }

  private remove(bot: GroupBotListBot): void {
    this.getUIContext().showAlertDialog({ message: '将 ' + bot.botName + ' 移出群聊？',
      primaryButton: { value: '取消', action: () => {} },
      secondaryButton: { value: '移出', action: () => {
        this.model.perform(async () => {
          await this.model.session.api.group.removeBot.execute({ groupId: this.model.target.id, botId: bot.botId });
          this.bots = this.bots.filter(item => item.botId !== bot.botId);
        }, '已移出机器人');
      } } });
  }

  private edit(id: string): void {
    if (this.editing === id) {
      this.editing = '';
      return;
    }
    this.editing = '';
    this.model.perform(async () => {
      const data = await this.model.session.api.bot.groupPermissionGet.execute({
        groupId: this.model.target.id, botId: id
      });
      const flags = [data.allowEditGroupInfo, data.allowGagMember, data.allowRemoveMember, data.allowGroupTagManage];
      if (flags.some(flag => flag !== 0 && flag !== 1)) {
        this.model.notice = '权限数据不完整，请重新读取';
        return;
      }
      this.permissions = [0, 1, 2, 3].filter(index => flags[index] === 1);
      this.editing = id;
    }, '');
  }

  private apply(): void {
    this.model.perform(async () => {
      await this.model.session.api.bot.groupPermissionEdit.execute({ groupId: this.model.target.id, botId: this.editing,
        allowEditGroupInfo: Number(this.permissions.includes(0)), allowGagMember: Number(this.permissions.includes(1)),
        allowRemoveMember: Number(this.permissions.includes(2)), allowGroupTagManage: Number(this.permissions.includes(3)) });
      this.editing = '';
    }, '已更新机器人权限');
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Button('邀请机器人').buttonStyle(ButtonStyleMode.NORMAL).onClick(() => { this.onInvite(); })
        Blank()
        ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '刷新机器人' }).onClick(() => { this.load(); })
      }.width('100%')
      if (this.loaded && !this.bots.length) {
        Text('暂无群机器人').opacity(0.6)
      }
      ForEach(this.bots, (bot: GroupBotListBot) => {
        Column({ space: 8 }) {
          Row({ space: 10 }) {
            Avatar({ name: bot.botName, url: bot.botAvatar })
            Text(bot.botName).layoutWeight(1)
            Button('权限').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => {
              this.edit(bot.botId);
            })
            ActionIcon({ icon: $r('sys.symbol.trash'), label: '移出机器人' }).onClick(() => { this.remove(bot); })
          }.width('100%')
          if (this.editing === bot.botId) {
            Text('勾选允许机器人执行的操作。').fontSize(14).opacity(0.7)
            ForEach(['编辑群资料', '禁言成员', '移出成员', '管理标签'], (label: string, index: number) => {
              Row() {
                Text(label).layoutWeight(1)
                Checkbox().select(this.permissions.includes(index)).accessibilityText(label).onChange((value: boolean) => {
                  this.permissions = this.permissions.filter(item => item !== index);
                  if (value) {
                    this.permissions = this.permissions.concat(index);
                  }
                })
              }.width('100%')
            })
            Button('保存权限').onClick(() => { this.apply(); })
          }
        }.width('100%')
      }, (bot: GroupBotListBot) => bot.botId)
    }.width('100%')
  }
}