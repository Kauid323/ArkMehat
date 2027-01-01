import { List } from './List';
import { ApiClient } from '../../../network/ApiClient';

export class LakesideApi {
  readonly list: List;

  constructor(client: ApiClient) {
    this.list = new List(client);
  }
}
