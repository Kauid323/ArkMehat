import { Motion, LoadingRows } from './Motion';
import { actionError, conversation } from '../viewmodel/Actions';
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
  @Local entries: LakesideListResultListItem[] = [];
  @Local category: number = 0;
  @Local more: boolean = false;
  @Local opened: boolean = false;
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
  private cursor: string = '';

  aboutToAppear(): void {
    this.load();
  }

  private async load(next: boolean = false): Promise<void> {
    if (this.busy) {
      return;
    }
    this.busy = true;
    this.error = '';
    try {
      if (this.lake) {
        const word = next ? this.keyword : this.query.trim();
        const cursor = next ? this.cursor : '';
        const data = await this.session.api.lakeside.list.execute({ tab: this.category, cursor: cursor,
          keyword: word, size: 20, excludeCommunity: false });
        this.entries = next ? this.entries.concat(data.list ?? []) : data.list ?? [];
        this.keyword = word;
        this.cursor = data.nextCursor ?? '';
        this.more = !!data.hasMore && !!this.cursor && this.cursor !== cursor;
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
        this.posts = next ? this.posts.concat(posts) : posts;
        this.page = page;
        this.more = posts.length > 0 && (total ? this.posts.length < total : posts.length === 20);
      }
    } catch (error) {
      this.error = actionError(this.session, error as Error, this.onExpired);
    } finally {
      this.busy = false;
    }
  }

  private open(id: number): void {
    if (!id || this.posting) {
      return;
    }
    this.postId = id;
    this.post = undefined;
    this.reply = '';
    this.comments = [];
    this.moreComments = false;
    this.opened = true;
    this.update('read');
  }

  private async update(action: string): Promise<void> {
    if (this.posting) {
      return;
    }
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
        this.post = (await api.postsPostDetail.execute({ id: id })).post;
        if (!this.post) {
          this.postError = '文章已不可用';
          return;
        }
      }
      if (action !== 'like' && action !== 'collect') {
        const page = action === 'more' ? this.commentPage + 1 : 1;
        const data = await api.commentCommentList.execute({ postId: id, size: 20, page: page });
        this.comments = page === 1 ? data.comments ?? [] : this.comments.concat(data.comments ?? []);
        this.commentPage = page;
        this.moreComments = !!data.comments?.length && this.comments.length < (data.total ?? 0);
      }
    } catch (error) {
      this.postError = actionError(this.session, error as Error, this.onExpired);
    } finally {
      this.posting = false;
    }
  }

  @Builder
  article() {
    Column({ space: 10 }) {
      List({ space: 14 }) {
        if (this.post) {
          ListItem() {
            Column({ space: 10 }) {
              Text(this.post.title || '文章').fontSize(Motion.heading).fontWeight(FontWeight.Bold)
              Text(this.post.senderNickname || '').fontSize(14).opacity(0.65)
              Text(this.post.content || '').lineHeight(25).copyOption(CopyOptions.LocalDevice)
              Row() {
                Button((this.post.isLiked ? '已赞 ' : '点赞 ') + (this.post.likeNum ?? 0))
                  .buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.update('like'); })
                Button(this.post.isCollected ? '取消收藏' : '收藏').buttonStyle(ButtonStyleMode.TEXTUAL)
                  .onClick(() => { this.update('collect'); })
              }.enabled(!this.posting)
              Divider()
              Text('评论 ' + (this.post.commentNum ?? 0)).fontWeight(FontWeight.Medium)
            }.width('100%').alignItems(HorizontalAlign.Start)
          }
          ForEach(this.comments, (item: CommunityCommentCommentListResultCommentsItem) => {
            ListItem() {
              Column({ space: 5 }) {
                Text(item.senderNickname || '').fontSize(Motion.caption).opacity(0.65)
                Text(item.content || '').copyOption(CopyOptions.LocalDevice)
              }.alignItems(HorizontalAlign.Start)
            }
          })
          if (this.moreComments) {
            ListItem() { Button('更多评论').onClick(() => { this.update('more'); }) }
          }
        }
      }.layoutWeight(1).width('100%')
      if (this.posting) {
        LoadingProgress().width(24).height(24)
      } else if (this.postError) {
        Button(this.postError + ' · 重试').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.update('read'); })
      }
      if (this.post) {
        Row({ space: 8 }) {
          TextInput({ text: this.reply, placeholder: '写评论' }).layoutWeight(1).onChange((s: string) => { this.reply = s; })
          Button('发布').enabled(!!this.reply.trim()).onClick(() => { this.update('reply'); })
        }.enabled(!this.posting)
      }
    }.width('100%').height('100%').padding(18)
  }

  @Builder
  lakeCard(item: LakesideListResultListItem) {
    Column({ space: 8 }) {
      Text((['', '群聊', '分区', '文章', '产品'][item.type || 0] || '湖畔') + '  ·  ' +
        (item.publisher?.nickname || item.source?.senderNickname || item.sourceId || '')).fontSize(Motion.caption).opacity(0.6)
      Text(item.source?.nickname || item.source?.title || item.source?.name || item.content?.name || item.sourceId || '')
        .fontSize(18).fontWeight(FontWeight.Medium)
      Text(item.content?.caption || item.source?.introduction || item.content?.description || item.content?.introduction ||
        item.source?.content || (item.type === 2 ? (item.source?.postNum ?? 0) + ' 篇文章' : '')).fontSize(Motion.body).lineHeight(22)
      if (item.content?.url) {
        Text(item.content.url).copyOption(CopyOptions.LocalDevice).fontSize(Motion.caption)
      }
    }.width('100%').alignItems(HorizontalAlign.Start).padding(16).borderRadius(Motion.card).backgroundColor($r('app.color.profile_card'))
    .onClick(() => {
      if (item.type === 1) {
        this.onDetail(conversation(item.source?.chatId || item.sourceId || '', 2, item.source?.nickname || '', item.source?.avatarUrl || ''));
      } else if (item.type === 3) {
        this.open(Number(item.sourceId));
      }
    })
  }

  build() {
    Navigation() {
      Column({ space: 10 }) {
        Search({ value: this.query, placeholder: this.lake ? '搜索湖畔' : '搜索社区文章' }).searchButton('搜索')
          .onChange((s: string) => { this.query = s; }).onSubmit(() => { this.load(); })
        if (this.lake) {
          Row() {
            ForEach(['推荐', '群聊', '文章', '产品'], (label: string, i: number) => {
              Button(label).fontSize(14).layoutWeight(1).height(34)
                .buttonStyle(this.category === i ? ButtonStyleMode.EMPHASIZED : ButtonStyleMode.TEXTUAL)
                .onClick(() => { this.category = i; this.entries = []; this.more = false; this.load(); })
            })
          }.enabled(!this.busy)
        }
        if (this.error) {
          Text(this.error).fontSize(14).fontColor($r('sys.color.ohos_id_color_warning'))
        }
        List({ space: 12 }) {
          if (this.lake) {
            ForEach(this.entries, (item: LakesideListResultListItem) => {
              ListItem() { this.lakeCard(item) }
            })
          } else {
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
                  Text(post.content || '').fontSize(Motion.body).lineHeight(22).maxLines(4).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text((post.likeNum ?? 0) + ' 赞    ' + (post.commentNum ?? 0) + ' 评论').fontSize(Motion.caption).opacity(0.6)
                }.alignItems(HorizontalAlign.Start).width('100%').padding(16).backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
              }.onClick(() => { this.open(post.id || 0); })
            })
          }
          if (this.busy) {
            ListItem() { LoadingProgress().width(28).height(28) }
          } else if (this.more) {
            ListItem() { Button('加载更多').width('100%').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.load(true); }) }
          } else if (!this.error && !(this.lake ? this.entries.length : this.posts.length)) {
            ListItem() { Text('暂无内容').opacity(0.6).width('100%').textAlign(TextAlign.Center) }
          }
        }.layoutWeight(1).width('100%').contentEndOffset(this.endOffset + 12)
      }.height('100%').padding({ left: 16, right: 16 })
      .bindSheet($$this.opened, this.article(), { height: SheetSize.LARGE, showClose: true })
    }.title(this.lake ? '湖畔' : '社区')
    .menus([{ value: '刷新', icon: $r('sys.symbol.arrow_clockwise'), action: () => { this.load(); } }])
    .mode(NavigationMode.Stack)
    .titleMode(NavigationTitleMode.Free)
    .backgroundColor($r('app.color.start_window_background'))
  }
}
