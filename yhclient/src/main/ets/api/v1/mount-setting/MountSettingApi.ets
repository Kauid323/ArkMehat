import { Create } from './Create';
import { Delete } from './Delete';
import { ApiClient } from '../../../network/ApiClient';

export class MountSettingApi {
  readonly create: Create;
  readonly delete: Delete;

  constructor(client: ApiClient) {
    this.create = new Create(client);
    this.delete = new Delete(client);
  }
}
