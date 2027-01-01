import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MsgListMessageEditRecordRequest {
  msgId: string;
  size: number;
  page: number;
}

export interface MsgListMessageEditRecordResultListItem {
  id?: number;
  msgId?: string;
  contentType?: number;
  contentOld?: string;
  createTime?: number;
  msgTime?: number;
}

export interface MsgListMessageEditRecordResult {
  list?: Array<MsgListMessageEditRecordResultListItem>;
  total?: number;
}

export class ListMessageEditRecord extends DataEndpoint<MsgListMessageEditRecordRequest, MsgListMessageEditRecordResult> {
  readonly path: string = '/v1/msg/list-message-edit-record';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
