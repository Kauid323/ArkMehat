import { ApiError, ApiErrorKind } from '../network/ApiError';
import { ProtoReader } from './ProtoReader';

export interface ResponseHeaderData {
  code: number;
  message: string;
}

export function decodeResponseHeader(bytes: Uint8Array): ResponseHeaderData {
  const reader = new ProtoReader(bytes);
  let code = 0;
  let message = '';
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 0) {
      reader.readInt64();
    } else if (tag.fieldNumber === 2 && tag.wireType === 0) {
      code = reader.readInt32();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      message = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return { code: code, message: message };
}

export function checkResponseHeader(header: ResponseHeaderData | undefined): void {
  if (!header) {
    throw new ApiError(ApiErrorKind.Decode, '响应缺少状态头');
  }
  if (header.code === 2 || header.code === -101) {
    throw new ApiError(ApiErrorKind.Auth, header.message || '登录已失效', 0, header.code);
  }
  if (header.code !== 1) {
    throw new ApiError(ApiErrorKind.Business, header.message || `云湖业务错误（${header.code}）`, 0, header.code);
  }
}
