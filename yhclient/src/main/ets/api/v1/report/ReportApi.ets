import { Create } from './Create';
import { ApiClient } from '../../../network/ApiClient';

export class ReportApi {
  readonly create: Create;

  constructor(client: ApiClient) {
    this.create = new Create(client);
  }
}
