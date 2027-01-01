import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserNotificationInfoRequest {
  deviceId: string;
  registrationId: string;
  isOpen: number;
  type: number;
}

export class NotificationInfo extends ServiceEndpoint<UserNotificationInfoRequest, void> {
  readonly path: string = '/v1/user/notification-info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
