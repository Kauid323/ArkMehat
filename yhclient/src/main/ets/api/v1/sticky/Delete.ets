import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickyDeleteRequest {
  chatId: string;
  chatType: number;
}

export class Delete extends ServiceEndpoint<StickyDeleteRequest, void> {
  readonly path: string = '/v1/sticky/delete';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
