import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotGetUserSettingsJsonRequest {
  botId: string;
  chatId: string;
}

export interface BotGetUserSettingsJsonResultSettingsJsonItemPropsItem {
  name?: string;
  type?: string;
  value?: string;
}

export interface BotGetUserSettingsJsonResultSettingsJsonItemPropsValue {
  label?: string;
  options?: string;
}

export interface BotGetUserSettingsJsonResultSettingsJsonItem {
  id?: string;
  key?: number;
  props?: Array<BotGetUserSettingsJsonResultSettingsJsonItemPropsItem>;
  propsValue?: BotGetUserSettingsJsonResultSettingsJsonItemPropsValue;
  title?: string;
  type?: string;
}

export interface BotGetUserSettingsJsonResult {
  settingsJson?: Array<BotGetUserSettingsJsonResultSettingsJsonItem>;
}

export class GetUserSettingsJson extends DataEndpoint<BotGetUserSettingsJsonRequest, BotGetUserSettingsJsonResult> {
  readonly path: string = '/v1/bot/get-user-settings-json';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
