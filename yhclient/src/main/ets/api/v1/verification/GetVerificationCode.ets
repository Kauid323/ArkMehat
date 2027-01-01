import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface VerificationGetVerificationCodeRequest {
  mobile: string;
  code: string;
  captcha_type?: string;
  id: string;
  x?: number;
  platform: string;
}

export class GetVerificationCode extends ServiceEndpoint<VerificationGetVerificationCodeRequest, void> {
  readonly path: string = '/v1/verification/get-verification-code';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
