import { ApiClient } from '../../../network/ApiClient';
import { ListMessage } from './ListMessage';
import { ListMessageByMidSeq } from './ListMessageByMidSeq';
import { SendMessage } from './SendMessage';
import { RecallMsg } from './RecallMsg';

export class MsgApi {
  readonly listMessage: ListMessage;
  readonly listMessageByMidSeq: ListMessageByMidSeq;
  readonly sendMessage: SendMessage;
  readonly recallMsg: RecallMsg;

  constructor(client: ApiClient) {
    this.listMessage = new ListMessage(client);
    this.listMessageByMidSeq = new ListMessageByMidSeq(client);
    this.sendMessage = new SendMessage(client);
    this.recallMsg = new RecallMsg(client);
  }
}
