import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ExpressionListResultExpressionItem {
  id?: number;
  url?: string;
  urlOriginal?: string;
  delFlag?: number;
  createTime?: number;
  createBy?: string;
}

export interface ExpressionListResult {
  expression?: Array<ExpressionListResultExpressionItem>;
}

export class List extends DataEndpoint<void, ExpressionListResult> {
  readonly path: string = '/v1/expression/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
