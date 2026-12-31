@ComponentV2
export struct ProfileTab {
  @Require @Param accountId: string;
  @Param floating: boolean = false;
  @Param saveError: boolean = false;
  @Param endOffset: number = 0;
  @Event onStyleChange: (floating: boolean) => void = () => {};
  @Event onSignOut: (reason: string) => void = () => {};

  build() {
    Navigation() {
      Scroll() {
        Column({ space: 16 }) {
          Row({ space: 12 }) {
            Image($r('app.media.tab_profile')).width(48).height(48).padding(10).borderRadius(24)
              .backgroundColor('#E9EDFF').fillColor('#3458DB')
            Column({ space: 4 }) {
              Text('当前账号').fontSize(13).opacity(0.6)
              Text(this.accountId === 'local' ? '令牌登录' : this.accountId).fontSize(17).fontWeight(FontWeight.Medium)
                .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
            }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          }.width('100%')
          Divider()
          Row() {
            Text('底部导航栏').fontSize(16).layoutWeight(1)
            Select([{ value: '默认' }, { value: '悬浮' }])
              .selected(this.floating ? 1 : 0)
              .value(this.floating ? '悬浮' : '默认')
              .onSelect((index: number) => { this.onStyleChange(index === 1); })
          }.width('100%')
          if (this.saveError) {
            Text('样式仅本次生效，偏好设置保存失败').fontSize(13).fontColor($r('sys.color.ohos_id_color_warning'))
          }
          Button('退出登录').buttonStyle(ButtonStyleMode.TEXTUAL).role(ButtonRole.ERROR)
            .width('100%').onClick(() => { this.onSignOut(''); })
        }.width('100%').padding({ left: 20, right: 20, top: 16, bottom: 16 + this.endOffset })
      }.width('100%').height('100%').align(Alignment.Top)
    }
    .mode(NavigationMode.Stack)
    .title('我的', { backgroundColor: $r('app.color.start_window_background') })
    .titleMode(NavigationTitleMode.Free)
    .backgroundColor($r('app.color.start_window_background'))
  }
}
