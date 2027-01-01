import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MsgA2uiFormReportRequest {
  msgId: string;
  chatType: number;
  chatId: string;
  senderId: string;
  actionName: string;
  sourceComponentId: string;
  formContext: Record<string, Object>;
  interactionJson: string;
}

export interface MsgA2uiFormReportResult {
  actionName?: string;
  chatId?: string;
  chatType?: number;
  formContext?: Record<string, Object>;
  interactionJson?: string;
  msgId?: string;
  senderId?: string;
  sourceComponentId?: string;
  timestamp?: number;
  uid?: string;
}

export class A2uiFormReport extends DataEndpoint<MsgA2uiFormReportRequest, MsgA2uiFormReportResult> {
  readonly path: string = '/v1/msg/a2ui-form-report';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
