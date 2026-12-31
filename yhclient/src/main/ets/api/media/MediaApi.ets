import { ApiClient } from '../../network/ApiClient';
import { Avatar } from './Avatar';

export class MediaApi {
  readonly avatar: Avatar;

  constructor(client: ApiClient) {
    this.avatar = new Avatar(client);
  }
}
