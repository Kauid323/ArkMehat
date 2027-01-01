import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerSortRequest {
  sort: string;
}

export class Sort extends ServiceEndpoint<StickerSortRequest, void> {
  readonly path: string = '/v1/sticker/sort';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
