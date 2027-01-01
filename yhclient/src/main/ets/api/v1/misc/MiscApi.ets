import { ConfigureDistribution } from './ConfigureDistribution';
import { QueryUploadHosts } from './QueryUploadHosts';
import { Setting } from './Setting';
import { GrayStatus } from './GrayStatus';
import { AutoUpdate } from './AutoUpdate';
import { ApiClient } from '../../../network/ApiClient';

export class MiscApi {
  readonly configureDistribution: ConfigureDistribution;
  readonly queryUploadHosts: QueryUploadHosts;
  readonly setting: Setting;
  readonly grayStatus: GrayStatus;
  readonly autoUpdate: AutoUpdate;

  constructor(client: ApiClient) {
    this.configureDistribution = new ConfigureDistribution(client);
    this.queryUploadHosts = new QueryUploadHosts(client);
    this.setting = new Setting(client);
    this.grayStatus = new GrayStatus(client);
    this.autoUpdate = new AutoUpdate(client);
  }
}
