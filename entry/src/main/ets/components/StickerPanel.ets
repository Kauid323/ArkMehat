import { ChatImage } from './ChatImage';
import type { Sticker, StickerPack } from '../store/Stickers';
import type { ChatViewModel } from '../viewmodel/ChatViewModel';

@ComponentV2
export struct StickerPanel {
  @Require @Param model: ChatViewModel;
  @Event onPreview: (pack: StickerPack, sticker: Sticker) => void = () => {};
  @Local columns: number = 4;

  @Builder
  packTab(pack: StickerPack, index: number) {
    Stack() {
      Stack() {
        ChatImage({ url: pack.items[0].imageUrl, thumbnail: true })
      }.width(30).height(30).hitTestBehavior(HitTestMode.None)
    }.width(48).height(40).borderRadius(12)
    .backgroundColor(this.model.stickerTab === index ? $r('sys.color.comp_background_tertiary') : Color.Transparent)
    .accessibilityText(pack.name)
  }

  @Builder
  cell(pack: StickerPack, sticker: Sticker) {
    Column({ space: 4 }) {
      Stack() {
        ChatImage({ url: sticker.imageUrl, thumbnail: true })
      }.width('90%').height(58).hitTestBehavior(HitTestMode.None)
      Text(sticker.name).fontSize(12).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
    }.width('100%').height(86).justifyContent(FlexAlign.Center).padding({ left: 3, right: 3 })
    .accessibilityGroup(true).accessibilityText(sticker.name).accessibilityDescription('轻点发送，长按预览')
    .gesture(GestureGroup(GestureMode.Exclusive,
      LongPressGesture({ duration: 400, repeat: false }).onAction(() => { this.onPreview(pack, sticker); }),
      TapGesture().onAction(() => {
        if (this.model.canSendSticker) {
          this.model.send(sticker);
        }
      })
    ))
  }

  build() {
    Column() {
      Divider().strokeWidth(1).color($r('sys.color.ohos_id_color_list_separator')).margin({ top: 6, bottom: 4 })
      if (this.model.loadingPacks) {
        Stack() {
          LoadingProgress().width(32).height(32)
        }.layoutWeight(1)
      } else if (!this.model.packs.length) {
        Column({ space: 12 }) {
          Text(this.model.packError || '暂无表情包').fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
          Button(this.model.packError ? '重试' : '刷新').onClick(() => { this.model.loadStickers(); })
        }.layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        Tabs({ barPosition: BarPosition.Start, index: this.model.stickerTab }) {
          ForEach(this.model.packs, (pack: StickerPack, index: number) => {
            TabContent() {
              Grid() {
                Repeat<Sticker>(pack.items)
                  .each((row: RepeatItem<Sticker>) => {
                    GridItem() {
                      this.cell(pack, row.item)
                    }
                  })
                  .key((item: Sticker) => item.previewKey)
                  .virtualScroll()
              }.columnsTemplate('1fr '.repeat(this.columns).trim()).scrollBar(BarState.Auto)
              .width('100%').height('100%').cachedCount(1)
            }.tabBar(this.packTab(pack, index))
          }, (pack: StickerPack) => pack.id.toString())
        }.barMode(BarMode.Scrollable).barHeight(46).width('100%').layoutWeight(1)
        .onChange((index: number) => { this.model.stickerTab = index; })
      }
    }.width('100%').height('100%').padding({ left: 8, right: 8, bottom: 4 })
    .onAreaChange((_before: Area, area: Area) => {
      this.columns = Math.max(3, Math.floor((Number(area.width) - 16) / 76));
    })
  }
}
