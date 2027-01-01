import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ExpressionCreateRequest {
  url: string;
}

export class Create extends ServiceEndpoint<ExpressionCreateRequest, void> {
  readonly path: string = '/v1/expression/create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
