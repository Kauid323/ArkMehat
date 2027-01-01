import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface BotFollowerListRequest {
  size: number;
  page: number;
  botId: string;
  keywords?: string;
}

export class BotFollowerListUser {
  userId: string = '';
  name: string = '';
  avatarUrl: string = '';
  isVip: boolean = false;
}

function readBotFollowerListUser(bytes: Uint8Array): BotFollowerListUser {
  const reader = new ProtoReader(bytes);
  const value = new BotFollowerListUser();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.userId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.name = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.avatarUrl = reader.readString();
    } else if (tag.fieldNumber === 6 && tag.wireType === 0) {
      value.isVip = reader.readBool();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class BotFollowerListResult {
  user: BotFollowerListUser[] = [];
  total: number = 0;
}

function readBotFollowerListResult(bytes: Uint8Array): BotFollowerListResult {
  const reader = new ProtoReader(bytes);
  const value = new BotFollowerListResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.user.push(readBotFollowerListUser(reader.readBytes()));
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.total = reader.readInt32();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class FollowerList extends ProtoEndpoint<BotFollowerListRequest, BotFollowerListResult> {
  readonly path: string = '/v1/bot/follower-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: BotFollowerListRequest): Uint8Array {
    const writer = new ProtoWriter();
    const pagination = new ProtoWriter();
    pagination.writeInt32(1, request.size);
    pagination.writeInt32(2, request.page);
    writer.writeMessage(2, pagination.toBytes());
    writer.writeString(3, request.botId);
    if (request.keywords !== undefined) {
      writer.writeString(4, request.keywords);
    }
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): BotFollowerListResult {
    return readBotFollowerListResult(bytes);
  }
}
