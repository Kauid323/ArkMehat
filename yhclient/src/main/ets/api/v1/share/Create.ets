import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ShareCreateRequest {
  chatId: string;
  chatType: number;
  chatName: string;
}

export interface ShareCreateResult {
  imageKey?: string;
  key?: string;
  shareUrl?: string;
  ts?: number;
}

export class Create extends DataEndpoint<ShareCreateRequest, ShareCreateResult> {
  readonly path: string = '/v1/share/create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
