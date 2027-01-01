import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface BotJoinGroupListRequest {
  size: number;
  page: number;
  botId: string;
  keywords?: string;
}

export class BotJoinGroupListGroup {
  id: string = '';
  name: string = '';
  avatarUrl: string = '';
}

function readBotJoinGroupListGroup(bytes: Uint8Array): BotJoinGroupListGroup {
  const reader = new ProtoReader(bytes);
  const value = new BotJoinGroupListGroup();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.id = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.name = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.avatarUrl = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class BotJoinGroupListResult {
  group: BotJoinGroupListGroup[] = [];
  total: number = 0;
}

function readBotJoinGroupListResult(bytes: Uint8Array): BotJoinGroupListResult {
  const reader = new ProtoReader(bytes);
  const value = new BotJoinGroupListResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.group.push(readBotJoinGroupListGroup(reader.readBytes()));
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.total = reader.readInt32();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class JoinGroupList extends ProtoEndpoint<BotJoinGroupListRequest, BotJoinGroupListResult> {
  readonly path: string = '/v1/bot/join-group-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: BotJoinGroupListRequest): Uint8Array {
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

  decodeProto(bytes: Uint8Array): BotJoinGroupListResult {
    return readBotJoinGroupListResult(bytes);
  }
}
