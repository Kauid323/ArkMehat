import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupLiveRoomRequest {
  groupId: string;
}

export interface GroupLiveRoomResultRoomsItem {
  userId?: string;
  roomId?: string;
  chatId?: string;
  title?: string;
  chatType?: number;
  status?: number;
  createBy?: string;
  createTime?: number;
  nickname?: string;
  count?: number;
  avatarUrl?: string;
}

export interface GroupLiveRoomResult {
  rooms?: Array<GroupLiveRoomResultRoomsItem>;
}

export class LiveRoom extends DataEndpoint<GroupLiveRoomRequest, GroupLiveRoomResult> {
  readonly path: string = '/v1/group/live-room';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
