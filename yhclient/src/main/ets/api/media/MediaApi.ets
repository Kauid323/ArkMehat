import { UploadObject } from '../qiniu/UploadObject';
import { MessageImage } from './MessageImage';
import { ApiClient } from '../../network/ApiClient';
import { Avatar } from './Avatar';

export class MediaApi {
  readonly upload: UploadObject;
  readonly messageImage: MessageImage;
  readonly avatar: Avatar;

  constructor(client: ApiClient) {
    this.upload = new UploadObject(client);
    this.messageImage = new MessageImage(client);
    this.avatar = new Avatar(client);
  }
}
