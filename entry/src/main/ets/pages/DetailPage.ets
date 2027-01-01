import { ActionIcon } from '../components/ActionIcon';
import { PageTail } from '../components/PageTail';
import { Portrait } from '../components/Portrait';
import { Motion } from '../components/Motion';
import type { GroupListMemberGroupMember } from 'yhclient';
import { Avatar } from '../components/Avatar';
import { DetailViewModel } from '../viewmodel/DetailViewModel';
import type { DetailRow } from '../viewmodel/DetailViewModel';

@ComponentV2
export struct DetailPage {
  @Require @Param model: DetailViewModel;
  @Event onChat: () => void = () => {};
  @Local input: string = '';
  @Local mode: string = '';
  @Consumer() statusInset: number = 0;
  @Consumer() bottomInset: number = 0;

  aboutToAppear(): void {
    this.model.load();
  }

  aboutToDisappear(): void {
    this.model.cancel();
  }

  @Builder
  field(label: string, value: string) {
    Row({ space: 16 }) {
      Text(label).fontSize(14).opacity(0.65)
      Text(value).fontSize(Motion.body).textAlign(TextAlign.End).layoutWeight(1).copyOption(CopyOptions.LocalDevice)
    }.width('100%').constraintSize({ minHeight: 46 }).padding({ top: 8, bottom: 8 })
  }

  private switchMode(mode: string): void {
    this.input = '';
    this.model.notice = '';
    Motion.change(this.getUIContext(), () => { this.mode = mode; });
    if (mode === 'members') {
      this.model.run('members');
    }
  }

  private confirm(title: string, action: string, id: string): void {
    this.getUIContext().showAlertDialog({ message: title,
      primaryButton: { value: '取消', action: () => {} },
      secondaryButton: { value: '确定', action: () => { this.model.run(action, id); } } });
  }

  @Builder
  member(item: GroupListMemberGroupMember) {
    Row({ space: 10 }) {
      Avatar({ url: item.user?.avatarUrl || '', name: item.user?.nickname || '', avatarSize: 32 })
      Text(item.user?.nickname || item.user?.userId || '').layoutWeight(1).maxLines(1)
      if (item.userLevel > 0) {
        Text(item.userLevel === 100 ? '群主' : '管理员').fontSize(12).opacity(0.65)
      } else if (this.model.owner || this.model.admin) {
        ActionIcon({ icon: $r('sys.symbol.more'), label: '管理' }).bindMenu([
          { value: '禁言 10 分钟', action: () => { this.model.run('mute', item.user?.userId || ''); } },
          { value: '解除禁言', action: () => { this.model.run('unmute', item.user?.userId || ''); } },
          { value: '移出群聊', action: () => { this.confirm('移出 ' + item.user?.nickname + '？', 'remove', item.user?.userId || ''); } }
        ])
      }
    }.width('100%').constraintSize({ minHeight: 48 }).transition(Motion.reveal())
  }

  @Builder
  operations() {
    Column({ space: 10 }) {
      Row({ space: 8 }) {
        ActionIcon({ icon: $r('sys.symbol.message'), label: '发消息' }).onClick(() => { this.onChat(); })
        Button(this.model.target.type === 2 ? '申请入群' : '申请添加').layoutWeight(1)
          .buttonStyle(ButtonStyleMode.NORMAL).onClick(() => { this.switchMode('apply'); })
      }.width('100%')
      if (this.model.target.type === 2) {
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
          ActionIcon({ icon: $r('sys.symbol.person_2'), label: '群成员' }).onClick(() => { this.switchMode('members'); })
          ActionIcon({ icon: $r('sys.symbol.plus'), label: '邀请好友' }).onClick(() => { this.switchMode('invite'); })
          ActionIcon({ icon: $r('sys.symbol.square_and_pencil'), label: '修改群昵称' }).onClick(() => { this.switchMode('nickname'); })
        }
      } else {
        ActionIcon({ icon: $r('sys.symbol.trash'), label: '删除联系人' })
          .onClick(() => { this.confirm('删除联系人 ' + this.model.name + '？', 'delete', ''); })
      }
      if (this.model.notice) {
        Text(this.model.notice).fontSize(14).transition(Motion.reveal())
      }
      if (this.mode === 'members') {
        Search({ value: this.model.memberSearch, placeholder: '查找群成员' }).searchButton('查找')
          .onChange((s: string) => { this.model.memberSearch = s; }).onSubmit(() => { this.model.run('members'); })
        ForEach(this.model.members, (item: GroupListMemberGroupMember) => { this.member(item) })
        if (this.model.memberRetry && !this.model.busy) {
          ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重试加载群成员' })
            .onClick(() => { this.model.run(this.model.memberRetry); })
        } else if (this.model.more && !this.model.busy) {
          PageTail({ onNext: () => { this.model.run('more'); } })
        }
      } else if (this.mode) {
        Row({ space: 6 }) {
          TextInput({ text: this.input, placeholder: this.mode === 'apply' ? '申请留言（选填）' : this.mode === 'invite' ? '好友云湖 ID' : '新群昵称' })
            .layoutWeight(1).onChange((s: string) => { this.input = s; })
          ActionIcon({ icon: this.mode === 'nickname' ? $r('sys.symbol.checkmark') : $r('sys.symbol.arrow_up'),
            label: this.mode === 'nickname' ? '保存' : '发送' }).enabled(this.mode === 'apply' || !!this.input.trim())
            .onClick(() => { this.model.run(this.mode, this.input); })
        }.transition(Motion.reveal())
      }
      if (this.model.busy) {
        LoadingProgress().width(24).height(24)
      }
    }.enabled(!this.model.busy).width('100%').padding(12).backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 14 }) {
          Portrait({ name: this.model.name, url: this.model.avatarUrl, avatarSize: 80, sharedId: 'detail-avatar' })
          Text(this.model.name || this.model.target.id).fontSize(Motion.heading).fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center).copyOption(CopyOptions.LocalDevice)
          Text(this.model.kind).fontSize(12).fontColor($r('sys.color.ohos_id_color_activated'))
            .padding({ left: 12, right: 12, top: 4, bottom: 4 }).backgroundColor($r('app.color.accent_soft')).borderRadius(14)
          if (this.model.introduction) {
            Text(this.model.introduction).fontSize(Motion.body).lineHeight('24fp').width('100%')
              .copyOption(CopyOptions.LocalDevice).padding(16).backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
          }
          Column() {
            this.field(this.model.kind + ' ID', this.model.target.id)
            ForEach(this.model.rows, (row: DetailRow) => {
              Divider().opacity(0.4)
              this.field(row.label, row.value)
            }, (row: DetailRow) => row.label)
          }.width('100%').padding({ left: 16, right: 16 }).backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
          this.operations()
          if (this.model.loading) {
            LoadingProgress().width(24).height(24)
          } else if (this.model.error) {
            Text(this.model.error).fontSize(14).opacity(0.7)
            ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重试' }).onClick(() => { this.model.load(); })
          }
        }.width('100%').padding({ left: 16, right: 16, top: 18, bottom: this.bottomInset + 20 })
      }.width('100%').height('100%').align(Alignment.Top)
    }.title(this.model.kind + '详情')
    .padding({ top: this.statusInset })
    .backgroundColor($r('app.color.start_window_background'))
  }
}
