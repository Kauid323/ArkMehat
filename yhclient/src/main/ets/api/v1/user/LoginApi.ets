import { ApiClient } from '../../../network/ApiClient';
import { EmailLogin } from './EmailLogin';

// Only SessionFactory gets the unauthenticated endpoints that return credentials.
export class LoginApi {
  readonly emailLogin: EmailLogin;

  constructor(client: ApiClient) {
    this.emailLogin = new EmailLogin(client);
  }
}
