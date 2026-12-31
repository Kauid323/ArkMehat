import { ApiClient } from '../network/ApiClient';
import { ConversationApi } from './v1/conversation/ConversationApi';

export class YunhuApi {
  readonly conversation: ConversationApi;

  constructor(client: ApiClient) {
    this.conversation = new ConversationApi(client);
  }
}
