import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotEditSettingJsonRequest {
  id: string;
  settingJson: string;
}

export class EditSettingJson extends ServiceEndpoint<BotEditSettingJsonRequest, void> {
  readonly path: string = '/v1/bot/edit-setting-json';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
