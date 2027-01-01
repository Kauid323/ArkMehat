import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface InstructionEditRequest {
  id: number;
  name: string;
  desc: string;
  botId: string;
  customJson: string;
  type: number;
  delFlag: number;
}

export class Edit extends ServiceEndpoint<InstructionEditRequest, void> {
  readonly path: string = '/v1/instruction/edit';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
