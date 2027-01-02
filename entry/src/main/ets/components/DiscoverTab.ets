import { LakeCard } from './LakeCard';
import { HdsNavigation, HdsNavigationTitleMode, HdsNavDestination } from '@kit.UIDesignKit';
import { gradientTitle, pullTitle, titleAction } from './GradientTitle';
import { SegmentBar } from './SegmentBar';
import { SubHeaderV2, SubHeaderV2OperationItem, SubHeaderV2OperationType, SubHeaderV2Title } from '@kit.ArkUI';
import { LAKE_TITLES, LakeSection, LakeSource } from '../viewmodel/LakeSource';
import { ActionIcon } from './ActionIcon';
import { PageTail } from './PageTail';
import { ChatImage } from './ChatImage';
import { articleBlocks } from '../viewmodel/ArticleBlocks';
import type { ArticleBlock } from '../viewmodel/ArticleBlocks';
import { Motion, LoadingRows } from './Motion';
import { freshRows, actionError, conversation } from '../viewmodel/Actions';
import { Avatar } from './Avatar';
import type { Conversation, SessionScope } from 'yhclient';
import type { CommunityPostsPostListRecommendResultPostsItem, CommunitySearchResultPostsItem, LakesideListResultListItem,
  CommunityPostsPostDetailResultPost, CommunityCommentCommentListResultCommentsItem } from 'yhclient';

type ArticleRow = CommunityPostsPostListRecommendResultPostsItem | CommunitySearchResultPostsItem;

@ComponentV2
export struct DiscoverTab {
  @Require @Param session: SessionScope;
  @Param endOffset: number = 0;
  @Event onDetail: (item: Conversation) => void = () => {};
  @Event onExpired: () => void = () => {};
  @Local busy: boolean = false;
  @Local error: string = '';
  @Local query: string = '';
  @Param lake: boolean = false;
  @Local posts: ArticleRow[] = [];
  private readonly sections: LakeSection[] = LAKE_TITLES.map((_title: string, index: number) => new LakeSection(index));
  private lakeRequest: number = 0;
  private feed: LakeSource = new LakeSource();
  private lakeHomeScroller: Scroller = new Scroller();
  private homeScroller: ListScroller = new ListScroller();
  private articleScroller: ListScroller = new ListScroller();
  private detailScroller: Scroller = new Scroller();
  private lakeScroller: Scroller = new Scroller();
  @Local lakeCount: number = 0;
  @Local columns: number = 2;
  @Local selectedLakeItem?: LakesideListResultListItem;
  @Local category: number = 0;
  @Local more: boolean = false;
  @Consumer() statusInset: number = 0;
  private paths: NavPathStack = new NavPathStack();
  @Local blocks: ArticleBlock[] = [];
  @Local expandedImage: number = -1;
  @Local pressed: string = '';
  @Local reaction: string = '';
  @Local post?: CommunityPostsPostDetailResultPost;
  @Local comments: CommunityCommentCommentListResultCommentsItem[] = [];
  @Local reply: string = '';
  @Local postError: string = '';
  @Local posting: boolean = false;
  @Local moreComments: boolean = false;
  private commentPage: number = 0;
  private postId: number = 0;
  private page: number = 0;
  private keyword: string = '';
  private retryNext: boolean = false;
  private retryComments: boolean = false;
  private cursor: string = '';

  aboutToAppear(): void {
    this.refresh();
  }

  private refresh(): void {
    if (this.lake) {
      this.sections.forEach((section: LakeSection) => { this.loadSection(section); });
    } else {
      this.load();
    }
  }

  private async loadSection(section: LakeSection): Promise<void> {
    if (section.loading) {
      return;
    }
    section.loading = true;
    section.error = '';
    try {
      const data = await this.session.api.lakeside.list.execute({
        tab: section.tab, cursor: '', keyword: '', size: 8, excludeCommunity: false
      });
      if (this.session.isActive()) {
        section.items = data.list ?? [];
      }
    } catch (error) {
      section.error = actionError(this.session, error as Error, this.onExpired);
    } finally {
      section.loading = false;
    }
  }

