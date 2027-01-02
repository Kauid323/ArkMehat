import { encode } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';

export interface GroupDismissGroupRequest {
  groupId: string;
}

export class DismissGroup extends ProtoEndpoint<GroupDismissGroupRequest, void> {
  readonly path: string = '/v1/group/dismiss-group';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupDismissGroupRequest): Uint8Array {
    return encode('GroupDismissGroupRequest', request);
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
