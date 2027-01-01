import { common } from '@kit.AbilityKit';
import { uniformTypeDescriptor as utd } from '@kit.ArkData';
import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { image } from '@kit.ImageKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { systemShare } from '@kit.ShareKit';

// CDN keys and the local cache entries have no reliable file extension.
export async function exportImage(context: common.UIAbilityContext, uri: string, share: boolean,
  current: () => boolean): Promise<boolean> {
  const path = new fileUri.FileUri(uri).path;
  const source = image.createImageSource(path);
  let mime = '';
  try {
    mime = (await source.getImageInfo()).mimeType;
  } finally {
    await source.release();
  }
  const extension = mime === 'image/jpeg' ? 'jpg' : mime.split('/')[1];
  if (!extension || !/^[a-z0-9]+$/.test(extension)) {
    throw new Error('无法识别图片格式');
  }
  // Keep a named file in the account cache for receivers that read it after the sheet closes.
  const named = path.slice(0, path.lastIndexOf('/') + 1) + 'image-' + path.slice(-32) + '.' + extension;
  if (!await fs.access(named)) {
    const temp = named + '.part';
    try {
      await fs.copyFile(path, temp);
      await fs.rename(temp, named);
    } finally {
      if (await fs.access(temp)) {
        await fs.unlink(temp);
      }
    }
  }
  if (!current()) {
    return false;
  }
  const file = fileUri.getUriFromPath(named);
  if (share) {
    const data = new systemShare.SharedData({
      utd: utd.getUniformDataTypeByMIMEType(mime, utd.UniformDataType.IMAGE) || utd.UniformDataType.IMAGE,
      uri: file, title: '聊天图片'
    });
    const controller = new systemShare.ShareController(data);
    await controller.show(context, { selectionMode: systemShare.SelectionMode.SINGLE });
    return true;
  }
  const helper = photoAccessHelper.getPhotoAccessHelper(context);
  try {
    const targets = await helper.showAssetsCreationDialog([file], [{
      title: 'ArkMehat_' + Date.now(), fileNameExtension: extension, photoType: photoAccessHelper.PhotoType.IMAGE
    }]);
    if (!targets.length || !current()) {
      return false;
    }
    const input = await fs.open(named, fs.OpenMode.READ_ONLY);
    try {
      const output = await fs.open(targets[0], fs.OpenMode.WRITE_ONLY);
      try {
        await fs.copyFile(input.fd, output.fd);
      } finally {
        await fs.close(output);
      }
    } finally {
      await fs.close(input);
    }
    return true;
  } finally {
    await helper.release();
  }
}
