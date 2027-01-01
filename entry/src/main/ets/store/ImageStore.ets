import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { image } from '@kit.ImageKit';
import { buffer, util } from '@kit.ArkTS';
import { cryptoFramework } from '@kit.CryptoArchitectureKit';
import type { SessionScope } from 'yhclient';

function avatarName(url: string): string {
  const path = url.split(/[?#]/)[0];
  if (!/^https?:\/\/[^/]+\//i.test(path)) {
    return '';
  }
  const name = path.substring(path.lastIndexOf('/') + 1);
  if (!name || name === '.' || name === '..') {
    return '';
  }
  const key = encodeURIComponent(name);
  return key.length <= 220 ? key : '';
}

async function digest(value: string): Promise<string> {
  // The account ID may be an email address. Keep it out of file paths.
  const md = cryptoFramework.createMd('SHA256');
  await md.update({ data: new util.TextEncoder().encodeInto(value) });
  return buffer.from((await md.digest()).data).toString('hex');
}

async function cacheDirectory(root: string, accountId: string): Promise<string> {
  const key = await digest(accountId);
  const dir = `${root}/avatars-${key}`;
  if (!await fs.access(dir)) {
    await fs.mkdir(dir, true);
  }
  return dir;
}

export class ImageStore {
  private session: SessionScope | undefined = undefined;
  private directory: Promise<string> | undefined = undefined;
  private readonly pending: Map<string, Promise<string>> = new Map();

  private readonly avatars: Map<string, image.PixelMap> = new Map();
  private readonly decoding: Map<string, Promise<image.PixelMap | undefined>> = new Map();

  attach(session: SessionScope): void {
    this.avatars.clear();
    this.decoding.clear();
    this.session = session;
    this.directory = undefined;
    this.pending.clear();
  }

  cachedAvatar(url: string): image.PixelMap | undefined {
    return this.session?.isActive() ? this.avatars.get(avatarName(url)) : undefined;
  }

  async avatar(root: string, url: string): Promise<image.PixelMap | undefined> {
    const key = avatarName(url);
    const session = this.session;
    if (!key || !session || !this.current(session)) {
      return undefined;
    }
    const pending = this.decoding.get(key);
    if (pending) {
      return pending;
    }
    const task = this.decodeAvatar(root, url, key, session);
    this.decoding.set(key, task);
    try {
      return await task;
    } finally {
      if (this.decoding.get(key) === task) {
        this.decoding.delete(key);
      }
    }
  }

  private async decodeAvatar(root: string, url: string, key: string,
    session: SessionScope): Promise<image.PixelMap | undefined> {
    const uri = await this.uri(root, url);
    if (!uri || !this.current(session)) {
      return undefined;
    }
    const source = image.createImageSource(new fileUri.FileUri(uri).path);
    try {
      const size = (await source.getImageInfo()).size;
      const side = Math.min(size.width, size.height);
      const photo = await source.createPixelMap({
        desiredRegion: { x: Math.floor((size.width - side) / 2), y: Math.floor((size.height - side) / 2),
          size: { width: side, height: side } },
        cropAndScaleStrategy: image.CropAndScaleStrategy.CROP_FIRST,
        desiredSize: { width: 144, height: 144 }
      });
      if (!this.current(session)) {
        return undefined;
      }
      // Keep at most ~10 MiB. Visible rows can still hold evicted maps.
      if (this.avatars.size >= 128) {
        this.avatars.delete(this.avatars.keys().next().value);
      }
      this.avatars.set(key, photo);
      return photo;
    } finally {
      await source.release();
    }
  }

  async uri(cacheDir: string, url: string, message: boolean = false): Promise<string> {
    const session = this.session;
    const name = message ? 'msg:' + await digest(url) : avatarName(url);
    if (!session || !this.current(session) || !name) {
      return '';
    }
    const existing = this.pending.get(name);
    if (existing) {
      return existing;
    }
    const task = this.load(session, cacheDir, url, name, message);
    this.pending.set(name, task);
    try {
      return await task;
    } finally {
      if (this.pending.get(name) === task) {
        this.pending.delete(name);
      }
    }
  }

  private current(session: SessionScope): boolean {
    return session.isActive() && session.generation() === this.session?.generation();
  }

  private async load(session: SessionScope, root: string, url: string, name: string, message: boolean): Promise<string> {
    if (!this.directory) {
      this.directory = cacheDirectory(root, session.accountId);
    }
    const dir = await this.directory;
    const path = `${dir}/${name}`;
    const uri = fileUri.getUriFromPath(path);
    if (await fs.access(path)) {
      return this.current(session) ? uri : '';
    }
    if (!this.current(session)) {
      return '';
    }
    const result = message ? await session.api.media.messageImage.execute({ url: url }) :
      await session.api.media.avatar.execute({ url: url });
    const data = result.content;
    // Reject error documents and only publish complete images.
    const source = image.createImageSource(data);
    try {
      await source.getImageInfo();
    } finally {
      await source.release();
    }
    if (!this.current(session)) {
      return '';
    }
    const temp = `${dir}/.part-${session.generation()}-${name}`;
    try {
      const file = await fs.open(temp, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY | fs.OpenMode.TRUNC);
      try {
        if (await fs.write(file.fd, data) !== data.byteLength) {
          throw new Error('图片缓存写入不完整');
        }
      } finally {
        await fs.close(file);
      }
      if (!this.current(session)) {
        await fs.unlink(temp);
        return '';
      }
      await fs.rename(temp, path);
    } catch (error) {
      this.directory = undefined;
      if (await fs.access(temp)) {
        await fs.unlink(temp);
      }
      throw new Error('无法写入图片缓存');
    }
    return this.current(session) ? uri : '';
  }
}
