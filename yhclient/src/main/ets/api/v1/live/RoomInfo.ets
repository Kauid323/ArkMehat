import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface LiveRoomInfoRequest {
  roomId: string;
}

export interface LiveRoomInfoResultRoom {
  id?: number;
  userId?: string;
  roomId?: string;
  recvIds?: string;
  chatId?: string;
  title?: string;
  chatType?: number;
  status?: number;
  duration?: number;
  typ?: number;
  createBy?: string;
  createTime?: number;
  updateBy?: string;
  updateTime?: number;
}

export interface LiveRoomInfoResult {
  room?: LiveRoomInfoResultRoom;
}

export class RoomInfo extends DataEndpoint<LiveRoomInfoRequest, LiveRoomInfoResult> {
  readonly path: string = '/v1/live/room-info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
