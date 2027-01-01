import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface LiveHangUpRequest {
  roomId: string;
}

export class HangUp extends ServiceEndpoint<LiveHangUpRequest, void> {
  readonly path: string = '/v1/live/hang_up';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
