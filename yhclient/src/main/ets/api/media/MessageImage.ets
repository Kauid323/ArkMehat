import { HostConfig } from '../../network/HostConfig';
import { ApiError, ApiErrorKind } from '../../network/ApiError';
import { CdnImage } from './CdnImage';
import type { ImageRequest, ImageResult } from './CdnImage';

export class MessageImage extends CdnImage {
  execute(request: ImageRequest): Promise<ImageResult> {
    const url = HostConfig.messageImageUrl(request.url);
    if (!url) {
      throw new ApiError(ApiErrorKind.Encode, '消息图片地址无效');
    }
    return super.execute({ url: url });
  }
}
