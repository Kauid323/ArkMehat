import { ApiClient } from '../../../network/ApiClient';
import { ListMessage } from './ListMessage';
import { ListMessageByMidSeq } from './ListMessageByMidSeq';
import { SendMessage } from './SendMessage';

export class MsgApi {
  readonly listMessage: ListMessage;
  readonly listMessageByMidSeq: ListMessageByMidSeq;
  readonly sendMessage: SendMessage;

  constructor(client: ApiClient) {
    this.listMessage = new ListMessage(client);
    this.listMessageByMidSeq = new ListMessageByMidSeq(client);
    this.sendMessage = new SendMessage(client);
  }
}
