import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickyAddRequest {
  chatId: string;
  chatType: number;
}

export class Add extends ServiceEndpoint<StickyAddRequest, void> {
  readonly path: string = '/v1/sticky/add';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
