import { List } from './List';
import { Add } from './Add';
import { Delete } from './Delete';
import { Topping } from './Topping';
import { ApiClient } from '../../../network/ApiClient';

export class StickyApi {
  readonly list: List;
  readonly add: Add;
  readonly delete: Delete;
  readonly topping: Topping;

  constructor(client: ApiClient) {
    this.list = new List(client);
    this.add = new Add(client);
    this.delete = new Delete(client);
    this.topping = new Topping(client);
  }
}
