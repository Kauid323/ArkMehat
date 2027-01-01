import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface DiskCreateFolderRequest {
  chatId: string;
  chatType: number;
  folderName: string;
  parentFolderId: number;
}

export class CreateFolder extends ServiceEndpoint<DiskCreateFolderRequest, void> {
  readonly path: string = '/v1/disk/create-folder';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
