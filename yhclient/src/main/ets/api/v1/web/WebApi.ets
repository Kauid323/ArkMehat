import { BotBotInfo } from './BotBotInfo';
import { BotBotLinkReset } from './BotBotLinkReset';
import { CommonGetVersion } from './CommonGetVersion';
import { CommunityCFollowingBaList } from './CommunityCFollowingBaList';
import { CommunityPostsPostList } from './CommunityPostsPostList';
import { CommunityCInfo } from './CommunityCInfo';
import { DocumentMenus } from './DocumentMenus';
import { DocumentDetail } from './DocumentDetail';
import { GroupGroupInfo } from './GroupGroupInfo';
import { MiscUpdates } from './MiscUpdates';
import { RssRecommendList } from './RssRecommendList';
import { RssRecommendApply } from './RssRecommendApply';
import { UserInfo } from './UserInfo';
import { UserHomepage } from './UserHomepage';
import { UserGoldCoinIncreaseDecreaseRecord } from './UserGoldCoinIncreaseDecreaseRecord';
import { ApiClient } from '../../../network/ApiClient';

export class WebApi {
  readonly botBotInfo: BotBotInfo;
  readonly botBotLinkReset: BotBotLinkReset;
  readonly commonGetVersion: CommonGetVersion;
  readonly communityCFollowingBaList: CommunityCFollowingBaList;
  readonly communityPostsPostList: CommunityPostsPostList;
  readonly communityCInfo: CommunityCInfo;
  readonly documentMenus: DocumentMenus;
  readonly documentDetail: DocumentDetail;
  readonly groupGroupInfo: GroupGroupInfo;
  readonly miscUpdates: MiscUpdates;
  readonly rssRecommendList: RssRecommendList;
  readonly rssRecommendApply: RssRecommendApply;
  readonly userInfo: UserInfo;
  readonly userHomepage: UserHomepage;
  readonly userGoldCoinIncreaseDecreaseRecord: UserGoldCoinIncreaseDecreaseRecord;

  constructor(client: ApiClient) {
    this.botBotInfo = new BotBotInfo(client);
    this.botBotLinkReset = new BotBotLinkReset(client);
    this.commonGetVersion = new CommonGetVersion(client);
    this.communityCFollowingBaList = new CommunityCFollowingBaList(client);
    this.communityPostsPostList = new CommunityPostsPostList(client);
    this.communityCInfo = new CommunityCInfo(client);
    this.documentMenus = new DocumentMenus(client);
    this.documentDetail = new DocumentDetail(client);
    this.groupGroupInfo = new GroupGroupInfo(client);
    this.miscUpdates = new MiscUpdates(client);
    this.rssRecommendList = new RssRecommendList(client);
    this.rssRecommendApply = new RssRecommendApply(client);
    this.userInfo = new UserInfo(client);
    this.userHomepage = new UserHomepage(client);
    this.userGoldCoinIncreaseDecreaseRecord = new UserGoldCoinIncreaseDecreaseRecord(client);
  }
}
