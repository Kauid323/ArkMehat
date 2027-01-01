import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotGroupPermissionEditRequest {
  botId: string;
  groupId: string;
  allowEditGroupInfo: number;
  allowGagMember: number;
  allowRemoveMember: number;
  allowGroupTagManage: number;
}

export class GroupPermissionEdit extends ServiceEndpoint<BotGroupPermissionEditRequest, void> {
  readonly path: string = '/v1/bot/group-permission-edit';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
