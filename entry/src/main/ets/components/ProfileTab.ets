import type { SessionScope, UserInfo } from 'yhclient';
import { ProfileViewModel } from '../viewmodel/ProfileViewModel';
import { maskEmail, maskPhone } from '../viewmodel/ContactMask';
import { Avatar } from './Avatar';

@ComponentV2
export struct ProfileTab {
  @Require @Param session: SessionScope;
  @Param floating: boolean = false;
  @Param saveError: boolean = false;
  @Param endOffset: number = 0;
  @Event onStyleChange: (floating: boolean) => void = () => {};
  @Event onSignOut: (reason: string) => void = () => {};

  private model: ProfileViewModel = new ProfileViewModel();
  @Local info: UserInfo | undefined = undefined;
  @Local loading: boolean = false;
  @Local message: string = '';
  @Local phoneVisible: boolean = false;
  @Local emailVisible: boolean = false;

  aboutToAppear(): void {
    this.model.attach(this.session);
    this.refresh();
  }

  aboutToDisappear(): void {
    this.model.detach();
    this.hideContacts();
  }

  private hideContacts(): void {
    this.phoneVisible = false;
    this.emailVisible = false;
  }

  private async refresh(): Promise<void> {
    if (this.loading) {
      return;
    }
    this.hideContacts();
    this.loading = true;
    this.message = '';
    await this.model.load();
    this.loading = false;
    if (!this.session.isActive()) {
      return;
    }
    if (this.model.expired) {
      this.onSignOut('登录已失效，请重新登录');
      return;
    }
    this.info = this.model.info;
    this.message = this.model.message;
  }

  @Builder
  contact(label: string, value: string, masked: string, visible: boolean, toggle: () => void) {
    Row({ space: 10 }) {
      Text(label).fontSize(15)
      Text(value ? (visible ? value : masked) : '未绑定').fontSize(14).opacity(0.75)
        .layoutWeight(1).textAlign(TextAlign.End).wordBreak(WordBreak.BREAK_ALL)
      if (value) {
        Button({ type: ButtonType.Circle }) {
          SymbolGlyph(visible ? $r('sys.symbol.eye_slash') : $r('sys.symbol.eye'))
            .fontSize(20).fontColor([$r('sys.color.ohos_id_color_text_secondary')])
        }.width(40).height(40).backgroundColor(Color.Transparent)
        .accessibilityText((visible ? '隐藏' : '显示') + label)
        .onClick(() => { toggle(); })
      }
    }.width('100%').constraintSize({ minHeight: 50 })
  }

  @Builder
  details(user: UserInfo) {
    Row({ space: 14 }) {
      Avatar({ name: user.nickname || user.userId, url: user.avatarUrl, avatarSize: 64 })
      Column({ space: 6 }) {
        Row({ space: 8 }) {
          Text(user.nickname || '云湖用户').fontSize(21).fontWeight(FontWeight.Bold)
            .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).flexShrink(1)
          if (user.isVip) {
            Text('VIP').fontSize(11).fontWeight(FontWeight.Bold).fontColor('#80500A')
              .padding({ left: 7, right: 7, top: 2, bottom: 2 }).borderRadius(6).backgroundColor('#FFE6AE')
          }
        }.width('100%')
        Text(`云湖 ID：${user.userId}`).fontSize(14).opacity(0.62).copyOption(CopyOptions.LocalDevice)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
    }.width('100%').padding({ left: 6, right: 6, top: 4, bottom: 6 })
    Column() {
      this.contact('手机号', user.phone, maskPhone(user.phone), this.phoneVisible, () => {
        this.phoneVisible = !this.phoneVisible;
      })
      Divider().opacity(0.6)
      this.contact('邮箱', user.email, maskEmail(user.email), this.emailVisible, () => {
        this.emailVisible = !this.emailVisible;
      })
    }.width('100%').backgroundColor($r('app.color.profile_card')).borderRadius(18)
    .padding({ left: 16, right: 8, top: 3, bottom: 3 })
  }

  @Builder
  actions() {
    if (this.loading) {
      LoadingProgress().width(20).height(20).margin({ right: 12 })
    } else {
      SymbolGlyph($r('sys.symbol.more')).fontSize(22).padding(10).accessibilityText('更多')
        .bindMenu([{ value: '更新个人资料', action: () => { this.refresh(); } }])
    }
  }

  build() {
    Navigation() {
      Scroll() {
        Column({ space: 16 }) {
          if (this.info) {
            this.details(this.info)
          } else if (this.loading) {
            Text('正在读取个人信息…').fontSize(14).opacity(0.6).margin({ top: 16, bottom: 16 })
          }
          if (this.message) {
            Text(this.message).fontColor($r('sys.color.ohos_id_color_warning')).fontSize(14)
          }
          Row() {
            Text('底部导航栏').fontSize(15).layoutWeight(1)
            Select([{ value: '默认' }, { value: '悬浮' }])
              .selected(this.floating ? 1 : 0)
              .value(this.floating ? '悬浮' : '默认')
              .onSelect((index: number) => { this.onStyleChange(index === 1); })
          }.width('100%').backgroundColor($r('app.color.profile_card')).borderRadius(18)
          .padding({ left: 16, right: 8, top: 8, bottom: 8 })
          if (this.saveError) {
            Text('样式仅本次生效，偏好设置保存失败').fontSize(13).fontColor($r('sys.color.ohos_id_color_warning'))
          }
          Button('退出登录').buttonStyle(ButtonStyleMode.TEXTUAL).role(ButtonRole.ERROR)
            .width('100%').onClick(() => {
              this.hideContacts();
              this.onSignOut('');
            })
        }.width('100%').padding({ left: 16, right: 16, top: 12, bottom: 16 + this.endOffset })
      }.width('100%').height('100%').align(Alignment.Top)
    }
    .mode(NavigationMode.Stack)
    .title('我的', { backgroundColor: $r('app.color.start_window_background') })
    .titleMode(NavigationTitleMode.Free)
    .menus(this.actions)
    .backgroundColor($r('app.color.start_window_background'))
    .onVisibleAreaChange([0], (visible: boolean) => {
      if (!visible) {
        this.hideContacts();
      }
    })
  }
}
