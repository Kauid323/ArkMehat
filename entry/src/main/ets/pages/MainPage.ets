import { AnimatorResult, curves } from '@kit.ArkUI';
import { HdsTabs, HdsTabsFloatingStyle, hdsMaterial } from '@kit.UIDesignKit';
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

const FLOATING_HEIGHT: number = 56;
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
  @Local selectedTab: number = 0;
  @Local splitWidth: number = 0;
  @Consumer() bottomInset: number = 0;
  @Local floating: boolean = false;
  @Local floatProgress: number = 0;
  private barAnimator?: AnimatorResult;
  @Local saveError: boolean = false;
  private settings: preferences.Preferences | undefined = undefined;

  aboutToAppear(): void {
    try {
      const context = this.getUIContext().getHostContext();
      if (context) {
        this.settings = preferences.getPreferencesSync(context, { name: 'appearance' });
        this.floating = this.settings.getSync('floatingTabBar', false) === true;
        this.floatProgress = this.floating ? 1 : 0;
      }
    } catch (error) {
      this.settings = undefined;
    }
  }

  aboutToDisappear(): void {
    this.stopBarAnimation();
  }

  private stopBarAnimation(): void {
    const previous = this.barAnimator;
    this.barAnimator = undefined;
    previous?.cancel();
  }

  private async setFloating(value: boolean): Promise<void> {
    if (value === this.floating) {
      return;
    }
    this.stopBarAnimation();
    this.floating = value;
    const target = value ? 1 : 0;
    // HDS takes a style object, so interpolate its numeric margin explicitly in both directions.
    const animation = this.getUIContext().createAnimator({
      duration: 300, easing: 'ease-in-out', delay: 0, fill: 'forwards', direction: 'normal',
      iterations: 1, begin: this.floatProgress, end: target
    });
    this.barAnimator = animation;
    animation.onFrame = (progress: number) => {
      if (this.barAnimator === animation) {
        this.floatProgress = progress;
      }
    };
    animation.onFinish = () => {
      if (this.barAnimator === animation) {
        this.floatProgress = target;
        this.barAnimator = undefined;
      }
    };
    animation.play();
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
  get barGap(): number {
    const normal = Math.max(this.bottomInset, BAR_GAP) + 8;
    const floating = Math.max(this.bottomInset, 12);
    return normal + (floating - normal) * this.floatProgress;
  }

  @Computed
  get useFloatingBar(): boolean {
    return this.floating || this.floatProgress > 0;
  }

  @Computed
  get endOffset(): number {
    return this.useFloatingBar ? FLOATING_HEIGHT + this.barGap + 8 : 0;
  }

  @Computed
  get floatingStyle(): HdsTabsFloatingStyle | undefined {
    if (!this.useFloatingBar) {
      return undefined;
    }
    return {
      barSideMargin: this.floatProgress * (this.wideLayout || this.splitWidth < 600 ? 16 : this.splitWidth < 840 ? 24 : 32),
      barBottomMargin: this.barGap,
      gradientMask: { maskColor: Color.Transparent },
      systemMaterialEffect: {
        materialType: hdsMaterial.MaterialType.IMMERSIVE,
        materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
      }
    };
  }

  private selectTab(index: number): void {
    if (index !== this.selectedTab) {
      this.getUIContext().animateTo({ curve: curves.springMotion(0.26, 0.72) }, () => {
        this.selectedTab = index;
      });
    }
  }

  build() {
    Row() {
      HdsTabs({ barPosition: BarPosition.End }) {
        TabContent() {
          ConversationTab({ session: this.session, onExpired: () => { this.onSignOut('登录已失效，请重新登录'); },
            endOffset: this.endOffset, viewModel: this.viewModel, onOpen: this.onOpen, onDetail: this.onDetail })
          .scale({ x: this.selectedTab === 0 ? 1 : 0.97, y: this.selectedTab === 0 ? 1 : 0.97 })
        }.tabBar(new BottomTabBarStyle($r('app.media.tab_chats'), '会话'))
        TabContent() {
          ContactsTab({ endOffset: this.endOffset, session: this.session, onDetail: this.onDetail,
            onOpen: this.onOpen, onExpired: () => { this.onSignOut('登录已失效，请重新登录'); } })
          .scale({ x: this.selectedTab === 1 ? 1 : 0.97, y: this.selectedTab === 1 ? 1 : 0.97 })
        }.tabBar(new BottomTabBarStyle($r('app.media.tab_contacts'), '联系人'))
        TabContent() {
          DiscoverTab({ endOffset: this.endOffset, session: this.session, lake: false, onDetail: this.onDetail,
            onExpired: () => { this.onSignOut('登录已失效，请重新登录'); } })
          .scale({ x: this.selectedTab === 2 ? 1 : 0.97, y: this.selectedTab === 2 ? 1 : 0.97 })
        }.tabBar(new BottomTabBarStyle($r('app.media.tab_community'), '社区'))
        TabContent() {
          DiscoverTab({ endOffset: this.endOffset, session: this.session, lake: true, onDetail: this.onDetail,
            onExpired: () => { this.onSignOut('登录已失效，请重新登录'); } })
          .scale({ x: this.selectedTab === 3 ? 1 : 0.97, y: this.selectedTab === 3 ? 1 : 0.97 })
        }.tabBar(new BottomTabBarStyle($r('app.media.tab_lake'), '湖畔'))
        TabContent() {
          ProfileTab({
            endOffset: this.endOffset,
            session: this.session,
            floating: this.floating,
            saveError: this.saveError,
            onStyleChange: (value: boolean) => { this.setFloating(value); },
            onSignOut: this.onSignOut
          })
          .scale({ x: this.selectedTab === 4 ? 1 : 0.97, y: this.selectedTab === 4 ? 1 : 0.97 })
        }.tabBar(new BottomTabBarStyle($r('app.media.tab_profile'), '我的'))
      }
      .vertical(false)
      .scrollable(false)
      .animationDuration(165)
      .onSelected((index: number) => { this.selectTab(index); })
      .barOverlap(this.useFloatingBar)
      .barBackgroundBlurStyle(BlurStyle.NONE)
      .barFloatingStyle(this.floatingStyle)
      .visibility(this.wideLayout && this.activeChat && this.splitWidth > 0 && this.splitWidth < 600 ?
        Visibility.None : Visibility.Visible)
      .width(this.wideLayout ? (this.splitWidth >= 900 ? 380 : 320) : '100%').height(LayoutPolicy.matchParent)
      .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.TOP, LayoutSafeAreaEdge.BOTTOM])
      .padding({ bottom: this.useFloatingBar ? 0 : this.barGap })
      .backgroundColor($r('app.color.start_window_background'))
      if (this.wideLayout) {
        if (this.splitWidth >= 600) {
          Divider().vertical(true).strokeWidth(1).color($r('sys.color.ohos_id_color_list_separator'))
        }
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