  private openLake(tab: number, search: boolean = false): void {
    this.query = '';
    this.paths.pushPath({ name: search ? '搜索湖畔' : LAKE_TITLES[tab] });
    this.resetLake(tab, !search);
  }

  private resetLake(tab: number, fetch: boolean): void {
    this.lakeRequest++;
    this.busy = false;
    this.error = '';
    this.category = tab;
    this.more = false;
    this.lakeCount = 0;
    this.keyword = '';
    this.cursor = '';
    this.feed.update([], false);
    if (fetch) {
      this.load();
    }
  }

  private async load(next: boolean = false): Promise<void> {
    if (this.busy || (next && !this.more)) {
      return;
    }
    const request = this.lakeRequest;
    this.retryNext = next;
    this.busy = true;
    this.error = '';
    try {
      if (this.lake) {
        const word = next ? this.keyword : this.query.trim();
        const cursor = next ? this.cursor : '';
        const data = await this.session.api.lakeside.list.execute({ tab: this.category, cursor: cursor,
          keyword: word, size: 20, excludeCommunity: false });
        if (request !== this.lakeRequest || !this.session.isActive()) {
          return;
        }
        const added = this.feed.update(data.list ?? [], next);
        if (!next && this.lakeCount > 0) {
          this.lakeScroller.scrollEdge(Edge.Top);
        }
        this.lakeCount = this.feed.totalCount();
        this.keyword = word;
        this.cursor = data.nextCursor ?? '';
        this.more = added > 0 && !!data.hasMore && !!this.cursor && this.cursor !== cursor;
      } else {
        const page = next ? this.page + 1 : 1;
        const word = next ? this.keyword : this.query.trim();
        const posts: ArticleRow[] = [];
        let total = 0;
        if (word) {
          const search = await this.session.api.community.search.execute({ typ: 3, keyword: word, size: 20, page: page });
          for (const hit of search.posts ?? []) {
            posts.push(hit);
          }
        } else {
          const data = await this.session.api.community.postsPostListRecommend.execute({ size: 20, page: page });
          total = data.total ?? 0;
          for (const post of data.posts ?? []) {
            posts.push(post);
          }
        }
        this.keyword = word;
        const fresh = freshRows<ArticleRow>(next ? this.posts : [], posts, item => String(item.id || ''));
        this.posts = next ? this.posts.concat(fresh) : fresh;
        this.page = page;
        this.more = fresh.length > 0 && (total ? page * 20 < total : posts.length === 20);
      }
    } catch (error) {
      if (request === this.lakeRequest) {
        this.error = actionError(this.session, error as Error, this.onExpired);
      }
    } finally {
      if (request === this.lakeRequest) {
        this.busy = false;
      }
    }
  }

  private open(id: number): void {
    if (!id || this.posting) {
      return;
    }
    this.postId = id;
    this.post = undefined;
    this.blocks = [];
    this.expandedImage = -1;
    this.reaction = '';
    this.reply = '';
    this.comments = [];
    this.moreComments = false;
    this.paths.pushPath({ name: '文章详情' });
    this.update('read');
  }

