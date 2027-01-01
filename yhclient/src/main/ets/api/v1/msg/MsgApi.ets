import { EditMessage } from './EditMessage';
import { ListMessageBySeq } from './ListMessageBySeq';
import { ListMessageEditRecord } from './ListMessageEditRecord';
import { ButtonReport } from './ButtonReport';
import { RecallMsgBatch } from './RecallMsgBatch';
import { FileDownloadRecord } from './FileDownloadRecord';
import { MsgForward } from './MsgForward';
import { PicListMessageByMidSeq } from './PicListMessageByMidSeq';
import { Delete } from './Delete';
import { A2uiFormReport } from './A2uiFormReport';
import { AudioToText } from './AudioToText';
import { ApiClient } from '../../../network/ApiClient';
import { ListMessage } from './ListMessage';
import { ListMessageByMidSeq } from './ListMessageByMidSeq';
import { SendMessage } from './SendMessage';
import { RecallMsg } from './RecallMsg';

export class MsgApi {
  readonly editMessage: EditMessage;
  readonly listMessageBySeq: ListMessageBySeq;
  readonly listMessageEditRecord: ListMessageEditRecord;
  readonly buttonReport: ButtonReport;
  readonly recallMsgBatch: RecallMsgBatch;
  readonly fileDownloadRecord: FileDownloadRecord;
  readonly msgForward: MsgForward;
  readonly picListMessageByMidSeq: PicListMessageByMidSeq;
  readonly delete: Delete;
  readonly a2uiFormReport: A2uiFormReport;
  readonly audioToText: AudioToText;

  readonly listMessage: ListMessage;
  readonly listMessageByMidSeq: ListMessageByMidSeq;
  readonly sendMessage: SendMessage;
  readonly recallMsg: RecallMsg;

  constructor(client: ApiClient) {
    this.editMessage = new EditMessage(client);
    this.listMessageBySeq = new ListMessageBySeq(client);
    this.listMessageEditRecord = new ListMessageEditRecord(client);
    this.buttonReport = new ButtonReport(client);
    this.recallMsgBatch = new RecallMsgBatch(client);
    this.fileDownloadRecord = new FileDownloadRecord(client);
    this.msgForward = new MsgForward(client);
    this.picListMessageByMidSeq = new PicListMessageByMidSeq(client);
    this.delete = new Delete(client);
    this.a2uiFormReport = new A2uiFormReport(client);
    this.audioToText = new AudioToText(client);
    this.listMessage = new ListMessage(client);
    this.listMessageByMidSeq = new ListMessageByMidSeq(client);
    this.sendMessage = new SendMessage(client);
    this.recallMsg = new RecallMsg(client);
  }
}
