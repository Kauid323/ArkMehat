import { UploadTicket } from './UploadTicket';

export class ImageTicket extends UploadTicket {
  readonly path: string = '/v1/misc/qiniu-token';
}
