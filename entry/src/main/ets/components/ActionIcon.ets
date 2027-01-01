@ComponentV2
export struct ActionIcon {
  @Require @Param icon: Resource;
  @Require @Param label: string;
  @Param selected: boolean = false;

  build() {
    Button({ type: ButtonType.Circle }) {
      SymbolGlyph(this.icon).fontSize(24)
        .fontColor([this.selected ? Color.White : $r('sys.color.icon_primary')])
    }.width(44).height(44).padding(0).accessibilityText(this.label)
    .backgroundColor(this.selected ? $r('app.color.accent_solid') : $r('sys.color.comp_background_tertiary'))
  }
}
