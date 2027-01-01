import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ReportCreateRequest {
  chatId: string;
  chatType: number;
  chatName: string;
  content: string;
  url: string;
  reason: string;
}

export class Create extends ServiceEndpoint<ReportCreateRequest, void> {
  readonly path: string = '/v1/report/create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
