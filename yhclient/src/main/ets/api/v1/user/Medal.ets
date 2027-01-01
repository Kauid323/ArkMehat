import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';

export class UserMedalMedal {
  id: number = 0;
  name: string = '';
  desc: string = '';
  imageUrl: string = '';
  sort: number = 0;
}

export function readUserMedalMedal(bytes: Uint8Array): UserMedalMedal {
  const reader = new ProtoReader(bytes);
  const value = new UserMedalMedal();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 0) {
      value.id = reader.readInt64();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.name = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.desc = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.imageUrl = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 0) {
      value.sort = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class UserMedalResult {
  medal: UserMedalMedal[] = [];
}

function readUserMedalResult(bytes: Uint8Array): UserMedalResult {
  const reader = new ProtoReader(bytes);
  const value = new UserMedalResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.medal.push(readUserMedalMedal(reader.readBytes()));
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class Medal extends ProtoEndpoint<void, UserMedalResult> {
  readonly path: string = '/v1/user/medal';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(): Uint8Array {
    return new Uint8Array(0);
  }

  decodeProto(bytes: Uint8Array): UserMedalResult {
    return readUserMedalResult(bytes);
  }
}
