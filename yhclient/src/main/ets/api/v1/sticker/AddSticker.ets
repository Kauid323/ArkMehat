import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerAddStickerRequest {
  name: string;
  url: string;
  stickerPackId: number;
}

export class AddSticker extends ServiceEndpoint<StickerAddStickerRequest, void> {
  readonly path: string = '/v1/sticker/add-sticker';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
