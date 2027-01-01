import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebDocumentMenusResultMenuItemSubItemsItem {
  id?: number;
  name?: string;
  parent_id?: number;
  subItems?: Object | null;
}

export interface WebDocumentMenusResultMenuItem {
  id?: number;
  name?: string;
  parent_id?: number;
  subItems?: Array<WebDocumentMenusResultMenuItemSubItemsItem>;
}

export interface WebDocumentMenusResult {
  menu?: Array<WebDocumentMenusResultMenuItem>;
}

export class DocumentMenus extends DataEndpoint<void, WebDocumentMenusResult> {
  readonly path: string = '/v1/document/menus';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
