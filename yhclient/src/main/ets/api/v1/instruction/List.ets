import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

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

export class InstructionListResult {
  data?: InstructionListData;
}

export class List extends ProtoEndpoint<InstructionListRequest, InstructionListResult> {
  readonly path: string = '/v1/instruction/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: InstructionListRequest): Uint8Array {
    return encode('InstructionListRequest', request);
  }

  decodeProto(bytes: Uint8Array): InstructionListResult {
    return response<InstructionListResult>('InstructionListResult', bytes, new InstructionListResult());
  }
}
