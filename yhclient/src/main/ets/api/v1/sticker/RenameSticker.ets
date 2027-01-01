import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerRenameStickerRequest {
  id: number;
  name: string;
}

export class RenameSticker extends ServiceEndpoint<StickerRenameStickerRequest, void> {
  readonly path: string = '/v1/sticker/rename-sticker';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
