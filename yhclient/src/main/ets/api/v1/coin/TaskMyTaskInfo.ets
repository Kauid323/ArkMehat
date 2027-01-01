import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CoinTaskMyTaskInfoResult {
  adsWatchNumber?: number;
  avatarEditNumber?: number;
  nicknameEditNumber?: number;
  raffleTimes?: number;
}

export class TaskMyTaskInfo extends DataEndpoint<void, CoinTaskMyTaskInfoResult> {
  readonly path: string = '/v1/coin/task/my-task-info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
