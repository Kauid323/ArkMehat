import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityCommentCommentListRequest {
  postId: number;
  size: number;
  page: number;
}

export interface CommunityCommentCommentListResultCommentsItem {
  id?: number;
  postId?: number;
  parentId?: number;
  senderId?: string;
  sender_nicknameId?: number;
  sender_avatarUd?: number;
  content?: string;
  delTime?: number;
  createTime?: number;
  likeNum?: number;
  repliesNum?: number;
  amountNum?: number;
  auditStatus?: number;
  replies?: Object[];
  senderNickname?: string;
  senderAvatar?: string;
  createTimeText?: string;
  isLiked?: string;
  isReward?: number;
  isVip?: number;
}

export interface CommunityCommentCommentListResult {
  comments?: Array<CommunityCommentCommentListResultCommentsItem>;
  isAdmin?: number;
  total?: number;
}

export class CommentCommentList extends DataEndpoint<CommunityCommentCommentListRequest, CommunityCommentCommentListResult> {
  readonly path: string = '/v1/community/comment/comment-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
