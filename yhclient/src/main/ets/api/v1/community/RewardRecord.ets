import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityRewardRecordRequest {
  typ: string;
  size: number;
  page: number;
}

export interface CommunityRewardRecordResultRewardsItemPost {
  id?: number;
  baId?: number;
  senderId?: string;
  senderNicknameId?: number;
  senderAvatarId?: number;
  groupId?: string;
  title?: string;
  contentType?: number;
  delTime?: number;
  createTime?: number;
  updateTime?: number;
  lastActive?: number;
  likeNum?: number;
  commentNum?: number;
  collectNum?: number;
  amountNum?: number;
  senderNickname?: string;
  senderAvatar?: string;
  createTimeText?: string;
  auditStatus?: number;
}

export interface CommunityRewardRecordResultRewardsItemSender {
  id?: number;
  user_id?: string;
  nickname?: string;
  avatar_url?: string;
}

export interface CommunityRewardRecordResultRewardsItemComment {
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
  senderNickname?: string;
  senderAvatar?: string;
  createTimeText?: string;
  isLiked?: string;
  isReward?: number;
}

export interface CommunityRewardRecordResultRewardsItem {
  id?: number;
  senderId?: string;
  recvId?: string;
  postId?: number;
  commentId?: number;
  amount?: number;
  recvAmount?: number;
  createTime?: number;
  reason?: string;
  remark?: string;
  post?: CommunityRewardRecordResultRewardsItemPost;
  sender?: CommunityRewardRecordResultRewardsItemSender;
  comment?: CommunityRewardRecordResultRewardsItemComment;
}

export interface CommunityRewardRecordResult {
  rewards?: Array<CommunityRewardRecordResultRewardsItem>;
  total?: number;
}

export class RewardRecord extends DataEndpoint<CommunityRewardRecordRequest, CommunityRewardRecordResult> {
  readonly path: string = '/v1/community/reward-record';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
