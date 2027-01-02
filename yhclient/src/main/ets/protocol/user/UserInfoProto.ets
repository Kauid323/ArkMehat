import { response } from '../Codec';
import { ApiError, ApiErrorKind } from '../../network/ApiError';

export interface UserInfoProto {
  userId: string;
  nickname: string;
  avatarUrl: string;
  phone: string;
  email: string;
  vip: number;
}

interface ProfileResponse {
  user?: UserInfoProto;
}

export function decodeUserInfoResponse(bytes: Uint8Array): UserInfoProto {
  const info = response<ProfileResponse>('ProfileResponse', bytes).user;
  if (!info) {
    throw new ApiError(ApiErrorKind.Decode, '响应缺少个人信息');
  }
  if (!info.userId.trim()) {
    throw new ApiError(ApiErrorKind.Decode, '响应缺少云湖 ID');
  }
  return info;
}
