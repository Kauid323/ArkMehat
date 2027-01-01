import { List } from './List';
import { Relate } from './Relate';
import { RelateCancel } from './RelateCancel';
import { Edit } from './Edit';
import { Create } from './Create';
import { Delete } from './Delete';
import { Members } from './Members';
import { ApiClient } from '../../../network/ApiClient';

export class GroupTagApi {
  readonly list: List;
  readonly relate: Relate;
  readonly relateCancel: RelateCancel;
  readonly edit: Edit;
  readonly create: Create;
  readonly delete: Delete;
  readonly members: Members;

  constructor(client: ApiClient) {
    this.list = new List(client);
    this.relate = new Relate(client);
    this.relateCancel = new RelateCancel(client);
    this.edit = new Edit(client);
    this.create = new Create(client);
    this.delete = new Delete(client);
    this.members = new Members(client);
  }
}
