import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserNotificationStatusRequest {
  deviceId: string;
  registrationId: string;
}

export interface UserNotificationStatusResultNotification {
  id?: number;
  userId?: string;
  deviceId?: string;
  registrationId?: string;
  isOpen?: number;
  type?: number;
  delFlag?: number;
  createTime?: number;
  updateTime?: number;
}

export interface UserNotificationStatusResult {
  notification?: UserNotificationStatusResultNotification;
}

export class NotificationStatus extends DataEndpoint<UserNotificationStatusRequest, UserNotificationStatusResult> {
  readonly path: string = '/v1/user/notification-status';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
