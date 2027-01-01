import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface DiskMoveFileRequest {
  id: number;
  sourceFolderId: number;
  folderId: number;
}

export class MoveFile extends ServiceEndpoint<DiskMoveFileRequest, void> {
  readonly path: string = '/v1/disk/move-file';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
