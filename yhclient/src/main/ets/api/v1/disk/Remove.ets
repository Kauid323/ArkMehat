import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface DiskRemoveRequest {
  id: number;
  objectType: number;
}

export class Remove extends ServiceEndpoint<DiskRemoveRequest, void> {
  readonly path: string = '/v1/disk/remove';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
