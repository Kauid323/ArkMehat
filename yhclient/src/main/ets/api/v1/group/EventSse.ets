import { EventEndpoint } from '../EventEndpoint';
import { HttpMethod } from '../../../network/RequestContext';

export interface GroupEventSseRequest {
  groupId: string;
}

export class EventSse extends EventEndpoint<GroupEventSseRequest> {
  readonly path: string = '/v1/group/event-sse';
  readonly method: HttpMethod = HttpMethod.GET;

  requestPath(request: GroupEventSseRequest): string {
    return this.path + '?groupId=' + encodeURIComponent(request.groupId);
  }
}
