import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface DiskFileSizeRequest {
  chatId: string;
  chatType: number;
}

export interface DiskFileSizeResult {
  totalSize?: number;
}

export class FileSize extends DataEndpoint<DiskFileSizeRequest, DiskFileSizeResult> {
  readonly path: string = '/v1/disk/file-size';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
