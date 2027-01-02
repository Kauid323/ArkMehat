import { curves } from '@kit.ArkUI';
import { SegmentBar } from './SegmentBar';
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

  @Computed
  get pageStart(): number {
    // Leave two packs for the final page when the count is 5n + 1.
    const count = this.model.packs.length;
    const start = Math.floor(this.model.stickerTab / 5) * 5;
    return count % 5 === 1 && this.model.stickerTab >= count - 2 ? count - 2 : start;
  }

  @Computed
  get pageEnd(): number {
    const count = this.model.packs.length;
    return this.pageStart + 6 === count ? count - 2 : Math.min(count, this.pageStart + 5);
  }

  @Builder
  packTabs() {
    Row() {
      if (this.model.packs.length === 1) {
        Text(this.model.packs[0].name).maxLines(1).fontSize(14).textAlign(TextAlign.Center).layoutWeight(1)
      } else {
        if (this.model.packs.length > 5) {
          Button({ type: ButtonType.Circle }) {
            SymbolGlyph($r('sys.symbol.chevron_left')).fontSize(16)
          }.width(32).height(32).backgroundColor(Color.Transparent).accessibilityText('上一组表情包')
          .enabled(this.pageStart > 0).onClick(() => { this.model.stickerTab = this.pageStart - 1; })
        }
        Stack() {
          ForEach([this.pageStart], (start: number) => {
            SegmentBar({ labels: this.model.packs.slice(start, this.pageEnd).map((pack: StickerPack) => pack.name),
              selected: this.model.stickerTab - start,
              onSelect: (index: number) => { this.model.stickerTab = start + index; } })
          }, (start: number) => start.toString())
        }.layoutWeight(1)
        if (this.model.packs.length > 5) {
          Button({ type: ButtonType.Circle }) {
            SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(16)
          }.width(32).height(32).backgroundColor(Color.Transparent).accessibilityText('下一组表情包')
          .enabled(this.pageEnd < this.model.packs.length).onClick(() => { this.model.stickerTab = this.pageEnd; })
        }
      }
    }.height(TAB_HEIGHT).width('100%')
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
        this.packTabs()
        Swiper() {
          ForEach(this.model.packs, (pack: StickerPack) => {
            Stack() {
              this.stickerGrid(pack)
            }.width('100%').height('100%')
          }, (pack: StickerPack) => pack.id.toString())
        }.index(this.model.stickerTab).loop(false).indicator(false).width('100%').layoutWeight(1)
        .duration(190)
        .curve(curves.interpolatingSpring(0, 1, 520, 36))
        .onChange((index: number) => { this.model.stickerTab = index; })
      }
      this.tools()
    }.width('100%').height('100%').padding({ left: 8, right: 8 })
  }
}
