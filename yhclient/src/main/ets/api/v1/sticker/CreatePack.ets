import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerCreatePackRequest {
  name: string;
}

export interface StickerCreatePackResult {
  id?: number;
}

export class CreatePack extends DataEndpoint<StickerCreatePackRequest, StickerCreatePackResult> {
  readonly path: string = '/v1/sticker/create-pack';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
