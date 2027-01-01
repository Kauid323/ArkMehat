import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ExpressionToppingRequest {
  id: number;
}

export class Topping extends ServiceEndpoint<ExpressionToppingRequest, void> {
  readonly path: string = '/v1/expression/topping';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
