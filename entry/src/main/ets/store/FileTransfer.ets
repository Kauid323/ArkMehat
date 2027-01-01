import type { common } from '@kit.AbilityKit';
import type { BusinessError } from '@kit.BasicServicesKit';
import { preferences } from '@kit.ArkData';
import { filePreview } from '@kit.PreviewKit';
import { fileIo as fs, fileUri, picker } from '@kit.CoreFileKit';
import { http } from '@kit.NetworkKit';
import type { ChatMessage } from 'yhclient';
import { HostConfig } from 'yhclient';

export enum FileDownloadStatus {
  Idle, Downloading, Paused, Completed, Failed
}

export enum FileKind {
  Pdf, Doc, Sheet, Slide, Archive, Image, Video, Audio, Code, App, Text, Generic
}

export interface FileInfo {
  key: string;
  name: string;
  url: string;
  size: number;
  ext: string;
  kind: FileKind;
}

const PDF_EXT: string[] = ['pdf'];
const DOC_EXT: string[] = ['doc', 'docx', 'rtf', 'odt', 'pages', 'wps'];
const SHEET_EXT: string[] = ['xls', 'xlsx', 'csv', 'ods', 'numbers', 'et'];
const SLIDE_EXT: string[] = ['ppt', 'pptx', 'odp', 'key', 'dps'];
const ARCHIVE_EXT: string[] = ['zip', 'rar', '7z', 'tar', 'gz', 'bz2', 'xz', 'iso'];
const IMAGE_EXT: string[] = ['png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp', 'heic', 'heif', 'svg', 'tif', 'tiff'];
const VIDEO_EXT: string[] = ['mp4', 'mov', 'mkv', 'avi', 'webm', 'flv', 'wmv', 'm4v', '3gp', 'ts'];
const AUDIO_EXT: string[] = ['mp3', 'wav', 'flac', 'aac', 'm4a', 'ogg', 'opus', 'wma', 'amr'];
const CODE_EXT: string[] = ['html', 'htm', 'css', 'js', 'mjs', 'cjs', 'ts', 'tsx', 'jsx', 'ets', 'java', 'kt', 'py',
  'go', 'rs', 'c', 'h', 'cpp', 'hpp', 'cc', 'cs', 'swift', 'dart', 'sh', 'bat', 'ps1', 'sql', 'json', 'xml', 'yaml', 'yml'];
const APP_EXT: string[] = ['apk', 'hap', 'app', 'exe', 'msi', 'dmg', 'deb', 'rpm', 'ipa'];
const TEXT_EXT: string[] = ['txt', 'md', 'log', 'ini', 'conf', 'toml', 'properties'];

function extensionOf(name: string): string {
  const clean = name.trim().toLowerCase();
  const slash = Math.max(clean.lastIndexOf('/'), clean.lastIndexOf('\\'));
  const base = slash >= 0 ? clean.slice(slash + 1) : clean;
  const dot = base.lastIndexOf('.');
  return dot > 0 && dot < base.length - 1 ? base.slice(dot + 1) : '';
}

function kindOf(ext: string): FileKind {
  if (PDF_EXT.includes(ext)) {
    return FileKind.Pdf;
  }
  if (DOC_EXT.includes(ext)) {
    return FileKind.Doc;
  }
  if (SHEET_EXT.includes(ext)) {
    return FileKind.Sheet;
  }
  if (SLIDE_EXT.includes(ext)) {
    return FileKind.Slide;
  }
  if (ARCHIVE_EXT.includes(ext)) {
    return FileKind.Archive;
  }
  if (IMAGE_EXT.includes(ext)) {
    return FileKind.Image;
  }
  if (VIDEO_EXT.includes(ext)) {
    return FileKind.Video;
  }
  if (AUDIO_EXT.includes(ext)) {
    return FileKind.Audio;
  }
  if (CODE_EXT.includes(ext)) {
    return FileKind.Code;
  }
  if (APP_EXT.includes(ext)) {
    return FileKind.App;
  }
  if (TEXT_EXT.includes(ext)) {
    return FileKind.Text;
  }
  return FileKind.Generic;
}

