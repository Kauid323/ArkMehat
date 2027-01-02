import { HdsNavigation, HdsNavigationTitleMode, HdsNavDestination } from '@kit.UIDesignKit';
import { gradientTitle, pullTitle, titleAction } from './GradientTitle';
import { PageLink } from './PageLink';
import { ProfileEditor } from './ProfileEditor';
import { Motion, LoadingRows } from './Motion';
import { actionError } from '../viewmodel/Actions';
import { deviceId } from '../store/Installation';
import type { UserClientsClientsInfo } from 'yhclient';
import type { SessionScope, UserInfo } from 'yhclient';
import { ProfileViewModel } from '../viewmodel/ProfileViewModel';
import { maskEmail, maskPhone } from '../viewmodel/ContactMask';
import { Portrait } from './Portrait';

@ComponentV2
export struct ProfileTab {
  @Require @Param session: SessionScope;
  @Param floating: boolean = false;
  @Param saveError: boolean = false;
  @Param endOffset: number = 0;
  @Event onStyleChange: (floating: boolean) => void = () => {};
  @Event onSignOut: (reason: string) => void = () => {};

  @Local devices: UserClientsClientsInfo[] = [];
  @Local editing: boolean = false;
  @Local saving: boolean = false;
  @Local current: string = '';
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

  private async loadDevices(id: string = ''): Promise<void> {
    if (this.saving) {
      return;
    }
    this.saving = true;
    this.message = '';
    try {
      const user = this.session.api.user;
      this.current = await deviceId(this.getUIContext());
      if (id && id !== this.current) {
        await user.deviceOffline.execute({ deviceId: id });
      }
      this.devices = (await user.clients.execute()).devices;
    } catch (error) {
      this.message = actionError(this.session, error as Error, () => { this.onSignOut('登录已失效，请重新登录'); });
    } finally {
      this.saving = false;
    }
  }

  private homeScroller: Scroller = new Scroller();
  private settingsScroller: Scroller = new Scroller();
  private accountScroller: Scroller = new Scroller();
  @Consumer() statusInset: number = 0;
  private paths: NavPathStack = new NavPathStack();

