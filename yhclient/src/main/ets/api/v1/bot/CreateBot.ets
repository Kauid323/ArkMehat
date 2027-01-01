import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface BotCreateBotRequest {
  name: string;
  introduction: string;
  avatarUrl: string;
  private: boolean;
}

export class BotCreateBotBot {
  botId: string = '';
  botName: string = '';
  botNameId: number = 0;
  botAvatar: string = '';
  botAvatarId: number = 0;
  botDescription: string = '';
  createBy: string = '';
  createTime: number = 0;
  headcount: number = 0;
  private: number = 0;
  isStop: number = 0;
  settingJson: string = '';
  alwaysAgree: number = 0;
  type: number = 0;
  noNotify: number = 0;
  banId: number = 0;
  banEndTime: number = 0;
  isSticky: number = 0;
  delFlag: number = 0;
  groupLimit: number = 0;
  isBigModel: number = 0;
  banReason: string = '';
}

function readBotCreateBotBot(bytes: Uint8Array): BotCreateBotBot {
  const reader = new ProtoReader(bytes);
  const value = new BotCreateBotBot();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.botId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.botName = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.botNameId = reader.readInt64();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.botAvatar = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 0) {
      value.botAvatarId = reader.readInt64();
    } else if (tag.fieldNumber === 6 && tag.wireType === 2) {
      value.botDescription = reader.readString();
    } else if (tag.fieldNumber === 7 && tag.wireType === 2) {
      value.createBy = reader.readString();
    } else if (tag.fieldNumber === 8 && tag.wireType === 0) {
      value.createTime = reader.readInt64();
    } else if (tag.fieldNumber === 9 && tag.wireType === 0) {
      value.headcount = reader.readInt64();
    } else if (tag.fieldNumber === 10 && tag.wireType === 0) {
      value.private = reader.readInt32();
    } else if (tag.fieldNumber === 11 && tag.wireType === 0) {
      value.isStop = reader.readInt64();
    } else if (tag.fieldNumber === 12 && tag.wireType === 2) {
      value.settingJson = reader.readString();
    } else if (tag.fieldNumber === 13 && tag.wireType === 0) {
      value.alwaysAgree = reader.readInt64();
    } else if (tag.fieldNumber === 14 && tag.wireType === 0) {
      value.type = reader.readInt32();
    } else if (tag.fieldNumber === 15 && tag.wireType === 0) {
      value.noNotify = reader.readInt32();
    } else if (tag.fieldNumber === 16 && tag.wireType === 0) {
      value.banId = reader.readInt64();
    } else if (tag.fieldNumber === 17 && tag.wireType === 0) {
      value.banEndTime = reader.readInt64();
    } else if (tag.fieldNumber === 18 && tag.wireType === 0) {
      value.isSticky = reader.readInt64();
    } else if (tag.fieldNumber === 19 && tag.wireType === 0) {
      value.delFlag = reader.readInt64();
    } else if (tag.fieldNumber === 20 && tag.wireType === 0) {
      value.groupLimit = reader.readInt64();
    } else if (tag.fieldNumber === 21 && tag.wireType === 0) {
      value.isBigModel = reader.readInt64();
    } else if (tag.fieldNumber === 22 && tag.wireType === 2) {
      value.banReason = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class BotCreateBotResult {
  data?: BotCreateBotBot;
}

function readBotCreateBotResult(bytes: Uint8Array): BotCreateBotResult {
  const reader = new ProtoReader(bytes);
  const value = new BotCreateBotResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.data = readBotCreateBotBot(reader.readBytes());
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class CreateBot extends ProtoEndpoint<BotCreateBotRequest, BotCreateBotResult> {
  readonly path: string = '/v1/bot/create-bot';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: BotCreateBotRequest): Uint8Array {
    const writer = new ProtoWriter();
    writer.writeString(2, request.name);
    writer.writeString(3, request.introduction);
    writer.writeString(4, request.avatarUrl);
    writer.writeBool(5, request.private);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): BotCreateBotResult {
    return readBotCreateBotResult(bytes);
  }
}
