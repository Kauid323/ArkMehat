import { ProtoReader } from '../ProtoReader';
import { ProtoWriter } from '../ProtoWriter';

export interface MessageContent {
  text?: string;
  buttons?: string;
  imageUrl?: string;
  fileName?: string;
  fileUrl?: string;
  at?: string[];
  formJson?: string;
  parent?: string;
  imageName?: string;
  postId?: string;
  postTitle?: string;
  postContent?: string;
  postContentType?: string;
  postImageUrl?: string[];
  expressionId?: string;
  parentImgUrl?: string;
  parentImgName?: string;
  fileSize?: number;
  videoUrl?: string;
  videoDuration?: number;
  audioUrl?: string;
  audioDuration?: number;
  parentVideoUrl?: string;
  parentVideoDuration?: number;
  stickerId?: number;
  stickerPackId?: number;
  liveJoinToken?: string;
  liveInviteUserIds?: string[];
  liveType?: string;
  liveDuration?: number;
  liveStatus?: number;
  liveStatusText?: string;
  imageWidth?: number;
  imageHeight?: number;
  menu?: string;
  llmParams?: string;
  tip?: string;
}

export function writeContent(writer: ProtoWriter, content: MessageContent): void {
  if (content.text !== undefined) {
    writer.writeString(1, content.text);
  }
  if (content.buttons !== undefined) {
    writer.writeString(2, content.buttons);
  }
  if (content.imageUrl !== undefined) {
    writer.writeString(3, content.imageUrl);
  }
  if (content.fileName !== undefined) {
    writer.writeString(4, content.fileName);
  }
  if (content.fileUrl !== undefined) {
    writer.writeString(5, content.fileUrl);
  }
  for (const item of content.at ?? []) {
    writer.writeString(6, item);
  }
  if (content.formJson !== undefined) {
    writer.writeString(7, content.formJson);
  }
  if (content.parent !== undefined) {
    writer.writeString(8, content.parent);
  }
  if (content.imageName !== undefined) {
    writer.writeString(9, content.imageName);
  }
  if (content.postId !== undefined) {
    writer.writeString(10, content.postId);
  }
  if (content.postTitle !== undefined) {
    writer.writeString(11, content.postTitle);
  }
  if (content.postContent !== undefined) {
    writer.writeString(12, content.postContent);
  }
  if (content.postContentType !== undefined) {
    writer.writeString(13, content.postContentType);
  }
  for (const item of content.postImageUrl ?? []) {
    writer.writeString(14, item);
  }
  if (content.expressionId !== undefined) {
    writer.writeString(15, content.expressionId);
  }
  if (content.parentImgUrl !== undefined) {
    writer.writeString(16, content.parentImgUrl);
  }
  if (content.parentImgName !== undefined) {
    writer.writeString(17, content.parentImgName);
  }
  if (content.fileSize !== undefined) {
    writer.writeInt64(18, content.fileSize);
  }
  if (content.videoUrl !== undefined) {
    writer.writeString(19, content.videoUrl);
  }
  if (content.videoDuration !== undefined) {
    writer.writeInt64(20, content.videoDuration);
  }
  if (content.audioUrl !== undefined) {
    writer.writeString(21, content.audioUrl);
  }
  if (content.audioDuration !== undefined) {
    writer.writeInt64(22, content.audioDuration);
  }
  if (content.parentVideoUrl !== undefined) {
    writer.writeString(23, content.parentVideoUrl);
  }
  if (content.parentVideoDuration !== undefined) {
    writer.writeInt64(24, content.parentVideoDuration);
  }
  if (content.stickerId !== undefined) {
    writer.writeInt64(25, content.stickerId);
  }
  if (content.stickerPackId !== undefined) {
    writer.writeInt64(26, content.stickerPackId);
  }
  if (content.liveJoinToken !== undefined) {
    writer.writeString(27, content.liveJoinToken);
  }
  for (const item of content.liveInviteUserIds ?? []) {
    writer.writeString(28, item);
  }
  if (content.liveType !== undefined) {
    writer.writeString(29, content.liveType);
  }
  if (content.liveDuration !== undefined) {
    writer.writeInt64(30, content.liveDuration);
  }
  if (content.liveStatus !== undefined) {
    writer.writeInt64(31, content.liveStatus);
  }
  if (content.liveStatusText !== undefined) {
    writer.writeString(32, content.liveStatusText);
  }
  if (content.imageWidth !== undefined) {
    writer.writeInt64(33, content.imageWidth);
  }
  if (content.imageHeight !== undefined) {
    writer.writeInt64(34, content.imageHeight);
  }
  if (content.menu !== undefined) {
    writer.writeString(35, content.menu);
  }
  if (content.llmParams !== undefined) {
    writer.writeString(36, content.llmParams);
  }
  if (content.tip !== undefined) {
    writer.writeString(37, content.tip);
  }
}

