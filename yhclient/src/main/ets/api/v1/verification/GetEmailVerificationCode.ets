import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface VerificationGetEmailVerificationCodeRequest {
  email: string;
  typ: string;
  code: string;
  id: string;
}

export class GetEmailVerificationCode extends ServiceEndpoint<VerificationGetEmailVerificationCodeRequest, void> {
  readonly path: string = '/v1/verification/get-email-verification-code';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
