import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserCaptchaResult {
  b64s?: string;
  id?: string;
}

export class Captcha extends DataEndpoint<void, UserCaptchaResult> {
  readonly path: string = '/v1/user/captcha';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
