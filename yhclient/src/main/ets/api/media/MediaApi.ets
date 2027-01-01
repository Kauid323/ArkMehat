import { MessageImage } from './MessageImage';
import { ApiClient } from '../../network/ApiClient';
import { Avatar } from './Avatar';

export class MediaApi {
  readonly messageImage: MessageImage;
  readonly avatar: Avatar;

  constructor(client: ApiClient) {
    this.messageImage = new MessageImage(client);
    this.avatar = new Avatar(client);
  }
}
