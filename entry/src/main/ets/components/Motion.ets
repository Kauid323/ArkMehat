import { curves, UIContext } from '@kit.ArkUI';

export class Motion {
  static readonly card: number = 18;
  static readonly field: number = 12;
  static readonly body: number = 16;
  static readonly caption: number = 13;
  static readonly heading: number = 22;

  static change(ui: UIContext, apply: () => void): void {
    ui.animateTo({ duration: 220, curve: Curve.EaseOut }, apply);
  }

  static expand(ui: UIContext, apply: () => void): void {
    ui.animateTo({ curve: curves.springMotion(0.36, 0.9) }, apply);
  }

  static reveal(): TransitionEffect {
    return TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 8 }))
      .animation({ duration: 180, curve: Curve.EaseOut });
  }
}

@ComponentV2
export struct LoadingRows {
  @Param label: string = '正在加载';
  @Local dim: boolean = false;

  build() {
    Column({ space: 16 }) {
      ForEach([0, 1, 2], (i: number) => {
        Row({ space: 12 }) {
          Row().width(40).height(40).borderRadius(20).backgroundColor($r('app.color.skeleton'))
          Column({ space: 10 }) {
            Row().height(13).width(i === 1 ? '48%' : '62%').borderRadius(7).backgroundColor($r('app.color.skeleton'))
            Row().height(10).width(i === 2 ? '70%' : '92%').borderRadius(5).backgroundColor($r('app.color.skeleton'))
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        }.width('100%')
      })
    }.padding(16).width('100%').accessibilityGroup(true).accessibilityText(this.label)
    .opacity(this.dim ? 0.45 : 1)
    .onVisibleAreaChange([0], (visible: boolean) => {
      this.getUIContext().animateTo({ duration: visible ? 800 : 0, iterations: visible ? -1 : 1,
        playMode: PlayMode.Alternate, curve: Curve.EaseInOut }, () => { this.dim = visible; });
    })
  }
}
