import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface LiveStreamInfoRequest {
  roomId: string;
}

export interface LiveStreamInfoResult {
  streamKey?: string;
  url?: string;
}

export class StreamInfo extends DataEndpoint<LiveStreamInfoRequest, LiveStreamInfoResult> {
  readonly path: string = '/v1/live/stream-info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
