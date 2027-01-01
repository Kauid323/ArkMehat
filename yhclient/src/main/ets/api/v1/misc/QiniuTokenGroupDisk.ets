import { UploadTicket } from './UploadTicket';

export class QiniuTokenGroupDisk extends UploadTicket {
  readonly path: string = '/v1/misc/qiniu-token-group-disk';
}
