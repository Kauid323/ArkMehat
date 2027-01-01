import { DismissNotification } from './DismissNotification';
import { ApiClient } from '../../../network/ApiClient';
import { List } from './List';
import { SortChange } from './SortChange';
import { Remove } from './Remove';

export class ConversationApi {
  readonly dismissNotification: DismissNotification;
  readonly list: List;
  readonly sortChange: SortChange;
  readonly remove: Remove;

  constructor(client: ApiClient) {
    this.dismissNotification = new DismissNotification(client);
    this.list = new List(client);
    this.sortChange = new SortChange(client);
    this.remove = new Remove(client);
  }
}
