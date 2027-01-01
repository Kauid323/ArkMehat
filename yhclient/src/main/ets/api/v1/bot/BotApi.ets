import { ApiClient } from '../../../network/ApiClient';
import { BotInfo } from './BotInfo';

export class BotApi {
  readonly botInfo: BotInfo;

  constructor(client: ApiClient) {
    this.botInfo = new BotInfo(client);
  }
}
