import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserGoldCoinIncreaseDecreaseRecordRequest {
  size: number;
  page: number;
}

export interface UserGoldCoinIncreaseDecreaseRecordResultGoldCoinRecordItem {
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

export interface UserGoldCoinIncreaseDecreaseRecordResult {
  goldCoinRecord?: Array<UserGoldCoinIncreaseDecreaseRecordResultGoldCoinRecordItem>;
  total?: number;
}

export class GoldCoinIncreaseDecreaseRecord extends DataEndpoint<UserGoldCoinIncreaseDecreaseRecordRequest, UserGoldCoinIncreaseDecreaseRecordResult> {
  readonly path: string = '/v1/user/gold-coin-increase-decrease-record';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
