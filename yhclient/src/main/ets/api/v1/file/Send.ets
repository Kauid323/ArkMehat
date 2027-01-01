import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface FileSendRequest {
  userId: string;
  deviceId: string;
  fileData: string;
}

export class Send extends ServiceEndpoint<FileSendRequest, void> {
  readonly path: string = '/v1/file/send';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
