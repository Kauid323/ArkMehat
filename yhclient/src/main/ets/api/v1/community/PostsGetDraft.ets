import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsGetDraftRequest {
  baId: number;
  draftId: number;
}

export interface CommunityPostsGetDraftResultPostsGroup {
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

export interface CommunityPostsGetDraftResultPosts {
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
  group?: CommunityPostsGetDraftResultPostsGroup;
  isLiked?: string;
  isCollected?: number;
  isReward?: number;
  isVip?: number;
}

export interface CommunityPostsGetDraftResult {
  posts?: CommunityPostsGetDraftResultPosts;
}

export class PostsGetDraft extends DataEndpoint<CommunityPostsGetDraftRequest, CommunityPostsGetDraftResult> {
  readonly path: string = '/v1/community/posts/get-draft';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
