import { hdsEffect } from '@kit.UIDesignKit';

@ComponentV2
export struct PlusButton {
  @Require @Param label: string;
  @Param expanded: boolean = false;
  @Local pressed: boolean = false;

  build() {
    Button({ type: ButtonType.Circle, stateEffect: false }) {
      SymbolGlyph($r('sys.symbol.plus')).fontSize(22).fontWeight(FontWeight.Medium)
        .fontColor([$r('sys.color.ohos_id_color_text_primary')])
    }.width(36).height(36).padding(0).backgroundColor(Color.Transparent)
    .accessibilityText(this.label).focusOnTouch(false)
    .rotate({ angle: this.expanded ? 45 : 0 })
    .visualEffect(new hdsEffect.HdsEffectBuilder()
      .pressShadow(this.pressed ? hdsEffect.PressShadowType.BLEND_GRADIENT : hdsEffect.PressShadowType.NONE)
      .pointLight({
        sourceType: this.pressed ? hdsEffect.PointLightSourceType.SOFT : hdsEffect.PointLightSourceType.NONE,
        illuminatedType: hdsEffect.PointLightIlluminatedType.DEFAULT_FEATHERING_BORDER
      }).buildEffect())
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressed = false;
      }
    })
  }
}
