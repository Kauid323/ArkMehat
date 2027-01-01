@ComponentV2
export struct ActionIcon {
  @Require @Param icon: Resource;
  @Require @Param label: string;
  @Param selected: boolean = false;

  build() {
    Button({ type: ButtonType.Circle }) {
      SymbolGlyph(this.icon).fontSize(21)
        .fontColor([this.selected ? Color.White : $r('sys.color.ohos_id_color_activated')])
    }.width(44).height(44).padding(0).accessibilityText(this.label)
    .backgroundColor(this.selected ? $r('app.color.accent_solid') : Color.Transparent)
  }
}
