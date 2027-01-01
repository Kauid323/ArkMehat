import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ChatBackgroundListResultListItem {
  id?: number;
  userId?: string;
  chatId?: string;
  imgUrl?: string;
  createTime?: number;
  delFlag?: number;
  updateTime?: number;
}

export interface ChatBackgroundListResult {
  list?: Array<ChatBackgroundListResultListItem>;
}

export class List extends DataEndpoint<void, ChatBackgroundListResult> {
  readonly path: string = '/v1/chat-background/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
