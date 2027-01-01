import { Add } from './Add';
import { Close } from './Close';
import { HangUp } from './HangUp';
import { RoomInfo } from './RoomInfo';
import { TitleEdit } from './TitleEdit';
import { GetCalling } from './GetCalling';
import { StreamInfo } from './StreamInfo';
import { ApiClient } from '../../../network/ApiClient';

export class LiveApi {
  readonly add: Add;
  readonly close: Close;
  readonly hangUp: HangUp;
  readonly roomInfo: RoomInfo;
  readonly titleEdit: TitleEdit;
  readonly getCalling: GetCalling;
  readonly streamInfo: StreamInfo;

  constructor(client: ApiClient) {
    this.add = new Add(client);
    this.close = new Close(client);
    this.hangUp = new HangUp(client);
    this.roomInfo = new RoomInfo(client);
    this.titleEdit = new TitleEdit(client);
    this.getCalling = new GetCalling(client);
    this.streamInfo = new StreamInfo(client);
  }
}
