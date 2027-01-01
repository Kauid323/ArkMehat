import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsPostListRecommendRequest {
  size: number;
  page: number;
}

export interface CommunityPostsPostListRecommendResultPostsItemGroup {
  id?: number;
  groupId?: string;
  name?: string;
  introduction?: string;
  createBy?: string;
  createTime?: number;
  avatarId?: number;
  del_flag?: number;
  avatarUrl?: string;
  headcount?: number;
  readHistory?: number;
  alwaysAgree?: number;
  categoryId?: number;
  category?: string;
  private?: number;
  banId?: number;
  gag?: number;
  gagBy?: string;
  msgTypeLimit?: string;
  keyword?: string;
  hideMember?: number;
  allowRecommend?: number;
  blockFriends?: number;
  autoDeleteMessage?: number;
}

export interface CommunityPostsPostListRecommendResultPostsItem {
  id?: number;
  baId?: number;
  senderId?: string;
  senderNicknameId?: number;
  senderAvatarId?: number;
  groupId?: string;
  title?: string;
  contentType?: number;
  content?: string;
  delTime?: number;
  createTime?: number;
  updateTime?: number;
  editTime?: number;
  lastActive?: number;
  likeNum?: number;
  commentNum?: number;
  collectNum?: number;
  isDraft?: number;
  isSticky?: number;
  amountNum?: number;
  auditStatus?: number;
  delBy?: string;
  senderNickname?: string;
  senderAvatar?: string;
  createTimeText?: string;
  group?: CommunityPostsPostListRecommendResultPostsItemGroup;
  isLiked?: string;
  isCollected?: number;
  isReward?: number;
  isVip?: number;
  score?: number;
}

export interface CommunityPostsPostListRecommendResult {
  posts?: Array<CommunityPostsPostListRecommendResultPostsItem>;
  total?: number;
}

export class PostsPostListRecommend extends DataEndpoint<CommunityPostsPostListRecommendRequest, CommunityPostsPostListRecommendResult> {
  readonly path: string = '/v1/community/posts/post-list-recommend';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
