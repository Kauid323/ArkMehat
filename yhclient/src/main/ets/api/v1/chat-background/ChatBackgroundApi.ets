import { Edit } from './Edit';
import { List } from './List';
import { ApiClient } from '../../../network/ApiClient';

export class ChatBackgroundApi {
  readonly edit: Edit;
  readonly list: List;

  constructor(client: ApiClient) {
    this.edit = new Edit(client);
    this.list = new List(client);
  }
}
