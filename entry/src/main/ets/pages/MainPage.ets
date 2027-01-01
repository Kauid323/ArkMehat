import type { Conversation, SessionScope } from 'yhclient';
import { preferences } from '@kit.ArkData';
import { HdsTabs, hdsMaterial } from '@kit.UIDesignKit';
import { ConversationTab } from '../components/ConversationTab';
import { ProfileTab } from '../components/ProfileTab';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';
import { ChatPage } from './ChatPage';
import type { ChatViewModel } from '../viewmodel/ChatViewModel';
import type { DetailTarget } from '../viewmodel/DetailViewModel';

const BAR_HEIGHT: number = 50;
const FLOATING_MARGIN: number = 2;

@ComponentV2
export struct MainPage {
  @Require @Param viewModel: ConversationViewModel;
  @Require @Param session: SessionScope;
  @Event onSignOut: (reason: string) => void = () => {};
  @Event onOpen: (item: Conversation) => void = () => {};
  @Event onDetail: (item: Conversation) => void = () => {};
  @Event onChatDetail: (target: DetailTarget) => void = () => {};
  @Event onImage: (key: string) => void = () => {};
  @Param wideLayout: boolean = false;
  @Param activeChat: ChatViewModel | undefined = undefined;
  @Local splitWidth: number = 0;
  @Consumer() statusInset: number = 0;
  @Consumer() bottomInset: number = 0;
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
    this.floating = value;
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
    return this.floating ? BAR_HEIGHT + this.bottomInset + FLOATING_MARGIN + 6 : 0;
  }

  @Builder
  pendingTab(title: string, icon: Resource) {
    Navigation() {
      Column({ space: 12 }) {
        Image(icon).width(40).height(40).fillColor($r('sys.color.ohos_id_color_text_secondary'))
        Text(`${title}功能暂未开放`).fontSize(14).opacity(0.65)
      }.width('100%').height('100%').justifyContent(FlexAlign.Center).padding({ bottom: this.endOffset })
    }
    .mode(NavigationMode.Stack)
    .title(title, { backgroundColor: $r('app.color.start_window_background') })
    .titleMode(NavigationTitleMode.Free)
    .backgroundColor($r('app.color.start_window_background'))
  }

  @Builder
  splitContent() {
    Row() {
      Column() {
        ConversationTab({ viewModel: this.viewModel, endOffset: 0, onOpen: this.onOpen, onDetail: this.onDetail })
      }.width(this.splitWidth >= 900 ? 360 : 300).height('100%')
      Divider().vertical(true).strokeWidth(1).color($r('sys.color.ohos_id_color_list_separator'))
      Stack() {
        if (this.activeChat) {
          ChatPage({ model: this.activeChat, onDetail: this.onChatDetail, onImage: this.onImage })
        } else {
          Column({ space: 10 }) {
            SymbolGlyph($r('sys.symbol.message')).fontSize(38)
              .fontColor([$r('sys.color.ohos_id_color_text_secondary')])
            Text('选择一个会话开始聊天').fontSize(16)
              .fontColor($r('sys.color.ohos_id_color_text_secondary'))
          }.width('100%').height('100%').justifyContent(FlexAlign.Center)
        }
      }.layoutWeight(1).height('100%')
    }.width('100%').height('100%')
    .onAreaChange((_old: Area, area: Area) => { this.splitWidth = Number(area.width); })
  }

  build() {
    if (this.wideLayout) {
      this.splitContent()
    } else {
      HdsTabs() {
        TabContent() {
          ConversationTab({ viewModel: this.viewModel, endOffset: this.endOffset, onOpen: this.onOpen, onDetail: this.onDetail })
        }
        .expandSafeArea([SafeAreaType.SYSTEM], this.floating ? [SafeAreaEdge.BOTTOM] : [])
        .tabBar(BottomTabBarStyle.of($r('app.media.tab_chats'), '会话'))
        TabContent() {
          this.pendingTab('联系人', $r('app.media.tab_contacts'))
        }.tabBar(BottomTabBarStyle.of($r('app.media.tab_contacts'), '联系人'))
        TabContent() {
          this.pendingTab('社区', $r('app.media.tab_community'))
        }.tabBar(BottomTabBarStyle.of($r('app.media.tab_community'), '社区'))
        TabContent() {
          this.pendingTab('湖畔', $r('app.media.tab_lake'))
        }.tabBar(BottomTabBarStyle.of($r('app.media.tab_lake'), '湖畔'))
        TabContent() {
          ProfileTab({
            session: this.session,
            floating: this.floating,
            endOffset: this.endOffset,
            saveError: this.saveError,
            onStyleChange: (value: boolean) => { this.setFloating(value); },
            onSignOut: this.onSignOut
          })
        }.tabBar(BottomTabBarStyle.of($r('app.media.tab_profile'), '我的'))
      }
      .barPosition(BarPosition.End)
      .vertical(false)
      .barMode(BarMode.Fixed)
      .barHeight(BAR_HEIGHT)
      .scrollable(false)
      .animationDuration(240)
      .barOverlap(this.floating)
      .barFloatingStyle(this.floating ? {
        barBottomMargin: this.bottomInset + FLOATING_MARGIN,
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.ADAPTIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        }
      } : undefined)
      .width('100%').height(LayoutPolicy.matchParent)
      .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.BOTTOM])
      .padding({ top: this.statusInset, bottom: this.floating ? 0 : this.bottomInset })
      .backgroundColor($r('app.color.start_window_background'))
    }
  }
}
