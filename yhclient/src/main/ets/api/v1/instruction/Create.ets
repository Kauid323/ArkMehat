import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface InstructionCreateRequest {
  name: string;
  desc: string;
  hintText: string;
  defaultText: string;
  type: number;
  botId: string;
}

export class Create extends ServiceEndpoint<InstructionCreateRequest, void> {
  readonly path: string = '/v1/instruction/create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