  private async update(action: string): Promise<void> {
    if (this.posting || (action === 'more' && (!this.moreComments || !this.paths.size()))) {
      return;
    }
    this.retryComments = action === 'more';
    this.posting = true;
    this.postError = '';
    const api = this.session.api.community;
    const id = this.postId;
    try {
      if (action === 'like') {
        await api.postsPostLike.execute({ id: id });
      } else if (action === 'collect') {
        await api.postsPostCollect.execute({ id: id });
      } else if (action === 'reply') {
        await api.commentComment.execute({ postId: id, commentId: 0, content: this.reply.trim() });
        this.reply = '';
      }
      if (action !== 'more') {
        const post = (await api.postsPostDetail.execute({ id: id })).post;
        if (!post) {
          this.postError = '文章已不可用';
          return;
        }
        if (!this.session.isActive()) {
          return;
        }
        if (!this.post || this.post.content !== post.content || this.post.contentType !== post.contentType) {
          this.blocks = articleBlocks(post.content || '', post.contentType || 1);
        }
        this.post = post;
        if (action === 'like' || action === 'collect') {
          this.getUIContext().animateTo({ duration: 130, curve: Curve.EaseOut, onFinish: () => {
            if (this.paths.size() && this.postId === id) {
              Motion.expand(this.getUIContext(), () => { this.reaction = ''; });
            }
          } }, () => { this.reaction = action; });
        }
        if (action !== 'read' && !this.lake) {
          this.posts = this.posts.map((item: ArticleRow) => {
            if (item.id === id) {
              item.likeNum = post.likeNum;
              item.commentNum = post.commentNum;
            }
            return item;
          });
        }
      }
      if (action !== 'like' && action !== 'collect') {
        const page = action === 'more' ? this.commentPage + 1 : 1;
        const data = await api.commentCommentList.execute({ postId: id, size: 20, page: page });
        const fresh = freshRows<CommunityCommentCommentListResultCommentsItem>(page === 1 ? [] : this.comments,
          data.comments ?? [], item => String(item.id || ''));
        this.comments = page === 1 ? fresh : this.comments.concat(fresh);
        this.commentPage = page;
        this.moreComments = fresh.length > 0 && (data.total ? page * 20 < data.total : data.comments?.length === 20);
      }
    } catch (error) {
      this.postError = actionError(this.session, error as Error, this.onExpired);
    } finally {
      this.posting = false;
    }
  }

  @Builder
  destination(name: string) {
    HdsNavDestination() {
      if (name === '文章详情') {
        this.articleContent()
      } else if (name === '湖畔详情') {
        Scroll(this.detailScroller) {
          if (this.selectedLakeItem) {
            this.lakeCard(this.selectedLakeItem, false)
          }
        }.align(Alignment.Top).width('100%').height('100%').padding({ left: 16, right: 16, bottom: this.endOffset })
      } else {
        this.lakeBrowser(name === '搜索湖畔')
      }
    }.titleBar(gradientTitle(name))
    .bindToScrollable([name === '文章详情' ? this.articleScroller : name === '湖畔详情' ? this.detailScroller : this.lakeScroller])
    .backgroundColor($r('app.color.start_window_background'))
  }

