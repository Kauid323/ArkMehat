import { Info } from './Info';
import { Create } from './Create';
import { ApiClient } from '../../../network/ApiClient';

export class ShareApi {
  readonly info: Info;
  readonly create: Create;

  constructor(client: ApiClient) {
    this.info = new Info(client);
    this.create = new Create(client);
  }
}