  @Builder
  account(name: string) {
    HdsNavDestination() {
      Scroll(name === '设置' ? this.settingsScroller : this.accountScroller) {
        Column({ space: 12 }) {
          if (name === '编辑个人资料' && this.info) {
            ProfileEditor({ session: this.session, user: this.info,
              onExpired: () => { this.onSignOut('登录已失效，请重新登录'); },
              onSaving: (busy: boolean) => { this.editing = busy; },
              onSaved: () => {
                this.paths.pop();
                this.refresh();
                this.getUIContext().getPromptAction().showToast({ message: '个人资料已保存' });
              } })
          } else if (name === '外观' || name === '设置') {
            Column() {
              this.preferences()
              if (name === '设置') {
                this.separator()
                this.deviceLink()
              }
            }.width('100%').backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card).clip(true)
            if (this.saveError) {
              Text('样式仅本次生效，偏好设置保存失败').fontSize(Motion.caption).fontColor($r('sys.color.ohos_id_color_warning'))
            }
            if (name === '设置') {
              Button('退出登录', { type: ButtonType.Normal }).role(ButtonRole.ERROR).buttonStyle(ButtonStyleMode.TEXTUAL)
                .fontSize(Motion.body).width('100%').height(54).borderRadius(Motion.card)
                .backgroundColor($r('app.color.profile_card')).onClick(() => { this.onSignOut(''); })
            }
          } else {
            if (!this.devices.length && !this.saving && !this.message) {
              Text('暂无在线设备').fontSize(14)
            }
            ForEach(this.devices, (entry: UserClientsClientsInfo) => {
              Row() {
                Text(entry.platform + ' · ' + entry.deviceId.slice(-6)).layoutWeight(1).fontSize(14)
                if (entry.deviceId === this.current) {
                  Text('本机').opacity(0.6)
                } else if (entry.deviceId) {
                  Button('下线').buttonStyle(ButtonStyleMode.TEXTUAL).role(ButtonRole.ERROR).onClick(() => {
                    this.getUIContext().showAlertDialog({ message: '让 ' + entry.platform + ' 设备下线？',
                      primaryButton: { value: '取消', action: () => {} },
                      secondaryButton: { value: '下线', action: () => { this.loadDevices(entry.deviceId); } } });
                  })
                }
              }.width('100%').constraintSize({ minHeight: 44 }).transition(Motion.reveal())
            })
          }
          if (this.saving) {
            LoadingProgress().width(24).height(24)
          }
          if (this.message) {
            Text(this.message).fontSize(14).fontColor($r('sys.color.ohos_id_color_warning'))
          }
        }.width('100%').padding({ left: 16, right: 16, top: 16, bottom: 16 + this.endOffset }).enabled(!this.saving)
      }.height('100%').width('100%').align(Alignment.Top)
    }.titleBar(gradientTitle(name))
    .onBackPressed(() => this.editing)
    .bindToScrollable([name === '设置' ? this.settingsScroller : this.accountScroller])
    .backgroundColor($r('app.color.start_window_background'))
  }

  @Builder
  separator() {
    Divider().strokeWidth(0.5).color($r('sys.color.ohos_id_color_list_separator'))
      .margin({ left: 49, right: 16 })
  }

  @Builder
  deviceLink() {
    PageLink({ grouped: true, title: '在线设备', icon: $r('sys.symbol.desktop'), onOpen: () => {
      this.hideContacts();
      this.paths.pushPath({ name: '在线设备' });
      this.loadDevices();
    } }).enabled(!this.saving)
  }

  @Builder
  preferences() {
    Row({ space: 12 }) {
      SymbolGlyph($r('sys.symbol.paintpalette')).fontSize(21).fontColor([$r('sys.color.ohos_id_color_activated')])
      Text('底部导航栏').fontSize(Motion.body).layoutWeight(1)
      Select([{ value: '默认' }, { value: '悬浮' }])
        .selected(this.floating ? 1 : 0)
        .value(this.floating ? '悬浮' : '默认')
        .onSelect((index: number) => { this.onStyleChange(index === 1); })
    }.width('100%').constraintSize({ minHeight: 54 }).padding({ left: 16, right: 8 })
  }

  @Builder
  features() {
    Column() {
      if (this.info) {
        PageLink({ grouped: true, title: '编辑个人资料', icon: $r('sys.symbol.square_and_pencil'), onOpen: () => {
          this.message = '';
          this.hideContacts();
          this.paths.pushPath({ name: '编辑个人资料' });
        } }).enabled(!this.saving && !this.loading)
        this.separator()
        this.deviceLink()
        this.separator()
      }
      PageLink({ grouped: true, title: '外观', icon: $r('sys.symbol.paintpalette'), onOpen: () => {
        this.hideContacts();
        this.paths.pushPath({ name: '外观' });
      } })
    }.width('100%').backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card).clip(true)
  }
  @Builder
  contact(label: string, value: string, masked: string, visible: boolean, toggle: () => void) {
    Row({ space: 10 }) {
      Text(label).fontSize(Motion.body)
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
      Portrait({ name: user.nickname || user.userId, url: user.avatarUrl, avatarSize: 64, sharedId: 'account-avatar' })
      Column({ space: 6 }) {
        Row({ space: 8 }) {
          Text(user.nickname || '云湖用户').fontSize(21).fontWeight(FontWeight.Bold)
            .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).flexShrink(1)
          if (user.isVip) {
            Text('VIP').fontSize(11).fontWeight(FontWeight.Bold).fontColor($r('app.color.vip_text'))
              .padding({ left: 7, right: 7, top: 2, bottom: 2 }).borderRadius(6).backgroundColor($r('app.color.vip_surface'))
          }
        }.width('100%')
        Text(`云湖 ID：${user.userId}`).fontSize(14).opacity(0.62).copyOption(CopyOptions.LocalDevice)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
    }.width('100%').padding({ left: 6, right: 6, top: 4, bottom: 6 })
    Column() {
      this.contact('手机号', user.phone, maskPhone(user.phone), this.phoneVisible, () => {
        this.phoneVisible = !this.phoneVisible;
      })
      Divider().strokeWidth(0.5).color($r('sys.color.ohos_id_color_list_separator')).margin({ right: 8 })
      this.contact('邮箱', user.email, maskEmail(user.email), this.emailVisible, () => {
        this.emailVisible = !this.emailVisible;
      })
    }.width('100%').backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
    .padding({ left: 16, right: 8, top: 3, bottom: 3 })
  }

  build() {
    HdsNavigation(this.paths) {
      Scroll(this.homeScroller) {
        Column({ space: 16 }) {
          if (this.info) {
            this.details(this.info)
          } else if (this.loading) {
            LoadingRows({ label: '正在读取个人信息' })
          }
          if (this.message) {
            Text(this.message).fontColor($r('sys.color.ohos_id_color_warning')).fontSize(14)
          }
          this.features()
        }.width('100%').padding({ left: 16, right: 16, top: 12, bottom: 16 + this.endOffset })
      }.width('100%').height('100%').align(Alignment.Top)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
    }
    .navDestination(this.account)
    .mode(NavigationMode.Stack)
    .titleBar(gradientTitle('我的', [
      titleAction('更新个人资料', $r('sys.symbol.arrow_clockwise'), () => { this.refresh(); }, !this.loading),
      titleAction('设置', $r('sys.symbol.gearshape'), () => {
        this.hideContacts();
        this.message = '';
        this.paths.pushPath({ name: '设置' });
      })
    ]))
    .bindToScrollable([this.homeScroller])
    .titleMode(HdsNavigationTitleMode.FREE)
    .parallelGesture(PanGesture({ direction: PanDirection.Down, distance: 24 })
      .onActionStart((event: GestureEvent) => {
        pullTitle(event, this.statusInset, this.paths, this.homeScroller);
      }))
    .backgroundColor($r('app.color.start_window_background'))
    .onVisibleAreaChange([0], (visible: boolean) => {
      if (!visible) {
        this.hideContacts();
      }
    })
  }
}
