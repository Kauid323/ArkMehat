import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerRenamePackRequest {
  id: number;
  name: string;
}

export class RenamePack extends ServiceEndpoint<StickerRenamePackRequest, void> {
  readonly path: string = '/v1/sticker/rename-pack';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
