import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface FileOfferRequest {
  deviceId: string;
  description: string;
  userId: string;
  sessionId: string;
}

export class Offer extends ServiceEndpoint<FileOfferRequest, void> {
  readonly path: string = '/v1/file/offer';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
