import { ApiError, ApiErrorKind } from './ApiError';

export class HostConfig {
  static readonly SOCKET: string = 'wss://chat-ws-go.jwzhd.com/ws';
  static readonly CHAT: string = 'https://chat-go.jwzhd.com';
  static readonly CDN_REFERER: string = 'http://myapp.jwznb.com';
  static readonly FILE_REFERER: string = 'http://myapp.jwznb.com/';

  static uploadUrl(region: string): string {
    return region === 'video' ? 'https://upload-cn-east-2.qiniup.com/' : 'https://upload-z2.qiniup.com/';
  }

  static messageImageUrl(value: string): string {
    const url = value.trim();
    if (/^https?:\/\/chat-img[123]?\.jwznb\.com\/[^\s\\]+$/i.test(url)) {
      return url.replace(/^http:/i, 'https:');
    }
    if (/^https:\/\/chat-video[123]?\.jwznb\.com\/[^?\s\\]+\?vframe\/jpg\/offset\/0\/w\/360$/i.test(url)) {
      return url;
    }
    // Some messages only include an object key (image_name).
    if (!url || /[:\\\s]/.test(url) || url.startsWith('//') || url.split('/').includes('..')) {
      return '';
    }
    return 'https://chat-img.jwznb.com/' + url.replace(/^\//, '');
  }

  static messageVideoUrl(value: string): string {
    const url = value.trim();
    if (/^https?:\/\/chat-video[123]?\.jwznb\.com\/[^\s\\]+$/i.test(url)) {
      return url.replace(/^http:/i, 'https:');
    }
    if (!url || /[:\\\s]/.test(url) || url.startsWith('//') || url.split('/').includes('..')) {
      return '';
    }
    return 'https://chat-video1.jwznb.com/' + url.replace(/^\//, '');
  }
  static fileUrl(value: string): string {
    const url = value.trim();
    if (/^https?:\/\/chat-file\.jwznb\.com\/[^\s\\]+$/i.test(url)) {
      return url.replace(/^http:/i, 'https:');
    }
    // File messages normally carry an object key (fileUrl). Keep it inside the official file host.
    if (!url || /[:\\\s]/.test(url) || url.startsWith('//') || url.split('/').includes('..')) {
      return '';
    }
    return 'https://chat-file.jwznb.com/' + url.replace(/^\//, '');
  }

  static cdnUrl(url: string): string {
    if (!/^https?:\/\/[^/?#@\s]+\/[^\s]+$/i.test(url)) {
      throw new ApiError(ApiErrorKind.Encode, '图片地址无效');
    }
    return url;
  }
}
