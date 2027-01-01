import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MountSettingDeleteRequest {
  id: number;
}

export class Delete extends ServiceEndpoint<MountSettingDeleteRequest, void> {
  readonly path: string = '/v1/mount-setting/delete';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
