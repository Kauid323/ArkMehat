import { ApiError, ApiErrorKind } from '../network/ApiError';
import { encodeUtf8 } from './Utf8';

export class ProtoWriter {
  private bytes: number[] = [];

  writeVarint(value: number): void {
    if (value < 0 || value === Infinity || value !== Math.floor(value)) {
      throw new ApiError(ApiErrorKind.Encode, '无效的 varint');
    }
    let current = value;
    while (current > 127) {
      this.bytes.push((current % 128) + 128);
      current = Math.floor(current / 128);
    }
    this.bytes.push(current);
  }

  writeTag(fieldNumber: number, wireType: number): void {
    if (fieldNumber <= 0) {
      throw new ApiError(ApiErrorKind.Encode, '无效的字段编号');
    }
    this.writeVarint(fieldNumber * 8 + wireType);
  }

  writeInt32(fieldNumber: number, value: number): void {
    this.writeTag(fieldNumber, 0);
    this.writeVarint(value);
  }

  writeInt64(fieldNumber: number, value: number): void {
    this.writeTag(fieldNumber, 0);
    this.writeVarint(value);
  }

  writeBool(fieldNumber: number, value: boolean): void {
    this.writeTag(fieldNumber, 0);
    this.writeVarint(value ? 1 : 0);
  }

  writeString(fieldNumber: number, value: string): void {
    const encoded = encodeUtf8(value);
    this.writeTag(fieldNumber, 2);
    this.writeVarint(encoded.length);
    this.pushBytes(encoded);
  }

  writeMessage(fieldNumber: number, message: Uint8Array): void {
    this.writeTag(fieldNumber, 2);
    this.writeVarint(message.length);
    this.pushBytes(message);
  }

  toBytes(): Uint8Array {
    const result = new Uint8Array(this.bytes.length);
    for (let i = 0; i < this.bytes.length; i++) {
      result[i] = this.bytes[i];
    }
    return result;
  }

  private pushBytes(bytes: Uint8Array): void {
    for (let i = 0; i < bytes.length; i++) {
      this.bytes.push(bytes[i]);
    }
  }
}
