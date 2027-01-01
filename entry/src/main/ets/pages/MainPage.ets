import { Motion } from '../components/Motion';
import { ContactsTab } from '../components/ContactsTab';
import { DiscoverTab } from '../components/DiscoverTab';
import type { Conversation, SessionScope } from 'yhclient';
import { preferences } from '@kit.ArkData';
import { ConversationTab } from '../components/ConversationTab';
import { ProfileTab } from '../components/ProfileTab';
import { ConversationViewModel } from '../viewmodel/ConversationViewModel';
import { ChatPage } from './ChatPage';
import type { ChatViewModel } from '../viewmodel/ChatViewModel';
import type { DetailTarget } from '../viewmodel/DetailViewModel';

const BAR_HEIGHT: number = 48;
const BAR_GAP: number = 14;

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

  private tabs: TabsController = new TabsController();

  @Builder
  tabIcon(index: number, label: string, icon: Resource) {
    Column({ space: 2 }) {
      Image(icon).width(22).height(22).objectFit(ImageFit.Contain).draggable(false)
        .fillColor(this.selected === index ? $r('sys.color.ohos_id_color_activated') : $r('sys.color.ohos_id_color_text_secondary'))
      Text(label).height(15).lineHeight(15).fontSize(11).maxFontScale(1.25).maxLines(1)
        .fontColor(this.selected === index ? $r('sys.color.ohos_id_color_activated') : $r('sys.color.ohos_id_color_text_secondary'))
    }.layoutWeight(1).height(BAR_HEIGHT).alignItems(HorizontalAlign.Center).justifyContent(FlexAlign.Center)
    .accessibilityGroup(true).accessibilityText(label + (this.selected === index ? '，已选中' : ''))
    .onClick(() => { this.tabs.changeIndex(index); })
  }

  build() {
    Row() {
      Column() {
        Tabs({ controller: this.tabs }) {
          TabContent() {
            ConversationTab({ viewModel: this.viewModel, onOpen: this.onOpen, onDetail: this.onDetail })
          }
          TabContent() {
            ContactsTab({ session: this.session, onDetail: this.onDetail,
              onOpen: this.onOpen, onExpired: () => { this.onSignOut('登录已失效，请重新登录'); } })
          }
          TabContent() {
            DiscoverTab({ session: this.session, lake: false, onDetail: this.onDetail,
              onExpired: () => { this.onSignOut('登录已失效，请重新登录'); } })
          }
          TabContent() {
            DiscoverTab({ session: this.session, lake: true, onDetail: this.onDetail,
              onExpired: () => { this.onSignOut('登录已失效，请重新登录'); } })
          }
          TabContent() {
            ProfileTab({
              session: this.session,
              floating: this.floating,
              saveError: this.saveError,
              onStyleChange: (value: boolean) => { this.setFloating(value); },
              onSignOut: this.onSignOut
            })
          }
        }
        .barHeight(0).scrollable(false).animationDuration(0).width('100%').layoutWeight(1)
        .onChange((index: number) => { this.selected = index; })
        Row() {
          this.tabIcon(0, '会话', $r('app.media.tab_chats'))
          this.tabIcon(1, '联系人', $r('app.media.tab_contacts'))
          this.tabIcon(2, '社区', $r('app.media.tab_community'))
          this.tabIcon(3, '湖畔', $r('app.media.tab_lake'))
          this.tabIcon(4, '我的', $r('app.media.tab_profile'))
        }.width(this.floating ? '92%' : '100%').height(BAR_HEIGHT)
        .backgroundColor(this.floating ? $r('app.color.profile_card') : Color.Transparent)
        .borderRadius(this.floating ? BAR_HEIGHT / 2 : 0)
      }
      .width(this.wideLayout ? (this.splitWidth >= 900 ? 380 : 320) : '100%').height(LayoutPolicy.matchParent)
      .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.BOTTOM])
      .padding({ top: this.statusInset, bottom: Math.max(this.bottomInset, BAR_GAP) })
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
