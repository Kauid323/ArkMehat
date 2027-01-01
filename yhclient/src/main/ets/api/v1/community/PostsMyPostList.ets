import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsMyPostListRequest {
  size: number;
  page: number;
}

export interface CommunityPostsMyPostListResultPostsItemGroup {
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

export interface CommunityPostsMyPostListResultPostsItem {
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
  senderNickname?: string;
  auditStatus?: number;
  senderAvatar?: string;
  createTimeText?: string;
  group?: CommunityPostsMyPostListResultPostsItemGroup;
  isLiked?: string;
  isCollected?: number;
  isReward?: number;
  isVip?: number;
}

export interface CommunityPostsMyPostListResult {
  posts?: Array<CommunityPostsMyPostListResultPostsItem>;
  total?: number;
}

export class PostsMyPostList extends DataEndpoint<CommunityPostsMyPostListRequest, CommunityPostsMyPostListResult> {
  readonly path: string = '/v1/community/posts/my-post-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
