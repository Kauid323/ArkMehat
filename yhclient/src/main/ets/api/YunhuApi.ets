import { BotApi } from './v1/bot/BotApi';
import { GroupApi } from './v1/group/GroupApi';
import { MsgApi } from './v1/msg/MsgApi';
import { ApiClient } from '../network/ApiClient';
import { ConversationApi } from './v1/conversation/ConversationApi';
import { MediaApi } from './media/MediaApi';
import { UserApi } from './v1/user/UserApi';

export class YunhuApi {
  readonly bot: BotApi;
  readonly group: GroupApi;
  readonly msg: MsgApi;
  readonly media: MediaApi;
  readonly user: UserApi;
  readonly conversation: ConversationApi;

  constructor(client: ApiClient) {
    this.bot = new BotApi(client);
    this.group = new GroupApi(client);
    this.msg = new MsgApi(client);
    this.media = new MediaApi(client);
    this.user = new UserApi(client);
    this.conversation = new ConversationApi(client);
  }
}
