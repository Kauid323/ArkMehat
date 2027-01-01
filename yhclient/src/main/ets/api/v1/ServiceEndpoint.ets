import { ApiError, ApiErrorKind } from '../../network/ApiError';
import { JsonEndpoint } from '../../network/JsonEndpoint';
import { checkJsonResponse } from './JsonResult';
import type { YunhuJsonResponse } from './JsonResult';

export interface ServiceReply<T> extends YunhuJsonResponse {
  data?: T;
}

export abstract class DataEndpoint<Req, Res> extends JsonEndpoint<Req, ServiceReply<Res>, Res> {
  mapResponse(response: ServiceReply<Res>): Res {
    checkJsonResponse(response, '请求失败');
    if (!response.data || typeof response.data !== 'object' || Array.isArray(response.data)) {
      throw new ApiError(ApiErrorKind.Decode, '响应缺少数据对象');
    }
    return response.data;
  }
}

export abstract class ServiceEndpoint<Req, Res> extends JsonEndpoint<Req, ServiceReply<Res>, void> {
  mapResponse(response: ServiceReply<Res>): void {
    checkJsonResponse(response, '请求失败');
  }
}
