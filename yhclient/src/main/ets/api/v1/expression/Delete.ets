import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ExpressionDeleteRequest {
  id: number;
}

export class Delete extends ServiceEndpoint<ExpressionDeleteRequest, void> {
  readonly path: string = '/v1/expression/delete';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
