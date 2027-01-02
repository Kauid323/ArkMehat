import { request } from '@kit.BasicServicesKit';
import { HostConfig } from 'yhclient';
import { common } from '@kit.AbilityKit';
import { uniformTypeDescriptor as utd } from '@kit.ArkData';
import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { image } from '@kit.ImageKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { systemShare } from '@kit.ShareKit';

// Resolve once before a drag: onDragStart must supply the file synchronously.
const preparing: Map<string, Promise<string>> = new Map();

export async function transferableImage(uri: string): Promise<string> {
  const existing = preparing.get(uri);
  if (existing) {
    return existing;
  }
  const task = prepareFile(new fileUri.FileUri(uri).path);
  preparing.set(uri, task);
  try {
    return await task;
  } finally {
    preparing.delete(uri);
  }
}

async function prepareFile(path: string): Promise<string> {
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
  return fileUri.getUriFromPath(named);
}

export async function exportImage(context: common.UIAbilityContext, uri: string, share: boolean,
  current: () => boolean): Promise<boolean> {
  const file = await transferableImage(uri);
  if (!current()) {
    return false;
  }
  const named = new fileUri.FileUri(file).path;
  const extension = named.slice(named.lastIndexOf('.') + 1);
  if (share) {
    const data = new systemShare.SharedData({
      utd: utd.getUniformDataTypeByFilenameExtension('.' + extension, utd.UniformDataType.IMAGE) || utd.UniformDataType.IMAGE,
      uri: file, title: '聊天图片'
    });
    const controller = new systemShare.ShareController(data);
    await controller.show(context, { selectionMode: systemShare.SelectionMode.SINGLE });
    return true;
  }
  return saveToAlbum(context, named, extension, photoAccessHelper.PhotoType.IMAGE, current);
}

export async function exportVideo(context: common.UIAbilityContext, url: string,
  current: () => boolean, share: boolean): Promise<boolean> {
  const extension = url.split('?')[0].match(/\.(mp4|mov|m4v|3gp|webm)$/i)?.[1].toLowerCase() ?? 'mp4';
  const path = context.cacheDir + '/video-' + Date.now() + '.' + extension;
  let shared = false;
  const task = await request.agent.create(context, {
    action: request.agent.Action.DOWNLOAD, mode: request.agent.Mode.FOREGROUND,
    url: url, saveas: path, headers: { 'Referer': HostConfig.CDN_REFERER }
  });
  try {
    await new Promise<void>((resolve, reject) => {
      task.on('completed', () => { resolve(); });
      task.on('failed', () => { reject(new Error('视频下载失败')); });
      task.on('remove', () => { reject(new Error('视频下载已取消')); });
      task.start().catch((error: Error) => { reject(error); });
    });
    if (!current()) { return false; }
    if (share) {
      const data = new systemShare.SharedData({
        utd: utd.getUniformDataTypeByFilenameExtension('.' + extension, utd.UniformDataType.VIDEO) || utd.UniformDataType.VIDEO,
        uri: fileUri.getUriFromPath(path), title: '聊天视频'
      });
      await new systemShare.ShareController(data).show(context, { selectionMode: systemShare.SelectionMode.SINGLE });
      shared = true;
      return true;
    }
    return await saveToAlbum(context, path, extension, photoAccessHelper.PhotoType.VIDEO, current);
  } finally {
    await request.agent.remove(task.tid).catch(() => {});
    if (!shared && await fs.access(path)) { await fs.unlink(path); }
  }
}

async function saveToAlbum(context: common.UIAbilityContext, named: string, extension: string,
  type: photoAccessHelper.PhotoType, current: () => boolean): Promise<boolean> {
  const file = fileUri.getUriFromPath(named);
  const helper = photoAccessHelper.getPhotoAccessHelper(context);
  try {
    const targets = await helper.showAssetsCreationDialog([file], [{
      title: 'ArkMehat_' + Date.now(), fileNameExtension: extension, photoType: type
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
