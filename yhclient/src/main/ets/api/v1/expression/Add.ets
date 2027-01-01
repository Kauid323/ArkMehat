import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ExpressionAddRequest {
  id: number;
}

export class Add extends ServiceEndpoint<ExpressionAddRequest, void> {
  readonly path: string = '/v1/expression/add';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
