import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface EventListRequest {
  botId: string;
}

export interface EventListResultList {
  id?: number;
  botId?: string;
  messageReceiveNormal?: number;
  messageReceiveInstruction?: number;
  groupJoin?: number;
  groupLeave?: number;
  botFollowed?: number;
  botUnfollowed?: number;
  botSetting?: number;
  del_flag?: number;
}

export interface EventListResult {
  list?: EventListResultList;
}

export class List extends DataEndpoint<EventListRequest, EventListResult> {
  readonly path: string = '/v1/event/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
