import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsPostDetailRequest {
  id: number;
}

export interface CommunityPostsPostDetailResultBa {
  id?: number;
  name?: string;
  avatar?: string;
  delTime?: number;
  createTime?: number;
  lastActive?: number;
  memberNum?: number;
  postNum?: number;
  groupNum?: number;
  createTimeText?: string;
  isFollowed?: string;
}

export interface CommunityPostsPostDetailResultPostGroup {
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

export interface CommunityPostsPostDetailResultPostBa {
  id?: number;
  name?: string;
  avatar?: string;
  delTime?: number;
  createTime?: number;
  lastActive?: number;
  memberNum?: number;
  postNum?: number;
  groupNum?: number;
}

export interface CommunityPostsPostDetailResultPost {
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
  senderAvatar?: string;
  createTimeText?: string;
  group?: CommunityPostsPostDetailResultPostGroup;
  ba?: CommunityPostsPostDetailResultPostBa;
  isLiked?: number;
  isCollected?: number;
  isReward?: number;
  isVip?: number;
}

export interface CommunityPostsPostDetailResult {
  ba?: CommunityPostsPostDetailResultBa;
  isAdmin?: number;
  post?: CommunityPostsPostDetailResultPost;
}

export class PostsPostDetail extends DataEndpoint<CommunityPostsPostDetailRequest, CommunityPostsPostDetailResult> {
  readonly path: string = '/v1/community/posts/post-detail';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
