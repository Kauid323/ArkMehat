import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface InstructionListRequest {
  botId: string;
}

export class InstructionListData {
  commandId: number = 0;
  botId: string = '';
  commandName: string = '';
  instructionType: number = 0;
  commandDefaultText: string = '';
  commandSettingsJson: string = '';
}

function readInstructionListData(bytes: Uint8Array): InstructionListData {
  const reader = new ProtoReader(bytes);
  const value = new InstructionListData();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 0) {
      value.commandId = reader.readInt64();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.botId = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.commandName = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 0) {
      value.instructionType = reader.readInt32();
    } else if (tag.fieldNumber === 7 && tag.wireType === 2) {
      value.commandDefaultText = reader.readString();
    } else if (tag.fieldNumber === 10 && tag.wireType === 2) {
      value.commandSettingsJson = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class InstructionListResult {
  data?: InstructionListData;
}

function readInstructionListResult(bytes: Uint8Array): InstructionListResult {
  const reader = new ProtoReader(bytes);
  const value = new InstructionListResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.data = readInstructionListData(reader.readBytes());
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class List extends ProtoEndpoint<InstructionListRequest, InstructionListResult> {
  readonly path: string = '/v1/instruction/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: InstructionListRequest): Uint8Array {
    const writer = new ProtoWriter();
    writer.writeString(3, request.botId);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): InstructionListResult {
    return readInstructionListResult(bytes);
  }
}
