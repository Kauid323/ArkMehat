import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MiscGrayStatusResult {
  status?: number;
}

export class GrayStatus extends DataEndpoint<void, MiscGrayStatusResult> {
  readonly path: string = '/v1/misc/gray-status';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
