import { HdsNavDestination } from '@kit.UIDesignKit';
import { gradientTitle, titleAction } from '../components/GradientTitle';
import { PageLink } from '../components/PageLink';
import { ActionIcon } from '../components/ActionIcon';
import { ContactTools } from '../components/ContactsTab';
import { GroupMembers } from '../components/GroupMembers';
import { GroupSettings } from '../components/GroupSettings';
import { Portrait } from '../components/Portrait';
import { Motion } from '../components/Motion';
import type { UserMedalMedal } from 'yhclient';
import { DetailViewModel } from '../viewmodel/DetailViewModel';
import type { DetailRow, DetailTarget } from '../viewmodel/DetailViewModel';

@ComponentV2
export struct DetailPage {
  @Require @Param model: DetailViewModel;
  @Event onChat: () => void = () => {};
  @Event onMember: (target: DetailTarget) => void = () => {};
  @Local input: string = '';
  @Local memberRefresh: number = 0;
  @Param mode: string = '';
  @Event onOperation: (name: string) => void = () => {};
  @Consumer() bottomInset: number = 0;

  aboutToAppear(): void {
    if (!this.mode) {
      this.model.load();
      if (!this.model.self) {
        this.model.loadBook();
      }
    } else if (this.mode === 'nickname') {
      this.input = this.model.group?.nickname || '';
    }
  }

  aboutToDisappear(): void {
    if (!this.mode) {
      this.model.cancel();
    }
  }

  @Builder
  field(label: string, value: string) {
    Row({ space: 16 }) {
      Text(label).fontSize(14).opacity(0.65)
      Text(value).fontSize(Motion.body).textAlign(TextAlign.End).layoutWeight(1).copyOption(CopyOptions.LocalDevice)
    }.width('100%').constraintSize({ minHeight: 46 }).padding({ top: 8, bottom: 8 })
  }

  private switchMode(mode: string): void {
    this.model.notice = '';
    this.onOperation(mode);
  }

  private pageTitle(): string {
    switch (this.mode) {
      case 'members': return '群成员';
      case 'nickname': return '修改群昵称';
      case 'invite': return '邀请好友或机器人';
      case 'apply': return this.model.target.type === 2 ? '申请入群' : '申请添加';
      default: return this.mode || this.model.kind + '详情';
    }
  }

  private confirm(title: string, action: string, id: string): void {
    this.getUIContext().showAlertDialog({ message: title,
      primaryButton: { value: '取消', action: () => {} },
      secondaryButton: { value: '确定', action: () => { this.model.run(action, id); } } });
  }

