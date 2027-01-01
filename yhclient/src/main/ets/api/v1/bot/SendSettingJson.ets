import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotSendSettingJsonRequest {
  id: string;
  groupId: string;
  settingJson: string;
}

export class SendSettingJson extends ServiceEndpoint<BotSendSettingJsonRequest, void> {
  readonly path: string = '/v1/bot/send-setting-json';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
