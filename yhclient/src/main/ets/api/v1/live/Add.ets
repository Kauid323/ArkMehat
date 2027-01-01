import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface LiveAddRequest {
  roomId: string;
  chatId: string;
}

export interface LiveAddResult {
  joinToken?: string;
}

export class Add extends DataEndpoint<LiveAddRequest, LiveAddResult> {
  readonly path: string = '/v1/live/add';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
