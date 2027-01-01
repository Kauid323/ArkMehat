import { QiniuTokenAudio } from '../v1/misc/QiniuTokenAudio';
import { QiniuTokenGroupDisk } from '../v1/misc/QiniuTokenGroupDisk';
import { hash } from '@kit.CoreFileKit';
import { ApiClient } from '../../network/ApiClient';
import { ApiError, ApiErrorKind } from '../../network/ApiError';
import { HostConfig } from '../../network/HostConfig';
import { AuthPolicy, HttpMethod, RequestTarget } from '../../network/RequestContext';
import type { UploadForm } from '../../network/transport/HttpTransport';
import { decodeUtf8 } from '../../protocol/Utf8';
import { ImageTicket } from '../v1/misc/ImageTicket';
import { VideoTicket } from '../v1/misc/VideoTicket';
import { FileTicket } from '../v1/misc/FileTicket';

export enum AttachmentType {
  Image = 2,
  File = 4,
  Video = 10,
  Audio = 11
}

export interface UploadSource {
  groupDisk?: boolean;
  duration?: number;
  type: AttachmentType;
  name: string;
  path: string;
  size: number;
  mime: string;
  extension: string;
  width: number;
  height: number;
}

export interface SentAttachment {
  duration?: number;
  type: AttachmentType;
  name: string;
  key: string;
  hash: string;
  size: number;
  mime: string;
  extension: string;
  width: number;
  height: number;
  imageUrl: string;
}

interface VideoInfo {
  width: number;
  height: number;
}

interface AvInfo {
  video?: VideoInfo;
}

interface Receipt {
  avinfo?: AvInfo;
  key: string;
  hash: string;
  fsize: number;
}

export class UploadObject {
  private readonly client: ApiClient;

  constructor(client: ApiClient) {
    this.client = client;
  }

  decode(bytes: Uint8Array): Receipt {
    return JSON.parse(decodeUtf8(bytes)) as Receipt;
  }

  async execute(source: UploadSource, onProgress?: (percent: number) => void): Promise<SentAttachment> {
    const video = source.type === AttachmentType.Video;
    const file = source.type === AttachmentType.File;
    if (source.groupDisk && !file) {
      throw new ApiError(ApiErrorKind.Encode, '群文件上传需要文件类型');
    }
    const ticket = source.groupDisk ? new QiniuTokenGroupDisk(this.client) :
      source.type === AttachmentType.Audio ? new QiniuTokenAudio(this.client) :
      video ? new VideoTicket(this.client) : file ? new FileTicket(this.client) : new ImageTicket(this.client);
    const digest = (await hash.hash(source.path, 'md5')).toLowerCase();
    const key = (file ? 'disk/' : '') + digest + '.' + (source.extension || 'dat');
    const token = await ticket.execute();
    const form: UploadForm = { ticket: token, key: key, mime: source.mime, path: source.path, onProgress: onProgress };
    const receipt = await this.client.send<Receipt>(video ? 'video' : 'default', HttpMethod.POST, new Uint8Array(0),
      AuthPolicy.None, 'multipart/form-data', this, RequestTarget.Upload, form);
    if (receipt.key !== key || !receipt.hash || receipt.fsize !== source.size) {
      throw new ApiError(ApiErrorKind.Decode, '上传结果与所选附件不一致');
    }
    return {
      type: source.type, duration: source.duration, name: source.name, size: source.size, mime: source.mime, extension: source.extension,
      key: key, hash: receipt.hash, width: receipt.avinfo?.video?.width || source.width,
      height: receipt.avinfo?.video?.height || source.height,
      imageUrl: source.type === AttachmentType.Image ? HostConfig.messageImageUrl(key) : ''
    };
  }
}
