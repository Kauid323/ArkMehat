import { ApiError, ApiErrorKind } from '../network/ApiError';
import { encode, response } from './Codec';

interface DetailRequest {
  id: string;
}

interface DetailResponse<T> {
  data?: T;
}

export function encodeDetail(id: string): Uint8Array {
  const request: DetailRequest = { id: id };
  return encode('DetailRequest', request);
}

export function decodeDetail<T>(name: string, bytes: Uint8Array): T {
  const data = response<DetailResponse<T>>(name, bytes).data;
  if (!data) {
    throw new ApiError(ApiErrorKind.Decode, '响应缺少会话资料');
  }
  return data;
}
