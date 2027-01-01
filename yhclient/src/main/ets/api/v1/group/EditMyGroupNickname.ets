import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import type { ServiceReply } from '../ServiceEndpoint';

export interface GroupEditMyGroupNicknameRequest {
  groupId: string;
  nickname: string;
}

export class EditMyGroupNickname extends ServiceEndpoint<GroupEditMyGroupNicknameRequest, void> {
  readonly path: string = '/v1/group/edit-my-group-nickname';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  mapResponse(response: ServiceReply<void>): void {
    if (response.code === undefined && response.msg === 'success') {
      return;
    }
    super.mapResponse(response);
  }
}
