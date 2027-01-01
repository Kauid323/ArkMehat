import { GetVerificationCode } from './GetVerificationCode';
import { GetEmailVerificationCode } from './GetEmailVerificationCode';
import { ApiClient } from '../../../network/ApiClient';

export class VerificationApi {
  readonly getVerificationCode: GetVerificationCode;
  readonly getEmailVerificationCode: GetEmailVerificationCode;

  constructor(client: ApiClient) {
    this.getVerificationCode = new GetVerificationCode(client);
    this.getEmailVerificationCode = new GetEmailVerificationCode(client);
  }
}
