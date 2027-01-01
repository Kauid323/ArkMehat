import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import type { YunhuJsonResponse } from '../JsonResult';
import { checkJsonResponse } from '../JsonResult';
export interface SortChangeRequest { userId: string; }
export class SortChange extends JsonEndpoint<SortChangeRequest, YunhuJsonResponse, void> {
  readonly path = '/v1/conversation/sort-change'; readonly method = HttpMethod.POST; readonly auth = AuthPolicy.Required;
  mapResponse(response: YunhuJsonResponse): void { checkJsonResponse(response, '调整会话顺序失败'); }
}
