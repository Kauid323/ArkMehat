import { Avatar } from '../components/Avatar';
import { DetailViewModel } from '../viewmodel/DetailViewModel';
import type { DetailRow } from '../viewmodel/DetailViewModel';

@ComponentV2
export struct DetailPage {
  @Require @Param model: DetailViewModel;
  @Consumer() statusInset: number = 0;
  @Consumer() bottomInset: number = 0;

  aboutToAppear(): void {
    this.model.load();
  }

  aboutToDisappear(): void {
    this.model.cancel();
  }

  @Builder
  field(label: string, value: string) {
    Row({ space: 16 }) {
      Text(label).fontSize(14).opacity(0.65)
      Text(value).fontSize(15).textAlign(TextAlign.End).layoutWeight(1).copyOption(CopyOptions.LocalDevice)
    }.width('100%').constraintSize({ minHeight: 46 }).padding({ top: 8, bottom: 8 })
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 14 }) {
          Avatar({ name: this.model.name, url: this.model.avatarUrl, avatarSize: 80 })
          Text(this.model.name || this.model.target.id).fontSize(22).fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center).copyOption(CopyOptions.LocalDevice)
          Text(this.model.kind).fontSize(12).fontColor($r('sys.color.ohos_id_color_activated'))
            .padding({ left: 12, right: 12, top: 4, bottom: 4 }).backgroundColor('#163158EF').borderRadius(14)
          if (this.model.introduction) {
            Text(this.model.introduction).fontSize(15).lineHeight(22).width('100%')
              .copyOption(CopyOptions.LocalDevice).padding(16).backgroundColor($r('app.color.profile_card')).borderRadius(18)
          }
          Column() {
            this.field(this.model.kind + ' ID', this.model.target.id)
            ForEach(this.model.rows, (row: DetailRow) => {
              Divider().opacity(0.4)
              this.field(row.label, row.value)
            }, (row: DetailRow) => row.label)
          }.width('100%').padding({ left: 16, right: 16 }).backgroundColor($r('app.color.profile_card')).borderRadius(18)
          if (this.model.loading) {
            LoadingProgress().width(24).height(24)
          } else if (this.model.error) {
            Text(this.model.error).fontSize(14).opacity(0.7)
            Button('重试').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.model.load(); })
          }
        }.width('100%').padding({ left: 16, right: 16, top: 18, bottom: this.bottomInset + 20 })
      }.width('100%').height('100%').align(Alignment.Top)
    }.title(this.model.kind + '详情')
    .padding({ top: this.statusInset })
    .backgroundColor($r('app.color.start_window_background'))
  }
}
