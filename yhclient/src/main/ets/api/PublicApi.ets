import { ApiClient } from '../network/ApiClient';
import { Get as CaptchaGet } from './v1/captcha/Get';
import { CheckVersionMobile as CheckCheckVersionMobile } from './v1/check/CheckVersionMobile';
import { GetLatestVersion as CheckGetLatestVersion } from './v1/check/GetLatestVersion';
import { CheckVersion as CheckCheckVersion } from './v1/check/CheckVersion';
import { Category as GroupCategory } from './v1/group/Category';
import { RecommendList as GroupRecommendList } from './v1/group/RecommendList';
import { QueryUploadHosts as MiscQueryUploadHosts } from './v1/misc/QueryUploadHosts';
import { Setting as MiscSetting } from './v1/misc/Setting';
import { GrayStatus as MiscGrayStatus } from './v1/misc/GrayStatus';
import { AutoUpdate as MiscAutoUpdate } from './v1/misc/AutoUpdate';
import { Create as ReportCreate } from './v1/report/Create';
import { Captcha as UserCaptcha } from './v1/user/Captcha';
import { ForgetPassword as UserForgetPassword } from './v1/user/ForgetPassword';
import { BanAppeal as UserBanAppeal } from './v1/user/BanAppeal';
import { GetVerificationCode as VerificationGetVerificationCode } from './v1/verification/GetVerificationCode';
import { GetEmailVerificationCode as VerificationGetEmailVerificationCode } from './v1/verification/GetEmailVerificationCode';
import { BotBotInfo as WebBotBotInfo } from './v1/web/BotBotInfo';
import { CommonGetVersion as WebCommonGetVersion } from './v1/web/CommonGetVersion';
import { CommunityCFollowingBaList as WebCommunityCFollowingBaList } from './v1/web/CommunityCFollowingBaList';
import { CommunityPostsPostList as WebCommunityPostsPostList } from './v1/web/CommunityPostsPostList';
import { CommunityCInfo as WebCommunityCInfo } from './v1/web/CommunityCInfo';
import { DocumentMenus as WebDocumentMenus } from './v1/web/DocumentMenus';
import { DocumentDetail as WebDocumentDetail } from './v1/web/DocumentDetail';
import { GroupGroupInfo as WebGroupGroupInfo } from './v1/web/GroupGroupInfo';
import { MiscUpdates as WebMiscUpdates } from './v1/web/MiscUpdates';
import { RssRecommendList as WebRssRecommendList } from './v1/web/RssRecommendList';
import { RssRecommendApply as WebRssRecommendApply } from './v1/web/RssRecommendApply';
import { UserHomepage as WebUserHomepage } from './v1/web/UserHomepage';

export class PublicApi {
  private readonly client: ApiClient;
  readonly captchaGet: CaptchaGet;
  readonly checkCheckVersionMobile: CheckCheckVersionMobile;
  readonly checkGetLatestVersion: CheckGetLatestVersion;
  readonly checkCheckVersion: CheckCheckVersion;
  readonly groupCategory: GroupCategory;
  readonly groupRecommendList: GroupRecommendList;
  readonly miscQueryUploadHosts: MiscQueryUploadHosts;
  readonly miscSetting: MiscSetting;
  readonly miscGrayStatus: MiscGrayStatus;
  readonly miscAutoUpdate: MiscAutoUpdate;
  readonly reportCreate: ReportCreate;
  readonly userCaptcha: UserCaptcha;
  readonly userForgetPassword: UserForgetPassword;
  readonly userBanAppeal: UserBanAppeal;
  readonly verificationGetVerificationCode: VerificationGetVerificationCode;
  readonly verificationGetEmailVerificationCode: VerificationGetEmailVerificationCode;
  readonly webBotBotInfo: WebBotBotInfo;
  readonly webCommonGetVersion: WebCommonGetVersion;
  readonly webCommunityCFollowingBaList: WebCommunityCFollowingBaList;
  readonly webCommunityPostsPostList: WebCommunityPostsPostList;
  readonly webCommunityCInfo: WebCommunityCInfo;
  readonly webDocumentMenus: WebDocumentMenus;
  readonly webDocumentDetail: WebDocumentDetail;
  readonly webGroupGroupInfo: WebGroupGroupInfo;
  readonly webMiscUpdates: WebMiscUpdates;
  readonly webRssRecommendList: WebRssRecommendList;
  readonly webRssRecommendApply: WebRssRecommendApply;
  readonly webUserHomepage: WebUserHomepage;

  constructor(client: ApiClient) {
    this.client = client;
    this.captchaGet = new CaptchaGet(client);
    this.checkCheckVersionMobile = new CheckCheckVersionMobile(client);
    this.checkGetLatestVersion = new CheckGetLatestVersion(client);
    this.checkCheckVersion = new CheckCheckVersion(client);
    this.groupCategory = new GroupCategory(client);
    this.groupRecommendList = new GroupRecommendList(client);
    this.miscQueryUploadHosts = new MiscQueryUploadHosts(client);
    this.miscSetting = new MiscSetting(client);
    this.miscGrayStatus = new MiscGrayStatus(client);
    this.miscAutoUpdate = new MiscAutoUpdate(client);
    this.reportCreate = new ReportCreate(client);
    this.userCaptcha = new UserCaptcha(client);
    this.userForgetPassword = new UserForgetPassword(client);
    this.userBanAppeal = new UserBanAppeal(client);
    this.verificationGetVerificationCode = new VerificationGetVerificationCode(client);
    this.verificationGetEmailVerificationCode = new VerificationGetEmailVerificationCode(client);
    this.webBotBotInfo = new WebBotBotInfo(client);
    this.webCommonGetVersion = new WebCommonGetVersion(client);
    this.webCommunityCFollowingBaList = new WebCommunityCFollowingBaList(client);
    this.webCommunityPostsPostList = new WebCommunityPostsPostList(client);
    this.webCommunityCInfo = new WebCommunityCInfo(client);
    this.webDocumentMenus = new WebDocumentMenus(client);
    this.webDocumentDetail = new WebDocumentDetail(client);
    this.webGroupGroupInfo = new WebGroupGroupInfo(client);
    this.webMiscUpdates = new WebMiscUpdates(client);
    this.webRssRecommendList = new WebRssRecommendList(client);
    this.webRssRecommendApply = new WebRssRecommendApply(client);
    this.webUserHomepage = new WebUserHomepage(client);
  }

  dispose(): void {
    this.client.dispose();
  }
}
