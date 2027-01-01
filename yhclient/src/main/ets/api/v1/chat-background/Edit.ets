import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface ChatBackgroundEditRequest {
  userId: string;
  chatId: string;
  url: string;
}

export class Edit extends ServiceEndpoint<ChatBackgroundEditRequest, void> {
  readonly path: string = '/v1/chat-background/edit';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
