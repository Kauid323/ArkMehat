import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface LiveGetCallingResultMessage {
  msgId?: string;
  senderId?: string;
  senderType?: number;
  senderAvatarId?: number;
  senderNicknameId?: number;
  contentType?: number;
  content?: string;
}

export interface LiveGetCallingResult {
  callTime?: number;
  chatType?: number;
  message?: LiveGetCallingResultMessage;
  senderAvatar?: string;
  senderNickname?: string;
}

export class GetCalling extends DataEndpoint<void, LiveGetCallingResult> {
  readonly path: string = '/v1/live/get-calling';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
