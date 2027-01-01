@ComponentV2
export struct SegmentBar {
  @Require @Param labels: string[];
  @Require @Param selected: number;
  @Event onSelect: (index: number) => void = () => {};

  build() {
    Row() {
      ForEach(this.labels, (label: string, index: number) => {
        Button({ type: ButtonType.Normal }) {
          Stack() {
            if (this.selected === index) {
              Row()
                .width('100%').height('100%').borderRadius(19)
                .backgroundColor($r('app.color.start_window_background'))
            }
            Text(label)
              .fontSize(14).maxFontScale(1.35).maxLines(1)
              .fontWeight(this.selected === index ? FontWeight.Medium : FontWeight.Regular)
              .fontColor(this.selected === index ? $r('sys.color.ohos_id_color_activated') :
                $r('sys.color.ohos_id_color_text_secondary'))
          }.width('100%').height('100%')
        }
        .layoutWeight(1).height(44).padding(3)
        .backgroundColor($r('app.color.profile_card'))
        .borderRadius({
          topLeft: index === 0 ? 22 : 0,
          bottomLeft: index === 0 ? 22 : 0,
          topRight: index === this.labels.length - 1 ? 22 : 0,
          bottomRight: index === this.labels.length - 1 ? 22 : 0
        })
        .accessibilityText(label)
        .accessibilitySelected(this.selected === index)
        .accessibilityRole(AccessibilityRoleType.BUTTON)
        .onClick(() => { if (this.selected !== index) { this.onSelect(index); } })
      }, (label: string) => label)
    }.width('100%')
  }
}
