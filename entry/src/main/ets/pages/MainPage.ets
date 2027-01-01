import { Motion } from '../components/Motion';
import { ContactsTab } from '../components/ContactsTab';
import { DiscoverTab } from '../components/DiscoverTab';
import type { Conversation, SessionScope } from 'yhclient';
import { preferences } from '@kit.ArkData';
import { HdsTabs, hdsMaterial } from '@kit.UIDesignKit';
import { ConversationTab } from '../components/ConversationTab';
import { ProfileTab } from '../components/ProfileTab';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';
import { ChatPage } from './ChatPage';
import type { ChatViewModel } from '../viewmodel/ChatViewModel';
import type { DetailTarget } from '../viewmodel/DetailViewModel';

const BAR_HEIGHT: number = 56;
const BAR_GAP: number = 28;

@ComponentV2
export struct MainPage {
  @Require @Param viewModel: ConversationViewModel;
  @Require @Param session: SessionScope;
  @Event onSignOut: (reason: string) => void = () => {};
  @Event onOpen: (item: Conversation) => void = () => {};
  @Event onDetail: (item: Conversation) => void = () => {};
  @Event onChatDetail: (target: DetailTarget) => void = () => {};
  @Param wideLayout: boolean = false;
  @Param activeChat: ChatViewModel | undefined = undefined;
  @Local splitWidth: number = 0;
  @Consumer() statusInset: number = 0;
  @Local selected: number = 0;
  @Consumer() navigationInset: number = 0;
  @Local floating: boolean = false;
  @Local saveError: boolean = false;
  private settings: preferences.Preferences | undefined = undefined;

  aboutToAppear(): void {
    try {
      const context = this.getUIContext().getHostContext();
      if (context) {
        this.settings = preferences.getPreferencesSync(context, { name: 'appearance' });
        this.floating = this.settings.getSync('floatingTabBar', false) === true;
      }
    } catch (error) {
      this.settings = undefined;
    }
  }

  private async setFloating(value: boolean): Promise<void> {
    Motion.change(this.getUIContext(), () => { this.floating = value; });
    this.saveError = !this.settings;
    if (this.settings) {
      try {
        this.settings.putSync('floatingTabBar', value);
        await this.settings.flush();
      } catch (error) {
        this.saveError = true;
      }
    }
  }

  @Computed
  get endOffset(): number {
    return this.floating ? BAR_HEIGHT + this.navigationInset + BAR_GAP + 6 : 0;
  }

  @Builder
  tabIcon(index: number, label: string, symbol: Resource) {
    Column({ space: 2 }) {
      SymbolGlyph(symbol).fontSize(23)
        .fontColor([this.selected === index ? $r('sys.color.ohos_id_color_activated') : $r('sys.color.ohos_id_color_text_secondary')])
        .symbolEffect(new BounceSymbolEffect(EffectScope.WHOLE, EffectDirection.UP), this.selected === index)
      Text(label).fontSize(11).maxLines(1).maxFontScale(1.35).textOverflow({ overflow: TextOverflow.Ellipsis })
        .fontColor(this.selected === index ? $r('sys.color.ohos_id_color_activated') : $r('sys.color.ohos_id_color_text_secondary'))
    }.width('100%').height(BAR_HEIGHT).justifyContent(FlexAlign.Center).accessibilityGroup(true)
    .accessibilityText(label + (this.selected === index ? '，已选中' : ''))
  }

  build() {
    Row() {
      HdsTabs() {
        TabContent() {
          ConversationTab({ viewModel: this.viewModel, endOffset: this.endOffset, onOpen: this.onOpen, onDetail: this.onDetail })
        }
        .expandSafeArea([SafeAreaType.SYSTEM], this.floating ? [SafeAreaEdge.BOTTOM] : [])
        .tabBar(this.tabIcon(0, '会话', $r('sys.symbol.message')))
        TabContent() {
          ContactsTab({ session: this.session, endOffset: this.endOffset, onDetail: this.onDetail,
            onOpen: this.onOpen, onExpired: () => { this.onSignOut('登录已失效，请重新登录'); } })
        }.tabBar(this.tabIcon(1, '联系人', $r('sys.symbol.person_2')))
        TabContent() {
          DiscoverTab({ session: this.session, lake: false, endOffset: this.endOffset, onDetail: this.onDetail,
            onExpired: () => { this.onSignOut('登录已失效，请重新登录'); } })
        }.tabBar(this.tabIcon(2, '社区', $r('sys.symbol.share')))
        TabContent() {
          DiscoverTab({ session: this.session, lake: true, endOffset: this.endOffset, onDetail: this.onDetail,
            onExpired: () => { this.onSignOut('登录已失效，请重新登录'); } })
        }.tabBar(this.tabIcon(3, '湖畔', $r('sys.symbol.compass')))
        TabContent() {
          ProfileTab({
            session: this.session,
            floating: this.floating,
            endOffset: this.endOffset,
            saveError: this.saveError,
            onStyleChange: (value: boolean) => { this.setFloating(value); },
            onSignOut: this.onSignOut
          })
        }.tabBar(this.tabIcon(4, '我的', $r('sys.symbol.person')))
      }
      .onChange((index: number) => { Motion.change(this.getUIContext(), () => { this.selected = index; }); })
      .barPosition(BarPosition.End)
      .vertical(false)
      .barMode(BarMode.Fixed)
      .barHeight(BAR_HEIGHT)
      .scrollable(false)
      .animationDuration(240)
      .barOverlap(this.floating)
      .barFloatingStyle(this.floating ? {
        barBottomMargin: this.navigationInset + BAR_GAP,
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.ADAPTIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        }
      } : undefined)
      .width(this.wideLayout ? (this.splitWidth >= 900 ? 380 : 320) : '100%').height(LayoutPolicy.matchParent)
      .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.BOTTOM])
      .padding({ top: this.statusInset, bottom: this.floating ? 0 : this.navigationInset + BAR_GAP })
      .backgroundColor($r('app.color.start_window_background'))
      if (this.wideLayout) {
        Divider().vertical(true).strokeWidth(1).color($r('sys.color.ohos_id_color_list_separator'))
        Stack() {
          if (this.activeChat) {
            ForEach([this.activeChat], (model: ChatViewModel) => {
              ChatPage({ model: model, onDetail: this.onChatDetail })
            }, (model: ChatViewModel) => model.chat.chatType + ':' + model.chat.chatId)
          } else {
            Column({ space: 10 }) {
              SymbolGlyph($r('sys.symbol.message')).fontSize(38)
                .fontColor([$r('sys.color.ohos_id_color_text_secondary')])
              Text('选择一个会话开始聊天').fontSize(16)
                .fontColor($r('sys.color.ohos_id_color_text_secondary'))
            }.width('100%').height('100%').justifyContent(FlexAlign.Center)
          }
        }.layoutWeight(1).height('100%')
      }
    }.width('100%').height('100%')
    .onAreaChange((_old: Area, area: Area) => { this.splitWidth = Number(area.width); })
  }
}
