import { Event } from './Event';
import { ApiClient } from '../../../network/ApiClient';

export class MenuApi {
  readonly event: Event;

  constructor(client: ApiClient) {
    this.event = new Event(client);
  }
}
