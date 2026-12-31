import { ApiError, ApiErrorKind } from '../../network/ApiError';
import { ProtoReader } from '../ProtoReader';
import { checkResponseHeader, decodeResponseHeader } from '../ResponseHeader';
import type { ResponseHeaderData } from '../ResponseHeader';

export interface UserInfoProto {
  userId: string;
  nickname: string;
  avatarUrl: string;
  phone: string;
  email: string;
  vip: number;
}

export function decodeUserInfoResponse(bytes: Uint8Array): UserInfoProto {
  const reader = new ProtoReader(bytes);
  let header: ResponseHeaderData | undefined = undefined;
  let user: Uint8Array | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      user = reader.readBytes();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  if (!user) {
    throw new ApiError(ApiErrorKind.Decode, '响应缺少个人信息');
  }
  const data = new ProtoReader(user);
  const info: UserInfoProto = { userId: '', nickname: '', avatarUrl: '', phone: '', email: '', vip: 0 };
  while (!data.isEnd()) {
    const tag = data.readTag();
    if (tag.wireType === 2 && tag.fieldNumber === 1) {
      info.userId = data.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 2) {
      info.nickname = data.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 4) {
      info.avatarUrl = data.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 6) {
      info.phone = data.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 7) {
      info.email = data.readString();
    } else if (tag.wireType === 0 && tag.fieldNumber === 9) {
      info.vip = data.readInt32();
    } else {
      data.skipField(tag.wireType);
    }
  }
  if (!info.userId.trim()) {
    throw new ApiError(ApiErrorKind.Decode, '响应缺少云湖 ID');
  }
  return info;
}
