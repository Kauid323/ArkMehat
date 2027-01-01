import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface InstructionWebListRequest {
  botId: string;
}

export interface InstructionWebListResultListItem {
  id?: number;
  botId?: string;
  name?: string;
  desc?: string;
  instructionType?: number;
  hintText?: string;
  defaultText?: string;
  customJson?: string;
  createTime?: number;
  sort?: number;
  hidden?: number;
}

export interface InstructionWebListResult {
  list?: Array<InstructionWebListResultListItem>;
}

export class WebList extends DataEndpoint<InstructionWebListRequest, InstructionWebListResult> {
  readonly path: string = '/v1/instruction/web-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
