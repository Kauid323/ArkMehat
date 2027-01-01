import { Send } from './Send';
import { Reply } from './Reply';
import { Offer } from './Offer';
import { ApiClient } from '../../../network/ApiClient';

export class FileApi {
  readonly send: Send;
  readonly reply: Reply;
  readonly offer: Offer;

  constructor(client: ApiClient) {
    this.send = new Send(client);
    this.reply = new Reply(client);
    this.offer = new Offer(client);
  }
}
