import { ShopProductRecommend } from './ShopProductRecommend';
import { TaskMyTaskInfo } from './TaskMyTaskInfo';
import { ShopProductDetail } from './ShopProductDetail';
import { TaskRaffle } from './TaskRaffle';
import { ApiClient } from '../../../network/ApiClient';

export class CoinApi {
  readonly shopProductRecommend: ShopProductRecommend;
  readonly taskMyTaskInfo: TaskMyTaskInfo;
  readonly shopProductDetail: ShopProductDetail;
  readonly taskRaffle: TaskRaffle;

  constructor(client: ApiClient) {
    this.shopProductRecommend = new ShopProductRecommend(client);
    this.taskMyTaskInfo = new TaskMyTaskInfo(client);
    this.shopProductDetail = new ShopProductDetail(client);
    this.taskRaffle = new TaskRaffle(client);
  }
}
