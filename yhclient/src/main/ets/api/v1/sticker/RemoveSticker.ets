import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerRemoveStickerRequest {
  id: number;
}

export class RemoveSticker extends ServiceEndpoint<StickerRemoveStickerRequest, void> {
  readonly path: string = '/v1/sticker/remove-sticker';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
