import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MenuEventRequest {
  id: number;
  chatId: string;
  chatType: number;
  value: string;
}

export class Event extends ServiceEndpoint<MenuEventRequest, void> {
  readonly path: string = '/v1/menu/event';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
