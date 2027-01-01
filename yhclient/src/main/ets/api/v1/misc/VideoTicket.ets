import { UploadTicket } from './UploadTicket';

export class VideoTicket extends UploadTicket {
  readonly path: string = '/v1/misc/qiniu-token-video';
}