export function fileKindLabel(kind: FileKind, ext: string): string {
  switch (kind) {
    case FileKind.Pdf: return 'PDF';
    case FileKind.Doc: return 'DOC';
    case FileKind.Sheet: return 'XLS';
    case FileKind.Slide: return 'PPT';
    case FileKind.Archive: return 'ZIP';
    case FileKind.Image: return 'IMG';
    case FileKind.Video: return 'VID';
    case FileKind.Audio: return 'AUD';
    case FileKind.Code: return 'CODE';
    case FileKind.App: return 'APP';
    case FileKind.Text: return 'TXT';
    default: return ext ? ext.slice(0, 4).toUpperCase() : 'FILE';
  }
}

export function fileKindColor(kind: FileKind): string {
  switch (kind) {
    case FileKind.Pdf: return '#C6263D';
    case FileKind.Doc: return '#305BCC';
    case FileKind.Sheet: return '#087C68';
    case FileKind.Slide: return '#B45309';
    case FileKind.Archive: return '#734ACA';
    case FileKind.Image: return '#2967CC';
    case FileKind.Video: return '#6D4AC7';
    case FileKind.Audio: return '#0E7490';
    case FileKind.Code: return '#334155';
    case FileKind.App: return '#4B5563';
    case FileKind.Text: return '#64748B';
    default: return '#A95B0C';
  }
}

export function formatFileSize(size: number): string {
  if (!(size > 0) || !Number.isFinite(size)) {
    return '';
  }
  if (size < 1024) {
    return size + ' B';
  }
  const units: string[] = ['KB', 'MB', 'GB', 'TB'];
  let value = size / 1024;
  let unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  const digits = value >= 100 ? 0 : value >= 10 ? 1 : 2;
  return value.toFixed(digits).replace(/\.0+$/, '').replace(/(\.\d*[1-9])0+$/, '$1') + ' ' + units[unit];
}

function safeDecode(value: string): string {
  try {
    return decodeURIComponent(value);
  } catch (_) {
    return value;
  }
}

export function parseFileInfo(item: ChatMessage): FileInfo | undefined {
  const content = item.content;
  let name = (content?.fileName ?? '').trim();
  const rawUrl = (content?.fileUrl ?? '').trim();
  let size = content?.fileSize ?? 0;
  if (!Number.isFinite(size) || size < 0) {
    size = 0;
  }
  if (!name && item.contentType === 4) {
    const text = item.text.trim();
    if (text.startsWith('[文件]')) {
      name = text.slice(4).trim();
    }
  }
  const isFile = item.contentType === 4 || (!!content?.fileName && !!content?.fileUrl);
  if (!isFile) {
    return undefined;
  }
  if (!name && rawUrl) {
    const path = rawUrl.split('?')[0].split('#')[0];
    const part = path.split('/').filter(part => part.length > 0).pop() ?? '';
    name = part ? safeDecode(part) : '文件';
  }
  if (!name) {
    name = '文件';
  }
  const url = rawUrl ? HostConfig.fileUrl(rawUrl) : '';
  const ext = extensionOf(name);
  const kind = kindOf(ext);
  return {
    key: url || ('file:' + item.msgId + ':' + name + ':' + size),
    name: name, url: url, size: size, ext: ext, kind: kind
  };
}

@ObservedV2
export class FileTransferTask {
  readonly key: string;
  readonly url: string;
  readonly name: string;
  readonly sizeHint: number;
  readonly msgIds: Set<string> = new Set();
  @Trace status: FileDownloadStatus = FileDownloadStatus.Idle;
  @Trace downloaded: number = 0;
  @Trace total: number = 0;
  @Trace percent: number = 0;
  @Trace error: string = '';
  @Trace path: string = '';
  @Trace saving: boolean = false;
  readySize: number = 0;
  sandboxPath: string = '';
  restartFromZero: boolean = false;
  readonly reportedIds: Set<string> = new Set();

  constructor(info: FileInfo) {
    this.key = info.key;
    this.url = info.url;
    this.name = info.name;
    this.sizeHint = info.size;
    this.total = info.size;
  }

  updateProgress(downloaded: number, total: number, force: boolean = false): void {
    this.downloaded = downloaded;
    if (total > 0) {
      this.total = total;
    }
    const next = this.total > 0 ? Math.max(0, Math.min(99, Math.floor(downloaded * 100 / this.total))) : 0;
    if (force || next !== this.percent || downloaded === 0) {
      this.percent = next;
    }
  }
}

