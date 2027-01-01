import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerRemoveStickerPackRequest {
  id: number;
}

export class RemoveStickerPack extends ServiceEndpoint<StickerRemoveStickerPackRequest, void> {
  readonly path: string = '/v1/sticker/remove-sticker-pack';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