  @Builder
  mainActions() {
    if (!this.model.closed) {
      Button('发消息').width('100%').onClick(() => { this.onChat(); })
      if (!this.model.self) {
        if (this.model.bookError) {
          Text(this.model.bookError).fontSize(14)
          Button('重试获取通讯录').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.model.loadBook(); })
        } else if (!this.model.bookReady) {
          LoadingProgress().width(24).height(24).accessibilityText('正在检查通讯录')
        } else if (!this.model.known) {
          Button(this.model.applied ? '申请已发送' : this.model.target.type === 2 ? '申请入群' : '申请添加')
            .width('100%').buttonStyle(ButtonStyleMode.NORMAL).enabled(!this.model.applied)
            .onClick(() => { this.switchMode('apply'); })
        } else if (this.model.target.type === 2) {
          if (this.model.group) {
            if (!this.model.group.hideMember || this.model.canManage) {
              PageLink({ title: '群成员', count: this.model.group.members, icon: $r('sys.symbol.person_2'),
                onOpen: () => { this.switchMode('members'); } })
            }
            PageLink({ title: '邀请好友或机器人', icon: $r('sys.symbol.plus'), onOpen: () => { this.switchMode('invite'); } })
            PageLink({ title: '我的群昵称', icon: $r('sys.symbol.square_and_pencil'), onOpen: () => { this.switchMode('nickname'); } })
            if (this.model.canManage) {
              PageLink({ title: '群管理', icon: $r('sys.symbol.gearshape'), onOpen: () => { this.switchMode('群管理'); } })
            }
            if (!this.model.owner) {
              Button('退出群聊').buttonStyle(ButtonStyleMode.TEXTUAL).role(ButtonRole.ERROR)
                .onClick(() => { this.confirm('退出「' + this.model.name + '」？', 'delete', ''); })
            }
          }
        } else {
          Button('删除联系人').buttonStyle(ButtonStyleMode.TEXTUAL).role(ButtonRole.ERROR)
            .onClick(() => { this.confirm('删除联系人 ' + this.model.name + '？', 'delete', ''); })
        }
      }
    }
  }

  @Builder
  operations() {
    Column({ space: 10 }) {
      if (this.model.closed) {
        Text('群聊已解散')
      } else {
        if (this.model.notice) {
          Text(this.model.notice).fontSize(14).transition(Motion.reveal())
        }
        if (!this.mode) {
          this.mainActions()
        } else if (this.mode === 'nickname' || this.mode === 'apply') {
          if (this.mode === 'nickname' || (!this.model.applied && !this.model.known)) {
            TextInput({ text: this.input, placeholder: this.mode === 'apply' ? '申请留言（选填）' : '新群昵称' })
              .onChange((s: string) => { this.input = s; })
            Button(this.mode === 'nickname' ? '保存' : '发送申请').width('100%')
              .enabled(this.mode === 'apply' || !!this.input.trim()).onClick(() => { this.model.run(this.mode, this.input); })
          }
        } else if (this.model.canManage && this.model.group) {
          GroupSettings({ model: this.model, group: this.model.group, mode: this.mode,
            onOpen: (mode: string) => { this.switchMode(mode); } })
        }
        if (this.model.busy) {
          LoadingProgress().width(24).height(24)
        }
      }
    }.enabled(!this.model.busy).width('100%').padding(12).backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
  }

  @Builder
  badges() {
    if (this.model.target.type === 1 && this.model.medals.length) {
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
        ForEach(this.model.medals, (medal: UserMedalMedal) => {
          Row({ space: 4 }) {
            if (medal.imageUrl) {
              Image(medal.imageUrl).width(26).height(26).objectFit(ImageFit.Contain)
            }
            Text(medal.name).fontSize(12).maxLines(1)
          }.padding(6).margin(3).borderRadius(16).backgroundColor($r('app.color.accent_soft'))
          .accessibilityGroup(true).onClick(() => {
            this.getUIContext().showAlertDialog({ title: medal.name, message: medal.desc || medal.name,
              confirm: { value: '关闭', action: () => {} } });
          })
        }, (medal: UserMedalMedal) => String(medal.id))
      }.width('100%')
    } else if (this.model.target.type === 3) {
      Text('机器人').fontSize(12).fontColor($r('sys.color.ohos_id_color_activated'))
        .padding({ left: 12, right: 12, top: 4, bottom: 4 }).backgroundColor($r('app.color.accent_soft')).borderRadius(14)
    }
  }

  private scroller: ListScroller = new ListScroller();

  build() {
    HdsNavDestination() {
      if (this.mode === 'members' || this.mode === 'invite') {
        GroupMembers({ model: this.model, scroller: this.scroller, invite: this.mode === 'invite',
          refreshRevision: this.memberRefresh,
          endOffset: this.bottomInset + 12, onMember: this.onMember })
      } else if (this.mode === '入群申请' && this.model.canManage) {
        ContactTools({ session: this.model.session, groupId: this.model.target.id, scroller: this.scroller,
          mode: 1, endOffset: this.bottomInset + 12, onExpired: this.model.expired, onChanged: () => { this.model.load(); } })
      } else {
        Scroll(this.scroller) {
          Column({ space: 14 }) {
            if (!this.mode) {
              Portrait({ name: this.model.name, url: this.model.avatarUrl, avatarSize: 80, sharedId: 'detail-avatar' })
              Text(this.model.name || this.model.target.id).fontSize(Motion.heading).fontWeight(FontWeight.Medium)
                .textAlign(TextAlign.Center).copyOption(CopyOptions.LocalDevice)
              this.badges()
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
            }
            this.operations()
            if (!this.mode && this.model.loading) {
              LoadingProgress().width(24).height(24)
            } else if (!this.mode && this.model.error) {
              Text(this.model.error).fontSize(14).opacity(0.7)
              ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重试' }).onClick(() => { this.model.load(); })
            }
          }.width('100%').padding({ left: 16, right: 16, top: 18, bottom: this.bottomInset + 20 })
        }.width('100%').height('100%').align(Alignment.Top)
      }
    }.titleBar(gradientTitle(this.pageTitle(), this.mode === 'members' ? [
      titleAction('刷新成员', $r('sys.symbol.arrow_clockwise'), () => { this.memberRefresh++; })
    ] : []))
    .bindToScrollable([this.scroller])
    .backgroundColor($r('app.color.start_window_background'))
  }
}
