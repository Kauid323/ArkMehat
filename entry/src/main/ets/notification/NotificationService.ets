import { notificationManager } from '@kit.NotificationKit';
import { wantAgent } from '@kit.AbilityKit';
import type { Want, WantAgent } from '@kit.AbilityKit';
import type { common } from '@kit.AbilityKit';
import type { BusinessError } from '@kit.BasicServicesKit';
import type { ChatMessage } from 'yhclient';

const BUNDLE_NAME: string = 'ark.third.yhchat';
const ABILITY_NAME: string = 'EntryAbility';
const GROUP_NAME: string = 'arkmere_messages';
const MAX_SEEN: number = 300;

export interface NotificationTarget {
  chatId: string;
  chatType: number;
  name: string;
  avatarUrl: string;
  msgId: string;
}

export interface NotifyPayload {
  chatId: string;
  chatType: number;
  name: string;
  avatarUrl: string;
  noNotify: boolean;
  selfId: string;
  message: ChatMessage;
}

function hashId(value: string): number {
  let hash = 2166136261;
  for (let i = 0; i < value.length; i++) {
    hash ^= value.charCodeAt(i);
    hash = Math.imul(hash, 16777619);
  }
  return 1000 + ((hash >>> 0) % 1000000000);
}

function appMessageId(dedup: string, sendTime: number): string {
  // Fixed-length ASCII keeps the identifier within the platform byte limit.
  return 'arkmere-' + hashId(dedup) + '-' + hashId(dedup + ':' + sendTime);
}

function normalizeText(value: string, max: number): string {
  const clean = value.replace(/\s+/g, ' ').trim();
  if (clean.length <= max) {
    return clean;
  }
  return clean.slice(0, Math.max(1, max - 1)) + '…';
}

function messageSummary(msg: ChatMessage): string {
  const content = msg.content;
  switch (msg.contentType) {
    case 2:
      return '[图片]';
    case 4: {
      const name = (content?.fileName ?? '').trim() || msg.text.replace(/^\[文件\]\s*/, '').trim();
      return name ? '[文件] ' + name : '[文件]';
    }
    case 5:
      return '[表单]';
    case 6: {
      if (msg.text.trim()) {
        return msg.text;
      }
      const title = (content?.postTitle ?? '').trim();
      return title ? '[文章] ' + title : '[文章]';
    }
    case 7:
      return '[表情]';
    case 10:
      return '[视频]';
    case 11:
      return msg.text.trim() || '[语音]';
    case 12:
      return msg.text.trim() || '[视频通话]';
    case 13:
      return msg.text.trim() || '[语音通话]';
    default:
      if (msg.text && msg.text !== '[暂不支持的消息]') {
        return msg.text;
      }
      if (msg.instructionInfo?.name) {
        return '[' + msg.instructionInfo.name + ']';
      }
      return '[新消息]';
  }
}

class NotificationController {
  private context?: common.UIAbilityContext;
  private foreground: boolean = false;
  private activeChatKey: string = '';
  private token: string = '';
  private uploader?: (token: string) => void;
  private targetListener?: (target: NotificationTarget) => void;
  private pendingTarget?: NotificationTarget;
  private asked: boolean = false;
  private slotAdded: boolean = false;
  private readonly seen: Set<string> = new Set();

  initialize(context: common.UIAbilityContext): void {
    this.context = context;
    if (!this.slotAdded) {
      this.slotAdded = true;
      notificationManager.addSlot(notificationManager.SlotType.SOCIAL_COMMUNICATION)
        .catch((_error: BusinessError) => {
          // A channel is also created automatically on first publish.
        });
    }
  }

  requestPermission(context: common.UIAbilityContext): void {
    if (this.asked) {
      return;
    }
    this.asked = true;
    setTimeout(() => {
      notificationManager.isNotificationEnabled().then((enabled: boolean) => {
        if (enabled) {
          this.emitToken();
          return;
        }
        notificationManager.requestEnableNotification(context).then(() => {
          this.emitToken();
        }).catch((_error: BusinessError) => {
          // The user can enable notifications later in system settings.
        });
      }).catch((_error: BusinessError) => {
        // Treat notification availability as optional.
      });
    }, 600);
  }

  setForeground(value: boolean): void {
    this.foreground = value;
    if (value) {
      if (this.activeChatKey) {
        this.cancelKey(this.activeChatKey);
      }
      this.emitToken();
    }
  }

  setActiveChat(chatType: number, chatId: string): void {
    this.activeChatKey = chatType + ':' + chatId;
    this.cancelConversation(chatType, chatId);
  }

  clearActiveChat(chatType: number, chatId: string): void {
    if (this.activeChatKey === chatType + ':' + chatId) {
      this.activeChatKey = '';
    }
  }

  clearActive(): void {
    this.activeChatKey = '';
  }

  async isEnabled(): Promise<boolean> {
    try {
      return await notificationManager.isNotificationEnabled();
    } catch (_error) {
      return false;
    }
  }

  setPushToken(token: string): void {
    if (!token || token === this.token) {
      return;
    }
    this.token = token;
    this.emitToken();
  }

  bindUploader(uploader?: (token: string) => void): void {
    this.uploader = uploader;
    if (uploader && this.token) {
      this.emitToken();
    }
  }

  private emitToken(): void {
    if (!this.token || !this.uploader) {
      return;
    }
    try {
      this.uploader(this.token);
    } catch (_error) {
      // Push registration is optional and must never block messaging.
    }
  }

