import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface DiskFileListRequest {
  chatId: string;
  chatType: number;
  folderId: number;
  sort: string;
}

export interface DiskFileListResultListItem {
  id?: number;
  name?: string;
  fileSize?: number;
  objectType?: number;
  uploadTime?: number;
  uploadBy?: string;
  uploadByName?: string;
  qiniuKey?: string;
}

export interface DiskFileListResult {
  list?: Array<DiskFileListResultListItem>;
}

export class FileList extends DataEndpoint<DiskFileListRequest, DiskFileListResult> {
  readonly path: string = '/v1/disk/file-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
