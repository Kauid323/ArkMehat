import { curves } from '@kit.ArkUI';
import { ChatImage } from './ChatImage';
import type { Sticker, StickerPack } from '../store/Stickers';
import type { ChatViewModel } from '../viewmodel/ChatViewModel';

const ROW_HEIGHT: number = 72;
const TAB_HEIGHT: number = 40;
const TOOL_HEIGHT: number = 36;
const DIVIDER_HEIGHT: number = 8;
export const STICKER_PANEL_HEIGHT: number = ROW_HEIGHT * 3.5 + TAB_HEIGHT + TOOL_HEIGHT + DIVIDER_HEIGHT;

@ComponentV2
export struct StickerPanel {
  @Require @Param model: ChatViewModel;
  @Event onPreview: (pack: StickerPack, sticker: Sticker) => void = () => {};
  @Local searching: boolean = false;
  @Local query: string = '';

  @Computed
  get results(): StickerPack {
    const word = this.query.trim().toLowerCase();
    const items: Sticker[] = [];
    if (word) {
      for (const pack of this.model.packs) {
        const matchPack = pack.name.toLowerCase().includes(word);
        for (const sticker of pack.items) {
          if (matchPack || sticker.name.toLowerCase().includes(word)) {
            items.push(sticker);
          }
        }
      }
    }
    return { id: -1, name: '搜索结果', items: items };
  }

  private toggleSearch(): void {
    const ui = this.getUIContext();
    if (this.searching) {
      ui.getFocusController().clearFocus();
    }
    this.query = '';
    this.searching = !this.searching;
  }

  @Builder
  settingsMenu() {
    Menu() {
      MenuItem({ content: this.model.showStickerNames ? '隐藏表情名称' : '显示表情名称' })
        .onClick(() => { this.model.showStickerNames = !this.model.showStickerNames; })
      MenuItem({ content: '刷新表情包' }).enabled(!this.model.loadingPacks)
        .onClick(() => { this.model.loadStickers(true); })
    }
  }

  @Builder
  tools() {
    Row({ space: 4 }) {
      Button({ type: ButtonType.Circle }) {
        SymbolGlyph($r('sys.symbol.gearshape')).fontSize(20).fontColor([$r('sys.color.ohos_id_color_text_secondary')])
      }.width(TOOL_HEIGHT).height(TOOL_HEIGHT).padding(0).backgroundColor(Color.Transparent)
      .accessibilityText('表情包设置').bindMenu(this.settingsMenu())
      if (this.searching) {
        Search({ value: this.query, placeholder: '搜索表情或表情包' })
          .id('sticker-search-' + this.model.chat.chatId).height(32).layoutWeight(1)
          .onAppear(() => { this.getUIContext().getFocusController().requestFocus('sticker-search-' + this.model.chat.chatId); })
          .onChange((value: string) => { this.query = value; })
          .onSubmit(() => { this.getUIContext().getFocusController().clearFocus(); })
      } else {
        Blank()
      }
      Button({ type: ButtonType.Circle }) {
        SymbolGlyph(this.searching ? $r('sys.symbol.xmark') : $r('sys.symbol.magnifyingglass'))
          .fontSize(20).fontColor([$r('sys.color.ohos_id_color_text_secondary')])
      }.width(TOOL_HEIGHT).height(TOOL_HEIGHT).padding(0).backgroundColor(Color.Transparent)
      .accessibilityText(this.searching ? '退出搜索' : '搜索表情').onClick(() => { this.toggleSearch(); })
    }.width('100%').height(TOOL_HEIGHT)
  }

  @Builder
  packTab(pack: StickerPack, index: number) {
    Stack() {
      Stack() {
        ChatImage({ url: pack.items[0].imageUrl, thumbnail: true })
      }.width(28).height(28).hitTestBehavior(HitTestMode.None)
    }.width(46).height(36).borderRadius(12)
    .backgroundColor(this.model.stickerTab === index ? $r('sys.color.comp_background_tertiary') : Color.Transparent)
    .accessibilityText(pack.name)
  }

  @Builder
  cell(pack: StickerPack, sticker: Sticker) {
    Column({ space: 2 }) {
      Stack() {
        ChatImage({ url: sticker.imageUrl, thumbnail: true })
      }.width('90%').height(this.model.showStickerNames && sticker.name ? 48 : 62).hitTestBehavior(HitTestMode.None)
      if (this.model.showStickerNames && sticker.name) {
        Text(sticker.name).fontSize(12).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontColor($r('sys.color.ohos_id_color_text_secondary'))
      }
    }.width('100%').height(ROW_HEIGHT).justifyContent(FlexAlign.Center).padding({ left: 3, right: 3 })
    .accessibilityGroup(true).accessibilityText(sticker.name || '表情').accessibilityDescription('轻点发送，长按预览')
    .gesture(GestureGroup(GestureMode.Exclusive,
      LongPressGesture({ duration: 400, repeat: false }).onAction(() => { this.onPreview(this.query.trim() ? this.results : pack, sticker); }),
      TapGesture().onAction(() => {
        if (this.model.canSendSticker) {
          this.model.send(sticker);
        }
      })
    ))
  }

  @Builder
  stickerGrid(pack: StickerPack) {
    Grid() {
      Repeat<Sticker>(pack.items)
        .each((row: RepeatItem<Sticker>) => {
          GridItem() {
            this.cell(pack, row.item)
          }.height(ROW_HEIGHT)
        })
        .key((item: Sticker) => item.previewKey)
        .virtualScroll()
    }.columnsTemplate('1fr 1fr 1fr 1fr').scrollBar(BarState.Auto)
    .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
    .width('100%').height('100%').cachedCount(1)
  }

  build() {
    Column() {
      Divider().strokeWidth(1).color($r('sys.color.ohos_id_color_list_separator')).margin({ top: 4, bottom: DIVIDER_HEIGHT - 5 })
      if (this.model.loadingPacks) {
        Stack() {
          LoadingProgress().width(32).height(32)
        }.layoutWeight(1)
      } else if (!this.model.packs.length) {
        Column({ space: 12 }) {
          Text(this.model.packError || '暂无表情包').fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
          Button(this.model.packError ? '重试' : '刷新').onClick(() => { this.model.loadStickers(); })
        }.layoutWeight(1).justifyContent(FlexAlign.Center)
      } else if (this.query.trim().length > 0) {
        Stack() {
          if (this.results.items.length) {
            this.stickerGrid(this.results)
          } else {
            Text('未找到表情').fontSize(14).fontColor($r('sys.color.ohos_id_color_text_secondary'))
          }
        }.width('100%').layoutWeight(1)
      } else {
        Tabs({ barPosition: BarPosition.Start, index: this.model.stickerTab }) {
          ForEach(this.model.packs, (pack: StickerPack, index: number) => {
            TabContent() {
              this.stickerGrid(pack)
            }.tabBar(this.packTab(pack, index))
          }, (pack: StickerPack) => pack.id.toString())
        }.barMode(BarMode.Scrollable).barHeight(TAB_HEIGHT).width('100%').layoutWeight(1)
        .animationDuration(190)
        .animationCurve(curves.interpolatingSpring(0, 1, 520, 36))
        .onChange((index: number) => { this.model.stickerTab = index; })
      }
      this.tools()
    }.width('100%').height('100%').padding({ left: 8, right: 8 })
  }
}