  @Builder
  articleContent() {
    Column({ space: 10 }) {
      List({ space: 14, scroller: this.articleScroller }) {
        if (this.post) {
          ListItem() {
            Column({ space: 10 }) {
              Text(this.post.title || '文章').fontSize(Motion.heading).fontWeight(FontWeight.Bold)
              Row({ space: 8 }) {
                Avatar({ url: this.post.senderAvatar || '', name: this.post.senderNickname || '', avatarSize: 30 })
                Text(this.post.senderNickname || '').fontSize(14).opacity(0.65)
              }
              ForEach(this.blocks, (block: ArticleBlock, i: number) => {
                if (block.image) {
                  Stack() {
                    ChatImage({ url: block.image, preview: true, onOpen: () => {
                      Motion.expand(this.getUIContext(), () => { this.expandedImage = this.expandedImage === i ? -1 : i; });
                    } })
                  }.width('100%').height(this.expandedImage === i ? 420 : 160).borderRadius(Motion.field).clip(true)
                  .backgroundColor($r('app.color.skeleton')).accessibilityGroup(true)
                  .accessibilityText((this.expandedImage === i ? '收起图片 ' : '展开图片 ') + block.text)
                } else if (block.text.trim()) {
                  Text(block.text).fontSize(Motion.body).lineHeight('25fp').copyOption(CopyOptions.LocalDevice)
                }
              })
              Row() {
                ActionIcon({ icon: $r('sys.symbol.heart'), label: this.post.isLiked ? '取消点赞' : '点赞', selected: !!this.post.isLiked })
                  .scale({ x: this.reaction === 'like' ? 1.1 : 1, y: this.reaction === 'like' ? 1.1 : 1 })
                  .onClick(() => { this.update('like'); })
                Text(String(this.post.likeNum ?? 0)).fontSize(Motion.caption)
                ActionIcon({ icon: $r('sys.symbol.star'), label: this.post.isCollected ? '取消收藏' : '收藏', selected: !!this.post.isCollected })
                  .scale({ x: this.reaction === 'collect' ? 1.1 : 1, y: this.reaction === 'collect' ? 1.1 : 1 })
                  .onClick(() => { this.update('collect'); })
              }.enabled(!this.posting)
              Divider()
              Text('评论 ' + (this.post.commentNum ?? 0)).fontWeight(FontWeight.Medium)
            }.width('100%').alignItems(HorizontalAlign.Start)
          }
          ForEach(this.comments, (item: CommunityCommentCommentListResultCommentsItem) => {
            ListItem() {
              Row({ space: 10 }) {
                Avatar({ url: item.senderAvatar || '', name: item.senderNickname || '', avatarSize: 32 })
                Column({ space: 5 }) {
                  Text(item.senderNickname || '').fontSize(Motion.caption).opacity(0.65)
                  Text(item.content || '').copyOption(CopyOptions.LocalDevice)
                }.alignItems(HorizontalAlign.Start).layoutWeight(1)
              }.alignItems(VerticalAlign.Top)
            }
          })
          if (this.moreComments && !this.posting && !this.postError) {
            ListItem() { PageTail({ onNext: () => { this.update('more'); } }) }
          }
        } else if (this.posting) {
          ListItem() { LoadingRows({ label: '正在读取文章' }) }
        }
      }.layoutWeight(1).width('100%')
      if (this.posting && this.post) {
        LoadingProgress().width(24).height(24)
      } else if (this.postError) {
        Row() {
          Text(this.postError).layoutWeight(1)
          ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重试加载文章或评论' })
            .onClick(() => { this.update(this.retryComments ? 'more' : 'read'); })
        }
      }
      if (this.post) {
        Row({ space: 8 }) {
          TextInput({ text: this.reply, placeholder: '写评论' }).layoutWeight(1).onChange((s: string) => { this.reply = s; })
          ActionIcon({ icon: $r('sys.symbol.arrow_up'), label: '发布' }).enabled(!!this.reply.trim()).onClick(() => { this.update('reply'); })
        }.enabled(!this.posting)
      }
    }.width('100%').height('100%').padding({ left: 18, right: 18, top: 18, bottom: 18 + this.endOffset })
  }

  private press(event: TouchEvent, key: string): void {
    if (event.type === TouchType.Down) {
      this.pressed = key;
    } else if (this.pressed === key) {
      this.pressed = '';
    }
  }

  private loadNearEnd(last: number): void {
    if (this.more && !this.busy && !this.error && last >= 0 && last + 6 >= this.lakeCount) {
      this.load(true);
    }
  }

  @Builder
  lakeFooter() {
    Row() {
      if (this.busy) {
        LoadingProgress().width(26).height(26).accessibilityText('正在加载湖畔')
      } else if (this.more && !this.error) {
        PageTail({ onNext: () => { this.loadNearEnd(this.lakeCount - 1); } })
      }
    }.width('100%').justifyContent(FlexAlign.Center).height(46 + this.endOffset)
    .padding({ top: 8, bottom: 12 + this.endOffset })
  }

  @Builder
  lakeFlow() {
    if (this.lakeCount > 0) {
      WaterFlow({ footer: this.lakeFooter(), layoutMode: WaterFlowLayoutMode.SLIDING_WINDOW,
        scroller: this.lakeScroller }) {
        LazyForEach(this.feed, (item: LakesideListResultListItem) => {
          FlowItem() {
            this.lakeCard(item, false)
          }.width('100%')
        }, (item: LakesideListResultListItem, index: number) => this.feed.key(item, index))
      }
      .columnsTemplate('1fr '.repeat(this.columns).trim()).columnsGap(10).rowsGap(10)
      .width('100%').layoutWeight(1)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
      .onAreaChange((_old: Area, area: Area) => {
        const width = Number(area.width);
        this.columns = width < 280 ? 1 : width >= 760 ? 4 : width >= 540 ? 3 : 2;
      })
      .onScrollIndex((_first: number, last: number) => { this.loadNearEnd(last); })
      .onReachEnd(() => { this.loadNearEnd(this.lakeCount - 1); })
    } else if (this.busy) {
      LoadingRows({ label: '正在加载湖畔' })
    } else if (!this.error) {
      Text('暂无内容').opacity(0.6).margin({ top: 40 })
    }
  }

