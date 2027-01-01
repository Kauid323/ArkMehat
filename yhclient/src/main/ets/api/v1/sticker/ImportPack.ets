import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerImportPackRequest {
  name: string;
  fileKey: string;
}

export class ImportPack extends ServiceEndpoint<StickerImportPackRequest, void> {
  readonly path: string = '/v1/sticker/import-pack';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
