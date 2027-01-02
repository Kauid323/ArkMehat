import { curves } from '@kit.ArkUI';

@ComponentV2
export struct SegmentBar {
  @Require @Param labels: string[];
  @Require @Param selected: number;
  @Event onSelect: (index: number) => void = () => {};

  build() {
    Stack({ alignContent: Alignment.Start }) {
      // Translate by whole segment widths so the indicator also tracks split-screen resizing.
      Row() {
        Row().width('100%').height('100%').borderRadius(19)
          .backgroundColor($r('app.color.start_window_background'))
      }
      .width(100 / Math.max(1, this.labels.length) + '%').height(44).padding(3)
      .translate({ x: this.selected * 100 + '%' })
      .animation({ curve: curves.springMotion(0.27, 0.7) })
      .hitTestBehavior(HitTestMode.None).accessibilityLevel('no')
      Row() {
        ForEach(this.labels, (label: string, index: number) => {
          Button({ type: ButtonType.Normal }) {
            Text(label)
              .fontSize(14).maxFontScale(1.35).maxLines(1)
              .fontWeight(this.selected === index ? FontWeight.Medium : FontWeight.Regular)
              .fontColor(this.selected === index ? $r('sys.color.ohos_id_color_activated') :
                $r('sys.color.ohos_id_color_text_secondary'))
              .animation({ duration: 110, curve: Curve.EaseOut })
          }
          .layoutWeight(1).height(44).padding(3).borderRadius(22)
          .backgroundColor(Color.Transparent)
          .accessibilityText(label)
          .accessibilitySelected(this.selected === index)
          .accessibilityRole(AccessibilityRoleType.BUTTON)
          .onClick(() => { if (this.selected !== index) { this.onSelect(index); } })
        }, (label: string) => label)
      }.width('100%')
    }.width('100%').height(44).borderRadius(22).backgroundColor($r('app.color.profile_card'))
  }
}
