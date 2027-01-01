import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerAddRequest {
  id: number;
}

export class Add extends ServiceEndpoint<StickerAddRequest, void> {
  readonly path: string = '/v1/sticker/add';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
