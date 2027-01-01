import { ApiError, ApiErrorKind } from '../network/ApiError';
import { ProtoReader } from './ProtoReader';
import { ProtoWriter } from './ProtoWriter';
import { checkResponseHeader, decodeResponseHeader } from './ResponseHeader';
import type { ResponseHeaderData } from './ResponseHeader';
import { decodeUtf8 } from './Utf8';

// UserGet, GroupInfo and BotInfo all use field 2 for the requested ID and response entity.
export function encodeDetail(id: string): Uint8Array {
  const writer = new ProtoWriter();
  writer.writeString(2, id);
  return writer.toBytes();
}

export class DetailFields {
  private readonly blobs: Map<number, Uint8Array[]> = new Map();
  private readonly numbers: Map<number, number> = new Map();

  constructor(bytes: Uint8Array) {
    const reader = new ProtoReader(bytes);
    while (!reader.isEnd()) {
      const tag = reader.readTag();
      if (tag.wireType === 2) {
        const values: Uint8Array[] = this.blobs.get(tag.fieldNumber) ?? [];
        values.push(reader.readBytes());
        this.blobs.set(tag.fieldNumber, values);
      } else if (tag.wireType === 0) {
        this.numbers.set(tag.fieldNumber, reader.readInt64());
      } else {
        reader.skipField(tag.wireType);
      }
    }
  }

  text(field: number): string {
    const bytes = this.blobs.get(field)?.[0];
    return bytes ? decodeUtf8(bytes) : '';
  }

  repeated(field: number): Uint8Array[] {
    return this.blobs.get(field) ?? [];
  }

  child(field: number): DetailFields {
    return new DetailFields(this.blobs.get(field)?.[0] ?? new Uint8Array(0));
  }

  numberAt(field: number): number {
    return this.numbers.get(field) ?? 0;
  }
}

export function decodeDetail(bytes: Uint8Array): DetailFields {
  const reader = new ProtoReader(bytes);
  let header: ResponseHeaderData | undefined = undefined;
  let data: Uint8Array | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      data = reader.readBytes();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  if (!data) {
    throw new ApiError(ApiErrorKind.Decode, '响应缺少会话资料');
  }
  return new DetailFields(data);
}
