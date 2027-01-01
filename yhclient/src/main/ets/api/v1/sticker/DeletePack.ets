import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerDeletePackRequest {
  id: number;
}

export class DeletePack extends ServiceEndpoint<StickerDeletePackRequest, void> {
  readonly path: string = '/v1/sticker/delete-pack';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
