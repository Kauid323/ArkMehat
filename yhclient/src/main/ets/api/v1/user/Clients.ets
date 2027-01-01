import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';

export class UserClientsClientsInfo {
  userId: string = '';
  platform: string = '';
  deviceId: string = '';
  loginTimestamp: number = 0;
}

function readUserClientsClientsInfo(bytes: Uint8Array): UserClientsClientsInfo {
  const reader = new ProtoReader(bytes);
  const value = new UserClientsClientsInfo();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.userId = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.platform = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.deviceId = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 0) {
      value.loginTimestamp = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class UserClientsResult {
  devices: UserClientsClientsInfo[] = [];
}

function readUserClientsResult(bytes: Uint8Array): UserClientsResult {
  const reader = new ProtoReader(bytes);
  const value = new UserClientsResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.devices.push(readUserClientsClientsInfo(reader.readBytes()));
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class Clients extends ProtoEndpoint<void, UserClientsResult> {
  readonly path: string = '/v1/user/clients';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(): Uint8Array {
    return new Uint8Array(0);
  }

  decodeProto(bytes: Uint8Array): UserClientsResult {
    return readUserClientsResult(bytes);
  }
}
