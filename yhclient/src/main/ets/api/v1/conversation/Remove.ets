import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import type { YunhuJsonResponse } from '../JsonResult';
import { checkJsonResponse } from '../JsonResult';
export interface RemoveConversationRequest { chatId: string; }
export class Remove extends JsonEndpoint<RemoveConversationRequest, YunhuJsonResponse, void> {
  readonly path = '/v1/conversation/remove'; readonly method = HttpMethod.POST; readonly auth = AuthPolicy.Required;
  mapResponse(response: YunhuJsonResponse): void { checkJsonResponse(response, '删除会话失败'); }
}
