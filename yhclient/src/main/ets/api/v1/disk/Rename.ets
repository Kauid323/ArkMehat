import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface DiskRenameRequest {
  id: number;
  objectType: number;
  name: string;
}

export class Rename extends ServiceEndpoint<DiskRenameRequest, void> {
  readonly path: string = '/v1/disk/rename';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
