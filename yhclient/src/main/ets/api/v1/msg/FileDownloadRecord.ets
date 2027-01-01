import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MsgFileDownloadRecordRequest {
  msgId: string;
  downloadPath: string;
}

export class FileDownloadRecord extends ServiceEndpoint<MsgFileDownloadRecordRequest, void> {
  readonly path: string = '/v1/msg/file-download-record';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
