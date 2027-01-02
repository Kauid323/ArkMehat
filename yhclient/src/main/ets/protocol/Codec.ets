import nativeProto from 'libyhproto.so';
import { checkResponseHeader } from './ResponseHeader';
import type { ResponseHeaderData } from './ResponseHeader';

interface Envelope {
  header?: ResponseHeaderData;
}

export function encode(name: string, value: Object): Uint8Array {
  return nativeProto.encode(name, value);
}

export function decode<T>(name: string, bytes: Uint8Array, target?: Object): T {
  return nativeProto.decode(name, bytes, target) as T;
}

export function response<T>(name: string, bytes: Uint8Array, target?: Object): T {
  const value = nativeProto.decode(name, bytes, target);
  checkResponseHeader((value as Envelope).header);
  return value as T;
}
