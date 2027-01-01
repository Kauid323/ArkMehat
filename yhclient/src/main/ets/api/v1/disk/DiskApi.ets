import { CreateFolder } from './CreateFolder';
import { FileList } from './FileList';
import { FileSize } from './FileSize';
import { UploadFile } from './UploadFile';
import { Rename } from './Rename';
import { Remove } from './Remove';
import { MoveFile } from './MoveFile';
import { ApiClient } from '../../../network/ApiClient';

export class DiskApi {
  readonly createFolder: CreateFolder;
  readonly fileList: FileList;
  readonly fileSize: FileSize;
  readonly uploadFile: UploadFile;
  readonly rename: Rename;
  readonly remove: Remove;
  readonly moveFile: MoveFile;

  constructor(client: ApiClient) {
    this.createFolder = new CreateFolder(client);
    this.fileList = new FileList(client);
    this.fileSize = new FileSize(client);
    this.uploadFile = new UploadFile(client);
    this.rename = new Rename(client);
    this.remove = new Remove(client);
    this.moveFile = new MoveFile(client);
  }
}
