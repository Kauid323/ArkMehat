import { HdsNavigation, HdsNavigationTitleMode, HdsNavDestination } from '@kit.UIDesignKit';
import { gradientTitle, pullTitle, titleAction } from './GradientTitle';
import { ActionIcon } from './ActionIcon';
import { Motion, LoadingRows } from './Motion';
import { ContactTools } from './ContactsTab';
import type { Conversation, SessionScope } from 'yhclient';
import { ConversationList } from './ConversationList';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';

@ComponentV2
export struct ConversationTab {
  @Require @Param session: SessionScope;
  @Event onExpired: () => void = () => {};
  @Consumer() statusInset: number = 0;
  private paths: NavPathStack = new NavPathStack();
  private scroller: ListScroller = new ListScroller();
  private searchScroller: ListScroller = new ListScroller();
  @Param endOffset: number = 0;
  @Require @Param viewModel: ConversationViewModel;
  @Event onOpen: (item: Conversation) => void = () => {};
  @Event onDetail: (item: Conversation) => void = () => {};
  @Local searching: boolean = false;
  @Local backToTop: boolean = false;

  @Computed
  get showTop(): boolean {
    return this.backToTop && this.viewModel.conversations.length > 0;
  }

  private updateAction(showTop: boolean): void {
    Motion.change(this.getUIContext(), () => { this.backToTop = showTop; });
  }

  @Builder
  floatingAction() {
    Button({ type: ButtonType.Circle }) {
      Stack() {
        if (this.showTop) {
          SymbolGlyph($r('sys.symbol.arrow_up')).fontSize(24).fontWeight(FontWeight.Medium)
            .fontColor([$r('sys.color.ohos_id_color_text_primary')])
            .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 10 }))
              .combine(TransitionEffect.scale({ x: 0.65, y: 0.65 })))
        } else {
          SymbolGlyph($r('sys.symbol.plus')).fontSize(24).fontWeight(FontWeight.Medium).fontColor([Color.White])
            .transition(TransitionEffect.OPACITY.combine(TransitionEffect.rotate({ z: 1, angle: 45 }))
              .combine(TransitionEffect.scale({ x: 0.65, y: 0.65 })))
        }
      }
    }.width(52).height(52).padding(0)
    .backgroundColor(this.showTop ?
      $r('app.color.composer_surface') : $r('app.color.accent_solid'))
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .shadow({ radius: 12, color: '#26000000', offsetY: 4 })
    .margin({ right: 18, bottom: this.endOffset + 14 })
    .accessibilityText(this.showTop ? '返回顶部' : '添加用户、群聊或机器人')
    .onClick(() => {
      if (this.showTop) {
        this.scroller.scrollTo({ xOffset: 0, yOffset: 0, animation: { duration: 300, curve: Curve.EaseOut } });
      } else {
        this.paths.pushPath({ name: '全局搜索' });
      }
    })
  }

  aboutToAppear(): void {
    this.viewModel.store.loadPins();
    if (!this.viewModel.store.items.length) {
      this.viewModel.load();
    }
  }

  @Builder
  globalSearch(name: string) {
    HdsNavDestination() {
      ContactTools({ endOffset: this.endOffset, session: this.session, mode: 2, scroller: this.searchScroller,
        onDetail: this.onDetail, onExpired: this.onExpired })
    }.titleBar(gradientTitle(name))
    .bindToScrollable([this.searchScroller])
    .backgroundColor($r('app.color.start_window_background'))
  }

  build() {
    HdsNavigation(this.paths) {
      Stack({ alignContent: Alignment.BottomEnd }) {
        Column() {
          if (this.searching) {
            Row({ space: 6 }) {
              Search({ value: this.viewModel.query, placeholder: '搜索名称或云湖 ID' })
                .layoutWeight(1).constraintSize({ minHeight: 40 }).onChange((value: string) => { this.viewModel.query = value; })
              ActionIcon({ icon: $r('sys.symbol.xmark'), label: '取消' }).onClick(() => {
                this.viewModel.query = '';
                Motion.change(this.getUIContext(), () => { this.searching = false; });
              })
            }.width('100%').padding({ left: 14, right: 6, bottom: 6 }).transition(Motion.reveal())
          }
          if (this.viewModel.store.message || this.viewModel.store.reconnecting) {
            Text(this.viewModel.store.message || '正在重新连接…')
              .fontColor($r('sys.color.ohos_id_color_warning')).fontSize(Motion.caption)
              .padding({ left: 14, right: 14, top: 4, bottom: 4 })
          }
          if (this.viewModel.conversations.length > 0) {
            ConversationList({ scroller: this.scroller, viewModel: this.viewModel, endOffset: this.endOffset + 78,
              onTopChange: (show: boolean) => { this.updateAction(show); },
              onOpen: this.onOpen, onDetail: this.onDetail }).layoutWeight(1)
          } else if (this.viewModel.store.loading) {
            LoadingRows({ label: '正在加载会话' })
          } else {
            Column() {
              if (this.viewModel.store.message) {
                ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重新加载' }).onClick(() => { this.viewModel.load(); })
              } else {
                Text(this.viewModel.query ? '未找到会话' : '暂无会话')
                  .fontSize(14).opacity(0.6)
              }
            }.layoutWeight(1).justifyContent(FlexAlign.Center).padding({ bottom: this.endOffset })
          }
        }.width('100%').height('100%')
        this.floatingAction()
      }.width('100%').height('100%')
    }
    .navDestination(this.globalSearch)
    .mode(NavigationMode.Stack)
    .titleBar(gradientTitle('会话', [
      titleAction('全局搜索', $r('sys.symbol.magnifyingglass'), () => { this.paths.pushPath({ name: '全局搜索' }); }),
      titleAction('查找会话', $r('sys.symbol.magnifyingglass'), () => {
        Motion.change(this.getUIContext(), () => { this.searching = true; });
      }),
      titleAction('同步会话', $r('sys.symbol.arrow_clockwise'), () => {
        this.viewModel.store.loadPins();
        this.viewModel.load();
      })
    ], 2))
    .bindToScrollable([this.scroller])
    .titleMode(HdsNavigationTitleMode.FREE)
    .parallelGesture(PanGesture({ direction: PanDirection.Down, distance: 24 })
      .onActionStart((event: GestureEvent) => {
        if (this.viewModel.conversations.length > 0) {
          pullTitle(event, this.statusInset, this.paths, this.scroller);
        }
      }))
    .backgroundColor($r('app.color.start_window_background'))
  }
}
