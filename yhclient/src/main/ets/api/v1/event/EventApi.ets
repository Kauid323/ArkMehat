import { List } from './List';
import { Edit } from './Edit';
import { ApiClient } from '../../../network/ApiClient';

export class EventApi {
  readonly list: List;
  readonly edit: Edit;

  constructor(client: ApiClient) {
    this.list = new List(client);
    this.edit = new Edit(client);
  }
}
