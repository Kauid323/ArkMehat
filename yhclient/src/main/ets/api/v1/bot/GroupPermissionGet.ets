import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotGroupPermissionGetRequest {
  groupId: string;
  botId: string;
}

export interface BotGroupPermissionGetResult {
  allowEditGroupInfo?: number;
  allowGagMember?: number;
  allowRemoveMember?: number;
  allowGroupTagManage?: number;
}

export class GroupPermissionGet extends DataEndpoint<BotGroupPermissionGetRequest | void, BotGroupPermissionGetResult> {
  readonly path: string = '/v1/bot/group-permission-get';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
