import { ApiClient } from '../../../network/ApiClient';
import { List } from './List';

export class ConversationApi {
  readonly list: List;

  constructor(client: ApiClient) {
    this.list = new List(client);
  }
}
