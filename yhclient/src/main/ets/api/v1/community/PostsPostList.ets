import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsPostListRequest {
  typ: number;
  baId: number;
  size: number;
  page: number;
}

export interface CommunityPostsPostListResultPostsItemGroup {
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
}

export interface CommunityPostsPostListResultPostsItem {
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
  amountNum?: number;
  senderNickname?: string;
  senderAvatar?: string;
  createTimeText?: string;
  group?: CommunityPostsPostListResultPostsItemGroup;
  isLiked?: string;
  isCollected?: number;
  isReward?: number;
  isVip?: number;
}

export interface CommunityPostsPostListResult {
  posts?: Array<CommunityPostsPostListResultPostsItem>;
  total?: number;
}

export class PostsPostList extends DataEndpoint<CommunityPostsPostListRequest, CommunityPostsPostListResult> {
  readonly path: string = '/v1/community/posts/post-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
