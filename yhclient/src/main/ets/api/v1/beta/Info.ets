import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BetaInfoResult {
  beta?: string;
  info?: string;
}

export class Info extends DataEndpoint<void, BetaInfoResult> {
  readonly path: string = '/v1/beta/info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
