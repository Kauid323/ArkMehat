import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebUserGoldCoinIncreaseDecreaseRecordRequest {
  size: number;
  page: number;
}

export interface WebUserGoldCoinIncreaseDecreaseRecordResultGoldCoinRecordItem {
  id?: number;
  userId?: string;
  typ?: number;
  beforeAmount?: number;
  afterAmount?: number;
  changeAmount?: number;
  reason?: string;
  remark?: string;
  createTime?: number;
}

export interface WebUserGoldCoinIncreaseDecreaseRecordResult {
  goldCoinRecord?: Array<WebUserGoldCoinIncreaseDecreaseRecordResultGoldCoinRecordItem>;
  total?: number;
}

export class UserGoldCoinIncreaseDecreaseRecord extends DataEndpoint<WebUserGoldCoinIncreaseDecreaseRecordRequest, WebUserGoldCoinIncreaseDecreaseRecordResult> {
  readonly path: string = '/v1/user/gold-coin-increase-decrease-record';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.Required;
  readonly target: RequestTarget = RequestTarget.Web;

  requestPath(request: WebUserGoldCoinIncreaseDecreaseRecordRequest): string {
    return this.path + '?' + 'size=' + encodeURIComponent(String(request.size)) +
      '&' + 'page=' + encodeURIComponent(String(request.page));
  }
}
