import { ApiClient } from '../../../network/ApiClient';
import { GetUser } from './GetUser';
import { Info } from './Info';

export class UserApi {
  readonly info: Info;
  readonly getUser: GetUser;

  constructor(client: ApiClient) {
    this.info = new Info(client);
    this.getUser = new GetUser(client);
  }
}
