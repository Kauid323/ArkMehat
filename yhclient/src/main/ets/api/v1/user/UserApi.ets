import { ApiClient } from '../../../network/ApiClient';
import { Info } from './Info';

export class UserApi {
  readonly info: Info;

  constructor(client: ApiClient) {
    this.info = new Info(client);
  }
}
