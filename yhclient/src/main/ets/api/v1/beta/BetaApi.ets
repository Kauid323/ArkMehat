import { Info } from './Info';
import { ApiClient } from '../../../network/ApiClient';

export class BetaApi {
  readonly info: Info;

  constructor(client: ApiClient) {
    this.info = new Info(client);
  }
}
