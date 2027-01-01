import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupInstructionListRequest {
  groupId: string;
}

export interface GroupInstructionListResultInstructionsItem {
  botId?: string;
  botName?: string;
  name?: string;
  desc?: string;
  id?: number;
  sort?: number;
  auth?: number;
}

export interface GroupInstructionListResult {
  instructions?: Array<GroupInstructionListResultInstructionsItem>;
}

export class InstructionList extends DataEndpoint<GroupInstructionListRequest, GroupInstructionListResult> {
  readonly path: string = '/v1/group/instruction-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