  handleWant(want?: Want): void {
    if (!want?.parameters) {
      return;
    }
    const params = want.parameters as Record<string, Object>;
    const chatId = this.paramString(params, 'ark_chatId');
    if (!chatId) {
      return;
    }
    const rawType = this.paramNumber(params, 'ark_chatType');
    const chatType = rawType === 1 || rawType === 2 || rawType === 3 ? rawType : 1;
    const name = this.paramString(params, 'ark_chatName') || chatId;
    const avatarUrl = this.paramString(params, 'ark_chatAvatar');
    const msgId = this.paramString(params, 'ark_msgId');
    const target: NotificationTarget = {
      chatId: chatId, chatType: chatType, name: name, avatarUrl: avatarUrl, msgId: msgId
    };
    this.cancelConversation(chatType, chatId);
    if (this.targetListener) {
      this.targetListener(target);
    } else {
      this.pendingTarget = target;
    }
  }

  setTargetListener(listener?: (target: NotificationTarget) => void): void {
    this.targetListener = listener;
    if (listener && this.pendingTarget) {
      const target = this.pendingTarget;
      this.pendingTarget = undefined;
      listener(target);
    }
  }

  private paramString(params: Record<string, Object>, key: string): string {
    const value = params[key];
    if (typeof value === 'string') {
      return value;
    }
    if (typeof value === 'number') {
      return value.toString();
    }
    return '';
  }

  private paramNumber(params: Record<string, Object>, key: string): number {
    const value = params[key];
    if (typeof value === 'number') {
      return value;
    }
    if (typeof value === 'string') {
      const parsed = parseInt(value, 10);
      return Number.isFinite(parsed) ? parsed : 0;
    }
    return 0;
  }

  conversationId(chatType: number, chatId: string): number {
    return hashId('arkmere:' + chatType + ':' + chatId);
  }

  cancelConversation(chatType: number, chatId: string): void {
    this.cancelId(this.conversationId(chatType, chatId));
  }

  private cancelKey(key: string): void {
    this.cancelId(hashId('arkmere:' + key));
  }

  private cancelId(id: number): void {
    notificationManager.cancel(id).catch((_error: BusinessError) => {
      // Nothing to cancel.
    });
  }

  cancelAll(): void {
    notificationManager.cancelAll().catch((_error: BusinessError) => {
      // Nothing to cancel.
    });
  }

  async notify(payload: NotifyPayload): Promise<void> {
    const msg = payload.message;
    if (!this.context || payload.noNotify || !msg || msg.recalled || msg.position === 'center' ||
      msg.contentType === 9) {
      return;
    }
    if (payload.selfId && msg.senderId === payload.selfId && msg.senderType !== 3) {
      return;
    }
    const key = payload.chatType + ':' + payload.chatId;
    if (this.foreground && this.activeChatKey === key) {
      return;
    }
    const dedup = msg.msgId ? 'm:' + msg.msgId : key + ':' + msg.sendTime + ':' + msg.senderId + ':' + msg.text;
    if (this.seen.has(dedup)) {
      return;
    }
    this.remember(dedup);
    let enabled = false;
    try {
      enabled = await notificationManager.isNotificationEnabled();
    } catch (_error) {
      return;
    }
    if (!enabled || (this.foreground && this.activeChatKey === key)) {
      return;
    }
    const title = normalizeText(payload.name || (payload.chatType === 2 ? '群聊' : msg.nickname || payload.chatId), 60) ||
      '新消息';
    const summary = normalizeText(messageSummary(msg), 240) || '新消息';
    const text = payload.chatType === 2 ?
      normalizeText((msg.nickname || msg.senderId || '群成员') + ': ' + summary, 240) : summary;
    const id = this.conversationId(payload.chatType, payload.chatId);
    let agent: WantAgent | undefined = undefined;
    try {
      const want: Want = {
        bundleName: BUNDLE_NAME,
        abilityName: ABILITY_NAME,
        parameters: {
          'ark_chatId': payload.chatId,
          'ark_chatType': payload.chatType,
          'ark_chatName': payload.name,
          'ark_chatAvatar': payload.avatarUrl,
          'ark_msgId': msg.msgId || ''
        }
      };
      agent = await wantAgent.getWantAgent({
        wants: [want],
        actionType: wantAgent.OperationType.START_ABILITY,
        requestCode: id,
        actionFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
      });
    } catch (_error) {
      agent = undefined;
    }
    if (this.foreground && this.activeChatKey === key) {
      return;
    }
    const request: notificationManager.NotificationRequest = {
      id: id,
      notificationSlotType: notificationManager.SlotType.SOCIAL_COMMUNICATION,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: { title: title, text: text }
      },
      tapDismissed: true,
      groupName: GROUP_NAME,
      appMessageId: appMessageId(dedup, msg.sendTime)
    };
    if (agent) {
      request.wantAgent = agent;
    }
    try {
      await notificationManager.publish(request);
      if (this.foreground && this.activeChatKey === key) {
        this.cancelId(id);
      }
    } catch (_error) {
      // Permission may have been revoked; keep messaging unaffected.
    }
  }

  private remember(key: string): void {
    this.seen.add(key);
    if (this.seen.size > MAX_SEEN) {
      for (const old of this.seen) {
        this.seen.delete(old);
        break;
      }
    }
  }
}

export const notifications: NotificationController = new NotificationController();