class DownloadRun {
  readonly key: string;
  readonly req: http.HttpRequest;
  fd: number = -1;
  offset: number = 0;
  paused: boolean = false;
  finished: boolean = false;
  codeKnown: boolean = false;
  dataEnd: boolean = false;
  statusCode: number = 0;

  constructor(key: string, req: http.HttpRequest) {
    this.key = key;
    this.req = req;
  }
}

interface ContentRange {
  start: number;
  end: number;
  total: number;
}

function parseContentRange(value: string): ContentRange | undefined {
  const match = /^bytes\s+(\d+)-(\d+)\/(\d+|\*)$/i.exec(value.trim());
  if (!match) {
    return undefined;
  }
  const start = parseInt(match[1], 10);
  const end = parseInt(match[2], 10);
  const total = match[3] === '*' ? 0 : parseInt(match[3], 10);
  if (!Number.isFinite(start) || !Number.isFinite(end)) {
    return undefined;
  }
  return { start: start, end: end, total: Number.isFinite(total) ? total : 0 };
}

function headerValue(header: Object, name: string): string {
  try {
    const record = header as Record<string, Object>;
    const keys = Object.keys(record);
    for (const key of keys) {
      if (key.toLowerCase() === name) {
        const value = record[key];
        if (typeof value === 'string') {
          return value;
        }
        if (value !== undefined && value !== null) {
          return String(value);
        }
      }
    }
  } catch (_) {
    // Ignore malformed headers.
  }
  return '';
}

function hashText(value: string): string {
  let hash = 2166136261;
  for (let i = 0; i < value.length; i++) {
    hash ^= value.charCodeAt(i);
    hash = Math.imul(hash, 16777619);
  }
  return (hash >>> 0).toString(16).padStart(8, '0');
}

export class FileTransferManager {
  private readonly tasks: Map<string, FileTransferTask> = new Map();
  private readonly runs: Map<string, DownloadRun> = new Map();
  private root: string = '';
  private reporter?: (msgId: string, downloadPath: string) => Promise<void>;

  private directory: string = '';
  private settings?: preferences.Preferences;

  init(context: common.UIAbilityContext): void {
    this.root = context.filesDir + '/downloads';
    try {
      this.settings = preferences.getPreferencesSync(context, { name: 'download_location' });
      this.directory = this.settings.getSync('directory', '') as string;
    } catch (_) {
      this.directory = '';
    }
  }

  private async authorize(context: common.UIAbilityContext): Promise<boolean> {
    if (this.directory) {
      try {
        if (await fs.access(this.directory)) {
          return true;
        }
      } catch (_) {
        // The directory may have been removed or its grant revoked.
      }
    }
    const options = new picker.DocumentSaveOptions();
    options.pickerMode = picker.DocumentPickerMode.DOWNLOAD;
    const results = await new picker.DocumentViewPicker(context).save(options);
    if (!results.length) {
      return false;
    }
    this.directory = new fileUri.FileUri(results[0]).path.replace(/\/+$/, '');
    if (!this.directory) {
      return false;
    }
    try {
      this.settings?.putSync('directory', this.directory);
      await this.settings?.flush();
    } catch (_) {
      // The current selection is still usable.
    }
    return true;
  }

  private restoredPath(info: FileInfo, record: string): string {
    const local = this.targetPath(info.url, info.name);
    if (record === local) {
      return local;
    }
    // A synced receipt must never grant access to arbitrary local paths.
    if (!this.directory || !record.startsWith(this.directory + '/')) {
      return '';
    }
    const name = record.slice(this.directory.length + 1);
    return name && name !== '.' && name !== '..' && !name.includes('/') && !name.includes('\\') ? record : '';
  }

  setReporter(reporter?: (msgId: string, downloadPath: string) => Promise<void>): void {
    this.reporter = reporter;
  }

  task(info: FileInfo, msgId: string, recordPath: string = ''): FileTransferTask {
    let task = this.tasks.get(info.key);
    if (!task) {
      task = new FileTransferTask(info);
      recordPath = this.restoredPath(info, recordPath);
      const existing = recordPath ? this.fileSize(recordPath) : 0;
      if (existing > 0) {
        task.status = FileDownloadStatus.Completed;
        task.path = recordPath;
        task.sandboxPath = this.targetPath(info.url, info.name);
        task.readySize = recordPath === task.sandboxPath ? existing : 0;
        task.downloaded = existing;
        task.total = Math.max(info.size, existing);
        task.percent = 100;
      }
      this.tasks.set(info.key, task);
    }
    if (msgId) {
      task.msgIds.add(msgId);
    }
    return task;
  }

