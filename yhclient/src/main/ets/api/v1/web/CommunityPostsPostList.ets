import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebCommunityPostsPostListRequest {
  typ: number;
  baId: number;
  size: number;
  page: number;
}

export interface WebCommunityPostsPostListResultPostsItemGroup {
  id?: number;
  groupId?: string;
  name?: string;
  introduction?: string;
  createBy?: string;
  createTime?: number;
  avatarId?: number;
  avatarUrl?: string;
  headcount?: number;
  readHistory?: number;
  category?: string;
}

export interface WebCommunityPostsPostListResultPostsItem {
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
  lastActive?: number;
  likeNum?: number;
  collectNum?: number;
  amountNum?: number;
  commentNum?: number;
  senderNickname?: string;
  senderAvatar?: string;
  createTimeText?: string;
  group?: WebCommunityPostsPostListResultPostsItemGroup;
  isLiked?: string;
  isCollected?: number;
  isReward?: number;
}

export interface WebCommunityPostsPostListResult {
  posts?: Array<WebCommunityPostsPostListResultPostsItem>;
  total?: number;
}

export class CommunityPostsPostList extends DataEndpoint<WebCommunityPostsPostListRequest, WebCommunityPostsPostListResult> {
  readonly path: string = '/v1/community/posts/post-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
