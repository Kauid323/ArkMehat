import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface LiveCloseRequest {
  roomId: string;
}

export class Close extends ServiceEndpoint<LiveCloseRequest, void> {
  readonly path: string = '/v1/live/close';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
