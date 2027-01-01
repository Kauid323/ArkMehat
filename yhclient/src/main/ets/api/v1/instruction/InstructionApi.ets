import { WebList } from './WebList';
import { Create } from './Create';
import { Edit } from './Edit';
import { List } from './List';
import { ApiClient } from '../../../network/ApiClient';

export class InstructionApi {
  readonly webList: WebList;
  readonly create: Create;
  readonly edit: Edit;
  readonly list: List;

  constructor(client: ApiClient) {
    this.webList = new WebList(client);
    this.create = new Create(client);
    this.edit = new Edit(client);
    this.list = new List(client);
  }
}
