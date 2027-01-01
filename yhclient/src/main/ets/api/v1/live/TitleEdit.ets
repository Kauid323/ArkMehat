import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface LiveTitleEditRequest {
  roomId: string;
  title: string;
}

export class TitleEdit extends ServiceEndpoint<LiveTitleEditRequest, void> {
  readonly path: string = '/v1/live/title-edit';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
