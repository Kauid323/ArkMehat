import { VipProductList } from './VipProductList';
import { VipBenefitsList } from './VipBenefitsList';
import { ApiClient } from '../../../network/ApiClient';

export class VipApi {
  readonly vipProductList: VipProductList;
  readonly vipBenefitsList: VipBenefitsList;

  constructor(client: ApiClient) {
    this.vipProductList = new VipProductList(client);
    this.vipBenefitsList = new VipBenefitsList(client);
  }
}
