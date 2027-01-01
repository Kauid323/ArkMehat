import { List } from './List';
import { Create } from './Create';
import { Delete } from './Delete';
import { Topping } from './Topping';
import { Add } from './Add';
import { ApiClient } from '../../../network/ApiClient';

export class ExpressionApi {
  readonly list: List;
  readonly create: Create;
  readonly delete: Delete;
  readonly topping: Topping;
  readonly add: Add;

  constructor(client: ApiClient) {
    this.list = new List(client);
    this.create = new Create(client);
    this.delete = new Delete(client);
    this.topping = new Topping(client);
    this.add = new Add(client);
  }
}
