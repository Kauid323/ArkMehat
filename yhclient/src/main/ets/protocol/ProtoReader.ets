import { ApiError, ApiErrorKind } from '../network/ApiError';
import { decodeUtf8 } from './Utf8';

export interface ProtoTag {
  fieldNumber: number;
  wireType: number;
}

export class ProtoReader {
  private readonly bytes: Uint8Array;
  private offset: number = 0;

  constructor(bytes: Uint8Array) {
    this.bytes = bytes;
  }

  isEnd(): boolean {
    return this.offset >= this.bytes.length;
  }

  readTag(): ProtoTag {
    const tag = this.readVarint();
    if (tag <= 0 || tag > 0xFFFFFFFF) {
      throw new ApiError(ApiErrorKind.Decode, '无效的 Protobuf tag');
    }
    const fieldNumber = Math.floor(tag / 8);
    const wireType = tag % 8;
    if (fieldNumber <= 0) {
      throw new ApiError(ApiErrorKind.Decode, '无效的 Protobuf 字段编号');
    }
    if (wireType !== 0 && wireType !== 1 && wireType !== 2 && wireType !== 5) {
      throw new ApiError(ApiErrorKind.Decode, '不支持的 Protobuf wire type');
    }
    return { fieldNumber: fieldNumber, wireType: wireType };
  }

  readVarint(low32: boolean = false): number {
    let result = 0;
    let multiplier = 1;
    let count = 0;
    while (true) {
      if (this.offset >= this.bytes.length) {
        throw new ApiError(ApiErrorKind.Decode, 'Protobuf 数据被截断');
      }
      const byte = this.bytes[this.offset];
      this.offset++;
      if (count === 9 && byte > 1) {
        throw new ApiError(ApiErrorKind.Decode, 'Protobuf varint 超出 64 位');
      }
      // Negative int32 values use a sign-extended ten-byte varint. Keep the low bits exact.
      if (!low32 || count < 5) {
        result += (byte & 0x7F) * multiplier;
      }
      if ((byte & 0x80) === 0) {
        return result;
      }
      multiplier *= 128;
      count++;
      if (count >= 10) {
        throw new ApiError(ApiErrorKind.Decode, 'Protobuf varint 过长');
      }
    }
  }

  readInt32(): number {
    const value = this.readVarint(true) % 0x100000000;
    if (value > 0x7FFFFFFF) {
      return value - 0x100000000;
    }
    return value;
  }

  readInt64(): number {
    return this.readVarint();
  }

  readBool(): boolean {
    return this.readVarint() !== 0;
  }

  readBytes(): Uint8Array {
    const length = this.readVarint();
    if (length < 0 || this.offset + length > this.bytes.length) {
      throw new ApiError(ApiErrorKind.Decode, 'Protobuf 数据被截断');
    }
    const result = new Uint8Array(length);
    for (let i = 0; i < length; i++) {
      result[i] = this.bytes[this.offset + i];
    }
    this.offset += length;
    return result;
  }

  readString(): string {
    return decodeUtf8(this.readBytes());
  }

  skipField(wireType: number): void {
    if (wireType === 0) {
      this.readVarint();
      return;
    }
    if (wireType === 1) {
      this.skipBytes(8);
      return;
    }
    if (wireType === 2) {
      this.skipBytes(this.readVarint());
      return;
    }
    if (wireType === 5) {
      this.skipBytes(4);
      return;
    }
    throw new ApiError(ApiErrorKind.Decode, '不支持的 Protobuf wire type');
  }

  private skipBytes(length: number): void {
    if (length < 0 || this.offset + length > this.bytes.length) {
      throw new ApiError(ApiErrorKind.Decode, 'Protobuf 数据被截断');
    }
    this.offset += length;
  }
}
