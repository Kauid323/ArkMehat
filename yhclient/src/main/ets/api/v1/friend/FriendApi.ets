import { ApiClient } from '../../../network/ApiClient';
import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { checkJsonResponse, YunhuJsonResponse } from '../JsonResult';

export interface FriendObjectRequest { chatId: string; chatType: number; }
export interface ApplyFriendRequest extends FriendObjectRequest { remark: string; }
export interface NoNotifyRequest { chatId: string; noNotify: number; }
export class Apply extends JsonEndpoint<ApplyFriendRequest, YunhuJsonResponse, void> {
  readonly path = '/v1/friend/apply'; readonly method = HttpMethod.POST; readonly auth = AuthPolicy.Required;
  mapResponse(response: YunhuJsonResponse): void { checkJsonResponse(response, '申请添加失败'); }
}
export class DeleteFriend extends JsonEndpoint<FriendObjectRequest, YunhuJsonResponse, void> {
  readonly path = '/v1/friend/delete-friend'; readonly method = HttpMethod.POST; readonly auth = AuthPolicy.Required;
  mapResponse(response: YunhuJsonResponse): void { checkJsonResponse(response, '删除联系人失败'); }
}
export class NoNotify extends JsonEndpoint<NoNotifyRequest, YunhuJsonResponse, void> {
  readonly path = '/v1/friend/no-notify'; readonly method = HttpMethod.POST; readonly auth = AuthPolicy.Required;
  mapResponse(response: YunhuJsonResponse): void { checkJsonResponse(response, '设置免打扰失败'); }
}
export class FriendApi {
  readonly apply: Apply; readonly deleteFriend: DeleteFriend; readonly noNotify: NoNotify;
  constructor(client: ApiClient) { this.apply = new Apply(client); this.deleteFriend = new DeleteFriend(client); this.noNotify = new NoNotify(client); }
}
