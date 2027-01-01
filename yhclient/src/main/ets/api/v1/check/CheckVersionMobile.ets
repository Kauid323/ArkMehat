import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

// Only the HTTP method and path are documented. Preserve the response verbatim.
export type CheckCheckVersionMobileResult = Uint8Array;

export class CheckVersionMobile extends JsonEndpoint<void, CheckCheckVersionMobileResult, CheckCheckVersionMobileResult> {
  readonly path: string = '/v1/check/check-version-mobile';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;

  decode(bytes: Uint8Array): Uint8Array {
    return bytes;
  }

  mapResponse(response: CheckCheckVersionMobileResult): CheckCheckVersionMobileResult {
    return response;
  }
}