  async toggle(task: FileTransferTask, context: common.UIAbilityContext): Promise<void> {
    if (task.saving || this.tasks.get(task.key) !== task) {
      return;
    }
    if (task.status === FileDownloadStatus.Downloading) {
      this.pause(task);
      return;
    }
    if (task.status === FileDownloadStatus.Completed && this.fileSize(task.path) > 0 && task.path !== task.sandboxPath) {
      try {
        const uri = fileUri.getUriFromPath(task.path);
        await filePreview.openPreview(context, { title: task.name, uri: uri, mimeType: '' });
      } catch (_) {
        task.error = '无法预览，请在文件管理中打开';
      }
      return;
    }
    task.saving = true;
    task.error = '';
    try {
      if (!await this.authorize(context) || this.tasks.get(task.key) !== task) {
        return;
      }
    } catch (_) {
      task.error = '无法访问下载目录，请重试';
      return;
    } finally {
      task.saving = false;
    }
    if (task.status === FileDownloadStatus.Completed) {
      task.reportedIds.clear();
      task.status = FileDownloadStatus.Idle;
      task.path = '';
    }
    if (task.readySize > 0 && this.fileSize(task.sandboxPath) === task.readySize) {
      await this.finish(task, task.readySize);
    } else {
      task.readySize = 0;
      this.start(task);
    }
  }

