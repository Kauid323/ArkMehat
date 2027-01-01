import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface DiskUploadFileRequest {
  chatId: string;
  chatType: number;
  fileSize: number;
  fileName: string;
  fileMd5: string;
  fileEtag: string;
  qiniuKey: string;
  folderId: number;
}

export class UploadFile extends ServiceEndpoint<DiskUploadFileRequest, void> {
  readonly path: string = '/v1/disk/upload-file';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
