import { ApiError, ApiErrorKind } from './ApiError';

export class HostConfig {
  static readonly SOCKET: string = 'wss://chat-ws-go.jwzhd.com/ws';
  static readonly CHAT: string = 'https://chat-go.jwzhd.com';
  static readonly AVATAR_REFERER: string = 'http://myapp.jwznb.com';

  static avatarUrl(url: string): string {
    if (!/^https?:\/\/[^/?#@\s]+\/[^\s]+$/i.test(url)) {
      throw new ApiError(ApiErrorKind.Encode, '头像地址无效');
    }
    return url;
  }
}
