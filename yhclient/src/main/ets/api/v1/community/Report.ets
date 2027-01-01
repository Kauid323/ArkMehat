import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityReportRequest {
  typ: number;
  id: number;
  content: string;
  url: string;
  reason: string;
}

export class Report extends ServiceEndpoint<CommunityReportRequest, void> {
  readonly path: string = '/v1/community/report';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
