import { hdsEffect } from '@kit.UIDesignKit';
import type { Conversation } from 'yhclient';
import { ConversationList } from './ConversationList';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';

@ComponentV2
export struct ConversationTab {
  @Param endOffset: number = 0;
  @Require @Param viewModel: ConversationViewModel;
  @Event onOpen: (item: Conversation) => void = () => {};
  @Event onDetail: (item: Conversation) => void = () => {};
  @Local searching: boolean = false;
  @Local pressed: boolean = false;

  aboutToAppear(): void {
    if (!this.viewModel.store.items.length) {
      this.viewModel.load();
    }
  }

  @Builder
  titleActions() {
    Button({ type: ButtonType.Circle, stateEffect: false }) {
      SymbolGlyph($r('sys.symbol.plus')).fontSize(21).fontWeight(FontWeight.Medium)
        .fontColor([$r('sys.color.ohos_id_color_text_primary')])
    }.width(40).height(40).padding(0).backgroundColor($r('app.color.composer_surface'))
      .backgroundBlurStyle(BlurStyle.BACKGROUND_REGULAR).accessibilityText('会话操作')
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
      .bindMenu([
        { value: '查找会话', action: () => { this.searching = true; } },
        { value: '同步会话', action: () => { this.viewModel.load(); } }
      ])
  }

  build() {
    Navigation() {
      Column() {
        if (this.searching) {
          Row({ space: 6 }) {
            Search({ value: this.viewModel.query, placeholder: '搜索名称或云湖 ID' })
              .layoutWeight(1).height(36).onChange((value: string) => { this.viewModel.query = value; })
            Button('取消').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => {
              this.viewModel.query = '';
              this.searching = false;
            })
          }.width('100%').padding({ left: 14, right: 6, bottom: 6 })
        }
        if (this.viewModel.store.message || this.viewModel.store.reconnecting) {
          Text(this.viewModel.store.message || '正在重新连接…')
            .fontColor($r('sys.color.ohos_id_color_warning')).fontSize(13)
            .padding({ left: 14, right: 14, top: 4, bottom: 4 })
        }
        if (this.viewModel.conversations.length > 0) {
          ConversationList({ viewModel: this.viewModel, endOffset: this.endOffset, onOpen: this.onOpen, onDetail: this.onDetail }).layoutWeight(1)
        } else {
          Column() {
            if (this.viewModel.store.message) {
              Button('重新加载').onClick(() => { this.viewModel.load(); })
            } else {
              Text(this.viewModel.store.loading ? '正在加载会话…' : this.viewModel.query ? '未找到会话' : '暂无会话')
                .fontSize(14).opacity(0.6)
            }
          }.layoutWeight(1).justifyContent(FlexAlign.Center).padding({ bottom: this.endOffset })
        }
      }.width('100%').height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], this.endOffset > 0 ? [SafeAreaEdge.BOTTOM] : [])
    }
    .mode(NavigationMode.Stack)
    .title('会话', { backgroundColor: $r('app.color.start_window_background') })
    .titleMode(NavigationTitleMode.Free)
    .menus(this.titleActions)
    .backgroundColor($r('app.color.start_window_background'))
  }
}
