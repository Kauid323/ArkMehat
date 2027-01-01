import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface EventEditRequest {
  botId: string;
  messageReceiveNormal: number;
  messageReceiveInstruction: number;
  botFollowed: number;
  botUnfollowed: number;
  groupJoin: number;
  groupLeave: number;
  botSetting: number;
  typ: string;
}

export class Edit extends ServiceEndpoint<EventEditRequest, void> {
  readonly path: string = '/v1/event/edit';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
