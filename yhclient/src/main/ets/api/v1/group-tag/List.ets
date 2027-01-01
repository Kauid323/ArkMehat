import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupTagListRequest {
  groupId: string;
  size: number;
  page: number;
  tag: string;
}

export interface GroupTagListResultListItem {
  id?: number;
  groupId?: string;
  tag?: string;
  color?: string;
  desc?: string;
  sort?: number;
  delFlag?: number;
  createTime?: number;
}

export interface GroupTagListResult {
  list?: Array<GroupTagListResultListItem>;
}

export class List extends DataEndpoint<GroupTagListRequest, GroupTagListResult> {
  readonly path: string = '/v1/group-tag/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
