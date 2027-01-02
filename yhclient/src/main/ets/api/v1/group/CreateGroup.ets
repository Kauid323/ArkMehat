import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupCreateGroupRequest {
  name: string;
  introduction: string;
  avatarUrl: string;
}

export class GroupCreateGroupResult {
  groupId: string = '';
}

export class CreateGroup extends ProtoEndpoint<GroupCreateGroupRequest, GroupCreateGroupResult> {
  readonly path: string = '/v1/group/create-group';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupCreateGroupRequest): Uint8Array {
    return encode('GroupCreateGroupRequest', request);
  }

  decodeProto(bytes: Uint8Array): GroupCreateGroupResult {
    return response<GroupCreateGroupResult>('GroupCreateGroupResult', bytes, new GroupCreateGroupResult());
  }
}
