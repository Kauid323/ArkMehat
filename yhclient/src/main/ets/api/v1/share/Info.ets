import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ShareInfoRequest {
  key: string;
  ts: string;
}

export interface ShareInfoResultShare {
  id?: number;
  user_id?: string;
  chat_name?: string;
  chat_type?: number;
  chat_id?: string;
  key?: string;
  create_by?: string;
  create_time?: number;
  imageUrl?: string;
  imageName?: string;
}

export interface ShareInfoResult {
  share?: ShareInfoResultShare;
}

export class Info extends DataEndpoint<ShareInfoRequest, ShareInfoResult> {
  readonly path: string = '/v1/share/info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
