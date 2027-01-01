import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MountSettingCreateRequest {
  groupId: string;
  mountName: string;
  webdavUrl: string;
  webdavUserName: string;
  webdavPassword: string;
  webdavRootPath: string;
}

export class Create extends ServiceEndpoint<MountSettingCreateRequest, void> {
  readonly path: string = '/v1/mount-setting/create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
