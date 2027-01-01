import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupEditShopEntryRequest {
  groupId: string;
  entryPosition: number;
}

export class EditShopEntry extends ServiceEndpoint<GroupEditShopEntryRequest, void> {
  readonly path: string = '/v1/group/edit-shop-entry';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
