import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface FileReplyRequest {
  deviceId: string;
  isAccept: string;
  userId: string;
  fileData: string;
}

export class Reply extends ServiceEndpoint<FileReplyRequest, void> {
  readonly path: string = '/v1/file/reply';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
