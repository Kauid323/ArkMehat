import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface FriendAddressBookListRequest {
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

function readFriendAddressBookListAddressBookInfo(bytes: Uint8Array): FriendAddressBookListAddressBookInfo {
  const reader = new ProtoReader(bytes);
  const value = new FriendAddressBookListAddressBookInfo();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.id = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.name = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.avatarUrl = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 0) {
      value.isMine = reader.readInt64();
    } else if (tag.fieldNumber === 5 && tag.wireType === 0) {
      value.noNotify = reader.readInt64();
    } else if (tag.fieldNumber === 6 && tag.wireType === 0) {
      value.typ = reader.readInt64();
    } else if (tag.fieldNumber === 7 && tag.wireType === 0) {
      value.isVip = reader.readInt64();
    } else if (tag.fieldNumber === 8 && tag.wireType === 2) {
      value.nickname = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class FriendAddressBookListAddressBookItem {
  title: string = '';
  list: FriendAddressBookListAddressBookInfo[] = [];
  chatType: number = 0;
}

function readFriendAddressBookListAddressBookItem(bytes: Uint8Array): FriendAddressBookListAddressBookItem {
  const reader = new ProtoReader(bytes);
  const value = new FriendAddressBookListAddressBookItem();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.title = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.list.push(readFriendAddressBookListAddressBookInfo(reader.readBytes()));
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.chatType = reader.readInt32();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class FriendAddressBookListResult {
  list: FriendAddressBookListAddressBookItem[] = [];
  hash: string = '';
}

function readFriendAddressBookListResult(bytes: Uint8Array): FriendAddressBookListResult {
  const reader = new ProtoReader(bytes);
  const value = new FriendAddressBookListResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.list.push(readFriendAddressBookListAddressBookItem(reader.readBytes()));
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.hash = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class AddressBookList extends ProtoEndpoint<FriendAddressBookListRequest, FriendAddressBookListResult> {
  readonly path: string = '/v1/friend/address-book-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: FriendAddressBookListRequest): Uint8Array {
    const writer = new ProtoWriter();
    // A full fetch has no previous hash. Keep a non-empty protobuf POST body.
    writer.writeString(2, request.hash ?? '');
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): FriendAddressBookListResult {
    return readFriendAddressBookListResult(bytes);
  }
}
