import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface FriendAddressBookListRequest {
  hash?: string;
}

interface WireRequest {
  hash?: string;
}

export class FriendAddressBookListAddressBookInfo {
  id: string = '';
  name: string = '';
  avatarUrl: string = '';
  isMine: number = 0;
  noNotify: number = 0;
  typ: number = 0;
  isVip: number = 0;
  nickname: string = '';
}

export class FriendAddressBookListAddressBookItem {
  title: string = '';
  list: FriendAddressBookListAddressBookInfo[] = [];
  chatType: number = 0;
}

export class FriendAddressBookListResult {
  list: FriendAddressBookListAddressBookItem[] = [];
  hash: string = '';
}

export class AddressBookList extends ProtoEndpoint<FriendAddressBookListRequest, FriendAddressBookListResult> {
  readonly path: string = '/v1/friend/address-book-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: FriendAddressBookListRequest): Uint8Array {
    const body: WireRequest = {
      hash: request.hash ?? ''
    };
    return encode('FriendAddressBookListRequest', body);
  }

  decodeProto(bytes: Uint8Array): FriendAddressBookListResult {
    return response<FriendAddressBookListResult>('FriendAddressBookListResult', bytes, new FriendAddressBookListResult());
  }
}
