import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickyListResultStickyItem {
  id?: number;
  chatType?: number;
  chatId?: string;
  chatName?: string;
  sort?: number;
  avatarUrl?: string;
  createTime?: number;
  delFlag?: number;
  userId?: string;
  certificationLevel?: number;
}

export interface StickyListResult {
  sticky?: Array<StickyListResultStickyItem>;
}

export class List extends DataEndpoint<void, StickyListResult> {
  readonly path: string = '/v1/sticky/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
