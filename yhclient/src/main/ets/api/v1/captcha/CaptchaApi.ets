import { Get } from './Get';
import { ApiClient } from '../../../network/ApiClient';

export class CaptchaApi {
  readonly get: Get;

  constructor(client: ApiClient) {
    this.get = new Get(client);
  }
}