  @Builder
  lakeCard(item: LakesideListResultListItem, preview: boolean) {
    LakeCard({ item: item, preview: preview })
    .width('100%').height(preview ? '100%' : undefined)
    .accessibilityGroup(preview || item.type === 1 || item.type === 3)
    .accessibilityDescription(item.type === 1 ? '查看群聊资料' : item.type === 3 ? '打开文章' : preview ? '查看详情' : '')
    .scale({ x: this.pressed && this.pressed === item.sourceId ? 0.98 : 1,
      y: this.pressed && this.pressed === item.sourceId ? 0.98 : 1 })
    .animation({ duration: 120, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (item.type === 1 || item.type === 3) {
        this.press(event, item.sourceId || '');
      }
    })
    .onClick(() => {
      if (item.type === 1) {
        this.onDetail(conversation(item.source?.chatId || item.sourceId || '', 2, item.source?.nickname || '', item.source?.avatarUrl || ''));
      } else if (item.type === 3) {
        this.open(Number(item.sourceId));
      } else if (preview) {
        this.selectedLakeItem = item;
        this.paths.pushPath({ name: '湖畔详情' });
      }
    })
  }

  @Builder
  lakeSection(section: LakeSection) {
    Column() {
      SubHeaderV2({
        title: new SubHeaderV2Title({ primaryTitle: LAKE_TITLES[section.tab] }),
        operationType: SubHeaderV2OperationType.TEXT_ARROW,
        operationItems: [new SubHeaderV2OperationItem({
          content: '更多', action: () => { this.openLake(section.tab); }
        })]
      })
      if (section.items.length > 0) {
        List({ space: 10 }) {
          ForEach(section.items, (item: LakesideListResultListItem) => {
            ListItem() {
              this.lakeCard(item, true)
            }.width('64%').constraintSize({ maxWidth: 252 }).height('100%')
          })
        }.listDirection(Axis.Horizontal).scrollBar(BarState.Off).width('100%').height('128fp')
        .contentStartOffset(16).contentEndOffset(16)
        .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
      } else if (section.loading) {
        Stack() {
          LoadingProgress().width(28).height(28).accessibilityText('正在加载' + LAKE_TITLES[section.tab])
        }.width('100%').height('128fp')
      } else if (!section.error) {
        Text('暂无内容').fontSize(14).opacity(0.6).margin(16)
      }
      if (section.error) {
        Row() {
          Text(section.error).fontSize(14).fontColor($r('sys.color.ohos_id_color_warning')).layoutWeight(1)
          ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重新加载' + LAKE_TITLES[section.tab] })
            .onClick(() => { this.loadSection(section); })
        }.padding({ left: 16, right: 8 })
      }
    }.width('100%')
  }

  @Builder
  lakeHome() {
    Scroll(this.lakeHomeScroller) {
      Column({ space: 12 }) {
        ForEach(this.sections, (section: LakeSection) => {
          this.lakeSection(section)
        }, (section: LakeSection) => section.tab.toString())
      }.width('100%').padding({ bottom: this.endOffset + 12 })
    }.width('100%').height('100%').align(Alignment.TopStart)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
  }

  @Builder
  loadError() {
    if (this.error) {
      Row() {
        Text(this.error).fontSize(14).fontColor($r('sys.color.ohos_id_color_warning')).layoutWeight(1)
        ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重试加载' }).onClick(() => { this.load(this.retryNext); })
      }
    }
  }

  @Builder
  lakeBrowser(search: boolean) {
    Column({ space: 10 }) {
      if (search) {
        Search({ value: this.query, placeholder: '搜索湖畔' }).searchButton('搜索').defaultFocus(true)
          .onChange((word: string) => {
            this.query = word;
            if (!word.trim()) {
              this.resetLake(this.category, false);
            }
          })
          .onSubmit(() => { this.resetLake(this.category, !!this.query.trim()); })
        SegmentBar({ labels: LAKE_TITLES, selected: this.category,
          onSelect: (tab: number) => { this.resetLake(tab, !!this.query.trim()); } })
      }
      this.loadError()
      if (!search || this.busy || this.keyword || this.error) {
        this.lakeFlow()
      }
    }.width('100%').height('100%').padding({ left: 16, right: 16 })
  }

