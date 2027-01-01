import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunitySearchRequest {
  typ: number;
  keyword: string;
  size: number;
  page: number;
}

export interface CommunitySearchResultPostsItemGroup {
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

export interface CommunitySearchResultPostsItemBa {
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

export interface CommunitySearchResultPostsItem {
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
  group?: CommunitySearchResultPostsItemGroup;
  ba?: CommunitySearchResultPostsItemBa;
  isLiked?: number;
  isCollected?: number;
  isReward?: number;
  isVip?: number;
}

export interface CommunitySearchResult {
  ba?: Object[];
  posts?: Array<CommunitySearchResultPostsItem>;
}

export class Search extends DataEndpoint<CommunitySearchRequest, CommunitySearchResult> {
  readonly path: string = '/v1/community/search';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