  private start(task: FileTransferTask): void {
    if (task.status === FileDownloadStatus.Downloading || this.runs.has(task.key)) {
      return;
    }
    if (!task.url) {
      task.status = FileDownloadStatus.Failed;
      task.error = '文件地址无效';
      return;
    }
    if (!this.root) {
      task.status = FileDownloadStatus.Failed;
      task.error = '存储暂不可用';
      return;
    }
    try {
      if (!fs.accessSync(this.root)) {
        fs.mkdirSync(this.root, true);
      }
    } catch (_) {
      task.status = FileDownloadStatus.Failed;
      task.error = '无法创建下载目录';
      return;
    }
    if (!task.sandboxPath) {
      task.sandboxPath = this.targetPath(task.url, task.name);
    }
    const existing = task.restartFromZero ? 0 : this.fileSize(task.sandboxPath);
    task.restartFromZero = false;
    if (task.sizeHint > 0 && existing >= task.sizeHint) {
      this.finish(task, existing);
      return;
    }
    let fd = -1;
    try {
      const mode = existing > 0 ? (fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE) :
        (fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
      fd = fs.openSync(task.sandboxPath, mode).fd;
    } catch (_) {
      task.status = FileDownloadStatus.Failed;
      task.error = '无法写入本地文件';
      return;
    }
    const req = http.createHttp();
    const run = new DownloadRun(task.key, req);
    run.fd = fd;
    run.offset = existing;
    this.runs.set(task.key, run);
    task.error = '';
    task.path = '';
    task.status = FileDownloadStatus.Downloading;
    task.updateProgress(existing, task.total > 0 ? task.total : task.sizeHint, true);
    task.percent = Math.max(0, Math.min(99, task.percent));
    this.subscribe(task, run);
    const headers: Record<string, string> = {
      'Referer': HostConfig.FILE_REFERER,
      'Accept': '*/*'
    };
    if (existing > 0) {
      headers['Range'] = 'bytes=' + existing + '-';
    }
    const options: http.HttpRequestOptions = {
      method: http.RequestMethod.GET,
      header: headers,
      connectTimeout: 30000,
      readTimeout: 120000,
      usingCache: false
    };
    req.requestInStream(task.url, options).then((code: number) => {
      if (run.paused || run.finished || this.runs.get(task.key) !== run) {
        return;
      }
      run.statusCode = code;
      run.codeKnown = true;
      if (code === 416) {
        if (run.offset > 0) {
          // The local partial file no longer matches the remote file. Start over once.
          run.finished = true;
          this.runs.delete(task.key);
          this.cleanup(run, true);
          try {
            fs.truncateSync(task.sandboxPath, 0);
          } catch (_) {
            // Opening with TRUNC also resets the file when truncation is unavailable.
          }
          task.status = FileDownloadStatus.Idle;
          task.downloaded = 0;
          task.percent = 0;
          task.error = '';
          task.restartFromZero = true;
          this.start(task);
          return;
        }
        this.fail(run, '下载失败（416）');
        return;
      }
      if (code !== 200 && code !== 206) {
        this.fail(run, code === 403 ? '没有下载权限' : code === 404 ? '文件不存在' : '下载失败（' + code + '）');
        return;
      }
      this.tryComplete(task, run);
    }).catch(() => {
      if (run.paused || run.finished || this.runs.get(task.key) !== run) {
        return;
      }
      this.fail(run, '网络连接失败，请重试');
    });
  }

  private subscribe(task: FileTransferTask, run: DownloadRun): void {
    run.req.on('headersReceive', (header: Object) => {
      if (run.paused || run.finished) {
        return;
      }
      let rangeValue = '';
      let length = 0;
      try {
        rangeValue = headerValue(header, 'content-range');
        const lengthValue = headerValue(header, 'content-length');
        length = /^\d+$/.test(lengthValue.trim()) ? parseInt(lengthValue, 10) : 0;
      } catch (_) {
        // Headers are only used to improve resume and total-size accuracy.
      }
      if (run.offset > 0) {
        const range = rangeValue ? parseContentRange(rangeValue) : undefined;
        if (range && range.start === run.offset) {
          if (range.total > 0) {
            task.updateProgress(task.downloaded, range.total, false);
          }
        } else if (range) {
          try {
            fs.truncateSync(run.fd, 0);
          } catch (_) {
            this.fail(run, '无法写入本地文件');
            return;
          }
          task.updateProgress(0, task.sizeHint, true);
          this.fail(run, '文件已变化，请重试');
          return;
        } else {
          // The server ignored Range (usually HTTP 200), so rewrite from the beginning.
          try {
            fs.truncateSync(run.fd, 0);
          } catch (_) {
            this.fail(run, '无法写入本地文件');
            return;
          }
          run.offset = 0;
          task.updateProgress(0, Math.max(length, task.sizeHint), true);
        }
      }
      if (run.offset === 0 && length > 0) {
        task.updateProgress(task.downloaded, length, false);
      }
    });
    run.req.on('dataReceive', (data: ArrayBuffer) => {
      if (run.paused || run.finished || this.runs.get(task.key) !== run) {
        return;
      }
      if (!data || data.byteLength <= 0) {
        return;
      }
      try {
        let written = 0;
        while (written < data.byteLength) {
          const part = written === 0 ? data : data.slice(written);
          const count = fs.writeSync(run.fd, part, { offset: run.offset + written });
          if (count <= 0) {
            throw new Error('write failed');
          }
          written += count;
        }
        run.offset += written;
        task.updateProgress(run.offset, task.total, false);
      } catch (_) {
        this.fail(run, '写入文件失败');
      }
    });
    run.req.on('dataEnd', () => {
      if (run.paused || run.finished || this.runs.get(task.key) !== run) {
        return;
      }
      run.dataEnd = true;
      this.tryComplete(task, run);
    });
  }

  private tryComplete(task: FileTransferTask, run: DownloadRun): void {
    if (run.paused || run.finished || !run.codeKnown || !run.dataEnd) {
      return;
    }
    if (run.statusCode !== 200 && run.statusCode !== 206) {
      this.fail(run, '下载失败（' + run.statusCode + '）');
      return;
    }
    if (task.total > 0 && run.offset < task.total) {
      task.updateProgress(run.offset, task.total, true);
      this.fail(run, '下载不完整，请重试');
      return;
    }
    this.complete(task, run);
  }

  private pause(task: FileTransferTask): void {
    const run = this.runs.get(task.key);
    if (!run) {
      task.status = FileDownloadStatus.Paused;
      return;
    }
    run.paused = true;
    run.finished = true;
    this.runs.delete(task.key);
    task.updateProgress(run.offset, task.total, true);
    task.status = FileDownloadStatus.Paused;
    task.error = '';
    this.cleanup(run, true);
  }

  private fail(run: DownloadRun, message: string): void {
    if (run.finished || run.paused) {
      return;
    }
    run.finished = true;
    if (this.runs.get(run.key) === run) {
      this.runs.delete(run.key);
    }
    this.cleanup(run, true);
    const task = this.tasks.get(run.key);
    if (task) {
      task.status = FileDownloadStatus.Failed;
      task.error = message;
    }
  }

  private complete(task: FileTransferTask, run: DownloadRun): void {
    if (run.finished || run.paused) {
      return;
    }
    run.finished = true;
    if (this.runs.get(run.key) === run) {
      this.runs.delete(run.key);
    }
    this.cleanup(run, true);
    this.finish(task, run.offset);
  }

  private async finish(task: FileTransferTask, size: number): Promise<void> {
    task.saving = true;
    task.readySize = size;
    task.downloaded = size;
    task.total = Math.max(task.total, size);
    task.percent = 100;
    task.error = '';
    try {
      task.path = await this.publish(task);
      task.readySize = 0;
      task.status = FileDownloadStatus.Completed;
      if (this.tasks.get(task.key) === task) {
        this.report(task);
      }
    } catch (_) {
      this.directory = '';
      task.status = FileDownloadStatus.Failed;
      task.error = '文件已缓存，点击重试保存';
    } finally {
      task.saving = false;
    }
  }

  private async publish(task: FileTransferTask): Promise<string> {
    const directory = this.directory;
    if (!directory) {
      throw new Error('缺少下载目录');
    }
    const name = this.cleanName(task.name);
    const dot = name.lastIndexOf('.');
    const stem = dot > 0 ? name.slice(0, dot) : name;
    const suffix = dot > 0 ? name.slice(dot) : '';
    for (let index = 0; index < 10000; index++) {
      const target = directory + '/' + stem + (index ? ' (' + index + ')' : '') + suffix;
      try {
        // Mode 1 never replaces a file, including a concurrent download with the same name.
        await fs.moveFile(task.sandboxPath, target, 1);
        return target;
      } catch (error) {
        const cause = error as BusinessError;
        if (cause.code !== 13900015) {
          throw new Error(cause.message || '无法移动下载文件');
        }
      }
    }
    throw new Error('同名文件过多');
  }

  private cleanup(run: DownloadRun, destroy: boolean): void {
    try {
      run.req.off('headersReceive');
      run.req.off('dataReceive');
      run.req.off('dataEnd');
    } catch (_) {
      // Listeners may already be released after an error.
    }
    if (run.fd >= 0) {
      try {
        fs.closeSync(run.fd);
      } catch (_) {
        // The descriptor may already be closed by a failed write.
      }
      run.fd = -1;
    }
    if (destroy) {
      try {
        run.req.destroy();
      } catch (_) {
        // The request may already be destroyed.
      }
    }
  }

  private async report(task: FileTransferTask): Promise<void> {
    const reporter = this.reporter;
    if (!reporter || task.msgIds.size === 0 || !task.path) {
      return;
    }
    const pending: string[] = [];
    task.msgIds.forEach((id: string) => {
      if (!task.reportedIds.has(id)) {
        pending.push(id);
      }
    });
    for (const id of pending) {
      task.reportedIds.add(id);
      try {
        await reporter(id, task.path);
      } catch (_) {
        // Download completion is independent from the optional read receipt.
      }
    }
  }

  reset(): void {
    this.runs.forEach((run: DownloadRun) => {
      run.paused = true;
      run.finished = true;
      this.cleanup(run, true);
    });
    this.runs.clear();
    this.tasks.clear();
    this.reporter = undefined;
  }

  private cleanName(name: string): string {
    let clean = (name || 'file').replace(/[\\/:*?"<>|\x00-\x1f]/g, '_').trim();
    if (!clean || clean === '.' || clean === '..') {
      clean = 'file';
    }
    return clean;
  }

  private targetPath(url: string, name: string): string {
    const clean = this.cleanName(name);
    const dot = clean.lastIndexOf('.');
    const ext = dot > 0 && dot < clean.length - 1 ? clean.slice(dot + 1).slice(0, 12) : '';
    const stem = (ext ? clean.slice(0, dot) : clean).slice(0, 72) || 'file';
    return this.root + '/' + hashText(url) + '_' + stem + (ext ? '.' + ext : '');
  }

  private fileSize(path: string): number {
    if (!path) {
      return 0;
    }
    try {
      if (!fs.accessSync(path)) {
        return 0;
      }
      return fs.statSync(path).size;
    } catch (_) {
      return 0;
    }
  }
}

export const fileTransfer: FileTransferManager = new FileTransferManager();
