import nativeProto from 'libyhproto.so';
import { ApiError, ApiErrorKind } from '../network/ApiError';
import { checkResponseHeader } from './ResponseHeader';
import type { ResponseHeaderData } from './ResponseHeader';

import { HostConfig } from '../network/HostConfig';

function resolveImage(url: string, name: string): string {
  return HostConfig.messageImageUrl(url) || HostConfig.messageImageUrl(name);
}

interface Envelope {
  header?: ResponseHeaderData;
}

function requireCodec(kind: ApiErrorKind): void {
  if (!nativeProto || typeof nativeProto.encode !== 'function' || typeof nativeProto.decode !== 'function') {
    throw new ApiError(kind, '无法加载 Protobuf 原生模块 libyhproto.so');
  }
}

export function encode(name: string, value: Object): Uint8Array {
  requireCodec(ApiErrorKind.Encode);
  return nativeProto.encode(name, value);
}

export function decode<T>(name: string, bytes: Uint8Array, target?: Object): T {
  requireCodec(ApiErrorKind.Decode);
  try {
    return nativeProto.decode(name, bytes, target, resolveImage) as T;
  } catch (error) {
    const detail = error instanceof Error ? error.message : String(error);
    throw new ApiError(ApiErrorKind.Decode, `响应解码失败（${name}）：${detail}`);
  }
}

export function response<T>(name: string, bytes: Uint8Array, target?: Object): T {
  const value = decode<Object>(name, bytes, target);
  checkResponseHeader((value as Envelope).header);
  return value as T;
}
