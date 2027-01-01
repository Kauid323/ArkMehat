import { CheckVersionMobile } from './CheckVersionMobile';
import { GetLatestVersion } from './GetLatestVersion';
import { CheckVersion } from './CheckVersion';
import { ApiClient } from '../../../network/ApiClient';

export class CheckApi {
  readonly checkVersionMobile: CheckVersionMobile;
  readonly getLatestVersion: GetLatestVersion;
  readonly checkVersion: CheckVersion;

  constructor(client: ApiClient) {
    this.checkVersionMobile = new CheckVersionMobile(client);
    this.getLatestVersion = new GetLatestVersion(client);
    this.checkVersion = new CheckVersion(client);
  }
}
