import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupCategoryResultCategoryItemSubItemsItem {
  id?: number;
  name?: string;
  parent_id?: number;
  subItems?: Object | null;
}

export interface GroupCategoryResultCategoryItem {
  id?: number;
  name?: string;
  parent_id?: number;
  subItems?: Array<GroupCategoryResultCategoryItemSubItemsItem>;
}

export interface GroupCategoryResult {
  category?: Array<GroupCategoryResultCategoryItem>;
}

export class Category extends DataEndpoint<void, GroupCategoryResult> {
  readonly path: string = '/v1/group/category';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
