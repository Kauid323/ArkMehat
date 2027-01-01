import { BotApi } from './v1/bot/BotApi';
import { GroupApi } from './v1/group/GroupApi';
import { MsgApi } from './v1/msg/MsgApi';
import { ApiClient } from '../network/ApiClient';
import { ConversationApi } from './v1/conversation/ConversationApi';
import { MediaApi } from './media/MediaApi';
import { UserApi } from './v1/user/UserApi';
import { FriendApi } from './v1/friend/FriendApi';
import { SearchApi } from './v1/search/SearchApi';

export class YunhuApi {
  readonly bot: BotApi;
  readonly group: GroupApi;
  readonly msg: MsgApi;
  readonly media: MediaApi;
  readonly user: UserApi;
  readonly conversation: ConversationApi;
  readonly friend: FriendApi;
  readonly search: SearchApi;

  constructor(client: ApiClient) {
    this.bot = new BotApi(client);
    this.group = new GroupApi(client);
    this.msg = new MsgApi(client);
    this.media = new MediaApi(client);
    this.user = new UserApi(client);
    this.conversation = new ConversationApi(client);
    this.friend = new FriendApi(client);
    this.search = new SearchApi(client);
  }
}
