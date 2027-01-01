import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MiscConfigureDistributionResult {
  audioUrl?: string;
  fileUrl?: string;
  imageUrl?: string;
  serverUrl?: string;
  shareUrl?: string;
  videoUrl?: string;
  websocketUrl?: string;
}

export class ConfigureDistribution extends DataEndpoint<void, MiscConfigureDistributionResult> {
  readonly path: string = '/v1/misc/configure-distribution';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
