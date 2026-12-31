import { DismissNotification } from './DismissNotification';
import { ApiClient } from '../../../network/ApiClient';
import { List } from './List';

export class ConversationApi {
  readonly dismissNotification: DismissNotification;
  readonly list: List;

  constructor(client: ApiClient) {
    this.dismissNotification = new DismissNotification(client);
    this.list = new List(client);
  }
}