export function readContent(reader: ProtoReader): MessageContent {
  const content: MessageContent = {};
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      content.text = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      content.buttons = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      content.imageUrl = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      content.fileName = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 2) {
      content.fileUrl = reader.readString();
    } else if (tag.fieldNumber === 6 && tag.wireType === 2) {
      if (!content.at) {
        content.at = [];
      }
      content.at.push(reader.readString());
    } else if (tag.fieldNumber === 7 && tag.wireType === 2) {
      content.formJson = reader.readString();
    } else if (tag.fieldNumber === 8 && tag.wireType === 2) {
      content.parent = reader.readString();
    } else if (tag.fieldNumber === 9 && tag.wireType === 2) {
      content.imageName = reader.readString();
    } else if (tag.fieldNumber === 10 && tag.wireType === 2) {
      content.postId = reader.readString();
    } else if (tag.fieldNumber === 11 && tag.wireType === 2) {
      content.postTitle = reader.readString();
    } else if (tag.fieldNumber === 12 && tag.wireType === 2) {
      content.postContent = reader.readString();
    } else if (tag.fieldNumber === 13 && tag.wireType === 2) {
      content.postContentType = reader.readString();
    } else if (tag.fieldNumber === 14 && tag.wireType === 2) {
      if (!content.postImageUrl) {
        content.postImageUrl = [];
      }
      content.postImageUrl.push(reader.readString());
    } else if (tag.fieldNumber === 15 && tag.wireType === 2) {
      content.expressionId = reader.readString();
    } else if (tag.fieldNumber === 16 && tag.wireType === 2) {
      content.parentImgUrl = reader.readString();
    } else if (tag.fieldNumber === 17 && tag.wireType === 2) {
      content.parentImgName = reader.readString();
    } else if (tag.fieldNumber === 18 && tag.wireType === 0) {
      content.fileSize = reader.readInt64();
    } else if (tag.fieldNumber === 19 && tag.wireType === 2) {
      content.videoUrl = reader.readString();
    } else if (tag.fieldNumber === 20 && tag.wireType === 0) {
      content.videoDuration = reader.readInt64();
    } else if (tag.fieldNumber === 21 && tag.wireType === 2) {
      content.audioUrl = reader.readString();
    } else if (tag.fieldNumber === 22 && tag.wireType === 0) {
      content.audioDuration = reader.readInt64();
    } else if (tag.fieldNumber === 23 && tag.wireType === 2) {
      content.parentVideoUrl = reader.readString();
    } else if (tag.fieldNumber === 24 && tag.wireType === 0) {
      content.parentVideoDuration = reader.readInt64();
    } else if (tag.fieldNumber === 25 && tag.wireType === 0) {
      content.stickerId = reader.readInt64();
    } else if (tag.fieldNumber === 26 && tag.wireType === 0) {
      content.stickerPackId = reader.readInt64();
    } else if (tag.fieldNumber === 27 && tag.wireType === 2) {
      content.liveJoinToken = reader.readString();
    } else if (tag.fieldNumber === 28 && tag.wireType === 2) {
      if (!content.liveInviteUserIds) {
        content.liveInviteUserIds = [];
      }
      content.liveInviteUserIds.push(reader.readString());
    } else if (tag.fieldNumber === 29 && tag.wireType === 2) {
      content.liveType = reader.readString();
    } else if (tag.fieldNumber === 30 && tag.wireType === 0) {
      content.liveDuration = reader.readInt64();
    } else if (tag.fieldNumber === 31 && tag.wireType === 0) {
      content.liveStatus = reader.readInt64();
    } else if (tag.fieldNumber === 32 && tag.wireType === 2) {
      content.liveStatusText = reader.readString();
    } else if (tag.fieldNumber === 33 && tag.wireType === 0) {
      content.imageWidth = reader.readInt64();
    } else if (tag.fieldNumber === 34 && tag.wireType === 0) {
      content.imageHeight = reader.readInt64();
    } else if (tag.fieldNumber === 35 && tag.wireType === 2) {
      content.menu = reader.readString();
    } else if (tag.fieldNumber === 36 && tag.wireType === 2) {
      content.llmParams = reader.readString();
    } else if (tag.fieldNumber === 37 && tag.wireType === 2) {
      content.tip = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return content;
}
