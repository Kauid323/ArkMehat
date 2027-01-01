import { common } from '@kit.AbilityKit';
import { camera, cameraPicker } from '@kit.CameraKit';
import { fileIo as fs, picker } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { image } from '@kit.ImageKit';
import { util } from '@kit.ArkTS';
import { ApiError, ApiErrorKind, AttachmentType } from 'yhclient';
import type { UploadSource } from 'yhclient';

export enum AttachmentAction {
  Picture, Video, Camera, File
}

export interface Selection {
  uri: string;
  name: string;
  type: AttachmentType;
}

async function choose(context: common.UIAbilityContext, action: AttachmentAction): Promise<string> {
  if (action === AttachmentAction.Camera) {
    const shot = await cameraPicker.pick(context, [cameraPicker.PickerMediaType.PHOTO], {
      cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK
    });
    return shot.resultCode === 0 ? shot.resultUri : '';
  }
  if (action === AttachmentAction.File) {
    const files = await new picker.DocumentViewPicker(context).select({ maxSelectNumber: 1 });
    return files[0] || '';
  }
  const options = new photoAccessHelper.PhotoSelectOptions();
  options.MIMEType = action === AttachmentAction.Video ? photoAccessHelper.PhotoViewMIMETypes.VIDEO_TYPE :
    photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
  options.maxSelectNumber = 1;
  const result = await new photoAccessHelper.PhotoViewPicker().select(options);
  return result.photoUris[0] || '';
}

export async function selectAttachment(context: common.UIAbilityContext, action: AttachmentAction): Promise<Selection | undefined> {
  const uri = await choose(context, action);
  if (!uri) {
    return undefined;
  }
  const type = action === AttachmentAction.File ? AttachmentType.File :
    action === AttachmentAction.Video ? AttachmentType.Video : AttachmentType.Image;
  const file = await fs.open(uri, fs.OpenMode.READ_ONLY);
  try {
    return { uri: uri, name: file.name || '附件', type: type };
  } finally {
    await fs.close(file);
  }
}

export async function prepareAttachment(selection: Selection, path: string): Promise<UploadSource> {
  const file = await fs.open(selection.uri, fs.OpenMode.READ_ONLY);
  try {
    if (selection.type === AttachmentType.Video && (await fs.stat(file.fd)).size > 500 * 1024 * 1024) {
      throw new ApiError(ApiErrorKind.Encode, '请选择不超过 500 MB 的视频');
    }
    // NetworkKit multipart reads a sandbox path, not the temporary picker URI.
    await fs.copyFile(file.fd, path);
  } finally {
    await fs.close(file);
  }
  const size = (await fs.stat(path)).size;
  if (!size) {
    throw new ApiError(ApiErrorKind.Encode, '不能发送空文件');
  }
  if (selection.type === AttachmentType.Video && size > 500 * 1024 * 1024) {
    throw new ApiError(ApiErrorKind.Encode, '请选择不超过 500 MB 的视频');
  }
  const suffix = selection.name.match(/\.([a-zA-Z0-9]{1,16})$/);
  let extension = suffix ? suffix[1].toLowerCase() : '';
  let mime = 'application/octet-stream';
  let width = 0;
  let height = 0;
  if (selection.type === AttachmentType.Image) {
    const source = image.createImageSource(path);
    try {
      const info = await source.getImageInfo();
      width = info.size.width;
      height = info.size.height;
      mime = info.mimeType;
      if (!extension) {
        extension = mime === 'image/jpeg' ? 'jpg' : mime.split('/')[1];
      }
    } finally {
      await source.release();
    }
  } else if (selection.type === AttachmentType.Video) {
    extension = extension || 'mp4';
    mime = extension === 'mov' ? 'video/quicktime' : extension === 'mkv' ? 'video/x-matroska' : 'video/' + extension;
  }
  return { type: selection.type, name: selection.name, path: path, size: size, mime: mime,
    extension: extension, width: width, height: height };
}

export async function withAttachment(selection: Selection, cacheDir: string,
  send: (source: UploadSource) => Promise<void>): Promise<void> {
  const path = cacheDir + '/send-' + util.generateRandomUUID();
  try {
    await send(await prepareAttachment(selection, path));
  } finally {
    try {
      await fs.unlink(path);
    } catch (_) {
      // A cancelled or failed copy may not have created a file.
    }
  }
}
