import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickyToppingRequest {
  id: number;
}

export class Topping extends ServiceEndpoint<StickyToppingRequest, void> {
  readonly path: string = '/v1/sticky/topping';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
