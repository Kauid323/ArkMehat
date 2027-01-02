@ComponentV2
export struct PageLink {
  @Require @Param icon: Resource;
  @Require @Param title: string;
  @Param grouped: boolean = false;
  @Param count: number = -1;
  @Event onOpen: () => void = () => {};

  build() {
    Row({ space: 12 }) {
      SymbolGlyph(this.icon).fontSize(21).fontColor([$r('sys.color.ohos_id_color_activated')])
      Text(this.title).fontSize(16).layoutWeight(1)
      if (this.count >= 0) {
        Text(String(this.count)).fontSize(14).opacity(0.65)
      }
      SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(15).opacity(0.5)
    }.width('100%').constraintSize({ minHeight: 54 }).padding({ left: 16, right: 16 })
    .backgroundColor(this.grouped ? Color.Transparent : $r('app.color.profile_card')).borderRadius(this.grouped ? 0 : 14)
    .accessibilityGroup(true).onClick(() => { this.onOpen(); })
  }
}
