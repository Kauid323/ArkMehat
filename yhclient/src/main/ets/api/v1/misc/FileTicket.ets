import { UploadTicket } from './UploadTicket';

export class FileTicket extends UploadTicket {
  readonly path: string = '/v1/misc/qiniu-token2';
}
