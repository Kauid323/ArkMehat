import { ApiError, ApiErrorKind } from '../network/ApiError';

export function encodeUtf8(text: string): Uint8Array {
  const bytes: number[] = [];
  for (let i = 0; i < text.length; i++) {
    let code = text.charCodeAt(i);
    if (code >= 0xD800 && code <= 0xDBFF && i + 1 < text.length) {
      const next = text.charCodeAt(i + 1);
      if (next >= 0xDC00 && next <= 0xDFFF) {
        code = 0x10000 + ((code - 0xD800) << 10) + (next - 0xDC00);
        i++;
      }
    }
    if (code < 0x80) {
      bytes.push(code);
    } else if (code < 0x800) {
      bytes.push(0xC0 | (code >> 6));
      bytes.push(0x80 | (code & 0x3F));
    } else if (code < 0x10000) {
      bytes.push(0xE0 | (code >> 12));
      bytes.push(0x80 | ((code >> 6) & 0x3F));
      bytes.push(0x80 | (code & 0x3F));
    } else {
      bytes.push(0xF0 | (code >> 18));
      bytes.push(0x80 | ((code >> 12) & 0x3F));
      bytes.push(0x80 | ((code >> 6) & 0x3F));
      bytes.push(0x80 | (code & 0x3F));
    }
  }
  const result = new Uint8Array(bytes.length);
  for (let i = 0; i < bytes.length; i++) {
    result[i] = bytes[i];
  }
  return result;
}

export function decodeUtf8(bytes: Uint8Array): string {
  let result = '';
  let i = 0;
  while (i < bytes.length) {
    const b0 = bytes[i];
    i++;
    if (b0 < 0x80) {
      result += String.fromCharCode(b0);
      continue;
    }
    if ((b0 & 0xE0) === 0xC0) {
      if (i >= bytes.length) {
        throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
      }
      const b1 = bytes[i];
      i++;
      if ((b1 & 0xC0) !== 0x80) {
        throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
      }
      const code = ((b0 & 0x1F) << 6) | (b1 & 0x3F);
      if (code < 0x80) {
        throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
      }
      result += String.fromCharCode(code);
      continue;
    }
    if ((b0 & 0xF0) === 0xE0) {
      if (i + 1 >= bytes.length) {
        throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
      }
      const b1 = bytes[i];
      const b2 = bytes[i + 1];
      i += 2;
      if ((b1 & 0xC0) !== 0x80 || (b2 & 0xC0) !== 0x80) {
        throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
      }
      const code = ((b0 & 0x0F) << 12) | ((b1 & 0x3F) << 6) | (b2 & 0x3F);
      if (code < 0x800 || (code >= 0xD800 && code <= 0xDFFF)) {
        throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
      }
      result += String.fromCharCode(code);
      continue;
    }
    if ((b0 & 0xF8) === 0xF0) {
      if (i + 2 >= bytes.length) {
        throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
      }
      const b1 = bytes[i];
      const b2 = bytes[i + 1];
      const b3 = bytes[i + 2];
      i += 3;
      if ((b1 & 0xC0) !== 0x80 || (b2 & 0xC0) !== 0x80 || (b3 & 0xC0) !== 0x80) {
        throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
      }
      const code = ((b0 & 0x07) << 18) | ((b1 & 0x3F) << 12) | ((b2 & 0x3F) << 6) | (b3 & 0x3F);
      if (code < 0x10000 || code > 0x10FFFF) {
        throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
      }
      const offset = code - 0x10000;
      result += String.fromCharCode(0xD800 + (offset >> 10), 0xDC00 + (offset & 0x3FF));
      continue;
    }
    throw new ApiError(ApiErrorKind.Decode, '无效的 UTF-8 字符串');
  }
  return result;
}
