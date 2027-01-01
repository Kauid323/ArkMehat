import { UploadTicket } from './UploadTicket';
import { AuthPolicy } from '../../../network/RequestContext';

export class QiniuTokenAudio extends UploadTicket {
  readonly path: string = '/v1/misc/qiniu-token-audio';
  readonly auth: AuthPolicy = AuthPolicy.None;
}