  @Builder
  community() {
    Column({ space: 10 }) {
      Search({ value: this.query, placeholder: '搜索社区文章' }).searchButton('搜索')
        .onChange((s: string) => { this.query = s; }).onSubmit(() => { this.load(); })
      this.loadError()
      List({ space: 12, scroller: this.homeScroller }) {
        ForEach(this.posts, (post: ArticleRow) => {
          ListItem() {
            Column({ space: 10 }) {
              Row({ space: 8 }) {
                Avatar({ url: post.senderAvatar || '', name: post.senderNickname || '', avatarSize: 28 })
                Text(post.senderNickname || '').fontSize(14).layoutWeight(1)
                Text(post.createTimeText || '').fontSize(12).opacity(0.6)
              }.width('100%')
              if (post.title) {
                Text(post.title).fontSize(18).fontWeight(FontWeight.Medium).maxLines(2)
              }
              Text(post.content || '').fontSize(Motion.body).lineHeight('24fp').maxLines(4).textOverflow({ overflow: TextOverflow.Ellipsis })
              Text((post.likeNum ?? 0) + ' 赞    ' + (post.commentNum ?? 0) + ' 评论').fontSize(Motion.caption).opacity(0.6)
            }.alignItems(HorizontalAlign.Start).width('100%').padding(16).backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
            .scale({ x: this.pressed === String(post.id) ? 0.98 : 1, y: this.pressed === String(post.id) ? 0.98 : 1 })
            .animation({ duration: 120, curve: Curve.EaseOut })
            .onTouch((event: TouchEvent) => { this.press(event, String(post.id)); })
          }.onClick(() => { this.open(post.id || 0); })
        })
        if (this.busy && !this.posts.length) {
          ListItem() { LoadingRows({ label: '正在加载社区' }) }
        } else if (this.busy) {
          ListItem() { LoadingProgress().width(28).height(28) }
        } else if (this.more && !this.error) {
          ListItem() { PageTail({ onNext: () => { this.load(true); } }) }
        } else if (!this.error && !this.posts.length) {
          ListItem() { Text('暂无内容').opacity(0.6).width('100%').textAlign(TextAlign.Center) }
        }
      }.layoutWeight(1).width('100%').contentEndOffset(this.endOffset + 12)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
      .opacity(this.busy && !this.posts.length ? 0.65 : 1)
      .animation({ duration: 200, curve: Curve.EaseOut })
    }.height('100%').padding({ left: 16, right: 16 })
  }

  @Builder
  lakeNavigation() {
    HdsNavigation(this.paths) {
      this.lakeHome()
    }.titleBar(gradientTitle('湖畔', [
      titleAction('搜索湖畔', $r('sys.symbol.magnifyingglass'), () => { this.openLake(0, true); }),
      titleAction('刷新湖畔', $r('sys.symbol.arrow_clockwise'), () => { this.refresh(); })
    ]))
    .titleMode(HdsNavigationTitleMode.FREE)
    .bindToScrollable([this.lakeHomeScroller])
    .navDestination(this.destination)
    .mode(NavigationMode.Stack)
    .backgroundColor($r('app.color.start_window_background'))
  }

  build() {
    if (this.lake) {
      this.lakeNavigation()
    } else {
      HdsNavigation(this.paths) {
        this.community()
      }.titleBar(gradientTitle('社区', [
        titleAction('刷新社区', $r('sys.symbol.arrow_clockwise'), () => { this.refresh(); }, !this.busy)
      ]))
      .bindToScrollable([this.homeScroller])
      .navDestination(this.destination)
      .mode(NavigationMode.Stack)
      .titleMode(HdsNavigationTitleMode.FREE)
      .parallelGesture(PanGesture({ direction: PanDirection.Down, distance: 24 })
        .onActionStart((event: GestureEvent) => {
          pullTitle(event, this.statusInset, this.paths, this.homeScroller);
        }))
      .backgroundColor($r('app.color.start_window_background'))
    }
  }
}
