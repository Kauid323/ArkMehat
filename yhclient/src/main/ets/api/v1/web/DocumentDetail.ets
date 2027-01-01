import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebDocumentDetailRequest {
  documentId: number;
}

export interface WebDocumentDetailResultDetail {
  id?: number;
  name?: string;
  parentId?: number;
  markdown?: string;
  sort?: number;
  version?: number;
  delFlag?: number;
  createBy?: number;
  createTime?: string;
  updateBy?: number;
  updateTime?: string;
  remark?: string;
}

export interface WebDocumentDetailResult {
  detail?: WebDocumentDetailResultDetail;
}

export class DocumentDetail extends DataEndpoint<WebDocumentDetailRequest, WebDocumentDetailResult> {
  readonly path: string = '/v1/document/detail';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;

  requestPath(request: WebDocumentDetailRequest): string {
    return this.path + '?' + 'documentId=' + encodeURIComponent(String(request.documentId));
  }
}
