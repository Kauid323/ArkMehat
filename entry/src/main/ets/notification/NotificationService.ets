import { notificationManager } from '@kit.NotificationKit';
import { commonEventManager } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';
import { wantAgent } from '@kit.AbilityKit';
import type { Want, WantAgent } from '@kit.AbilityKit';
import type { common } from '@kit.AbilityKit';
import type { BusinessError } from '@kit.BasicServicesKit';
import type { ChatMessage } from 'yhclient';
import type { image } from '@kit.ImageKit';
import type { ImageStore } from '../store/ImageStore';

const BUNDLE_NAME: string = 'ark.third.yhchat';
const ABILITY_NAME: string = 'EntryAbility';
const GROUP_NAME: string = 'arkmere_messages';
const MAX_SEEN: number = 300;
const REPLY_INPUT: string = 'ark_replyText';

type ReplyHandler = (target: NotificationTarget, text: string, selfId: string) => Promise<boolean>;

interface ReplyAction {
  target: NotificationTarget;
  selfId: string;
  nonce: string;
  open: WantAgent;
}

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
  private foreground: boolean = true;
  private activeChatKey: string = '';
  private token: string = '';
  private uploader?: (token: string) => void;
  private targetListener?: (target: NotificationTarget) => void;
  private pendingTarget?: NotificationTarget;
  private asked: boolean = false;
  private slotAdded: boolean = false;
  private readonly seen: Set<string> = new Set();
  private replyHandler?: ReplyHandler;
  private subscriber?: commonEventManager.CommonEventSubscriber;
  private replyEvent: string = '';
  private readonly replies: Map<number, ReplyAction> = new Map();

  private images?: ImageStore;
  private readonly preparing: Map<number, string> = new Map();

  async bindSession(images?: ImageStore, handler?: ReplyHandler): Promise<void> {
    this.images = images;
    this.preparing.clear();
    this.replyHandler = handler;
    this.replies.clear();
    this.seen.clear();
    const old = this.subscriber;
    this.subscriber = undefined;
    this.replyEvent = '';
    try {
      if (old) {
        commonEventManager.unsubscribe(old);
      }
      if (!handler) {
        return;
      }
      const event = BUNDLE_NAME + '.REPLY.' + util.generateRandomUUID();
      const subscriber = await commonEventManager.createSubscriber({ events: [event] });
      if (this.replyHandler !== handler) {
        return;
      }
      await commonEventManager.subscribeToEvent(subscriber, (data: commonEventManager.CommonEventData) => {
        if (data.event === this.replyEvent && data.parameters) {
          this.receiveReply(data.parameters as Record<string, Object>);
        }
      });
      if (this.replyHandler !== handler) {
        commonEventManager.unsubscribe(subscriber);
        return;
      }
      this.subscriber = subscriber;
      this.replyEvent = event;
    } catch (_error) {
      // Notifications remain tappable if the device cannot register inline replies.
    }
  }

  private async receiveReply(params: Record<string, Object>): Promise<void> {
    const id = this.paramNumber(params, 'ark_replyId');
    const action = this.replies.get(id);
    const handler = this.replyHandler;
    if (!handler || !action || action.nonce !== params['ark_replyNonce']) {
      return;
    }
    this.replies.delete(id);
    const input = params[REPLY_INPUT];
    const text = typeof input === 'string' ? input.trim() : '';
    try {
      if (text && await handler(action.target, text, action.selfId)) {
        return;
      }
    } catch (_error) {
      // Never retry automatically when the delivery result is uncertain.
    }
    if (this.foreground || handler !== this.replyHandler) {
      return;
    }
    const reason = text ? '快捷回复未确认，请打开会话查看' : '未收到回复内容，请打开会话回复';
    await this.publishBackground(id + 1000000000, {
      id: id + 1000000000,
      overlayIcon: this.images?.cachedAvatar(action.target.avatarUrl),
      notificationSlotType: notificationManager.SlotType.SOCIAL_COMMUNICATION,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: { title: action.target.name || '快捷回复', text: reason }
      },
      wantAgent: action.open,
      tapDismissed: true
    }, handler);
  }

  private async replyButton(id: number, target: NotificationTarget, selfId: string, open: WantAgent):
    Promise<notificationManager.NotificationActionButton | undefined> {
    const event = this.replyEvent;
    if (!event) {
      return undefined;
    }
    try {
      const nonce = util.generateRandomUUID();
      const agent = await wantAgent.getWantAgent({
        wants: [{ action: event, bundleName: BUNDLE_NAME, parameters: { ark_replyId: id, ark_replyNonce: nonce } }],
        actionType: wantAgent.OperationType.SEND_COMMON_EVENT,
        requestCode: id,
        actionFlags: [wantAgent.WantAgentFlags.CANCEL_PRESENT_FLAG, wantAgent.WantAgentFlags.ONE_TIME_FLAG]
      });
      if (event !== this.replyEvent) {
        return undefined;
      }
      this.replies.set(id, { target: target, selfId: selfId, nonce: nonce, open: open });
      return { title: '回复', wantAgent: agent, userInput: { inputKey: REPLY_INPUT } };
    } catch (_error) {
      return undefined;
    }
  }

  initialize(context: common.UIAbilityContext): void {
    this.context = context;
    this.foreground = true;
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
      this.preparing.clear();
    }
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
    this.preparing.delete(id);
    this.replies.delete(id);
    notificationManager.cancel(id + 1000000000).catch((_error: BusinessError) => {});
    notificationManager.cancel(id).catch((_error: BusinessError) => {
      // Nothing to cancel.
    });
  }

  cancelAll(): void {
    this.preparing.clear();
    this.replies.clear();
    notificationManager.cancelAll().catch((_error: BusinessError) => {
      // Nothing to cancel.
    });
  }

  private async conversationIcon(url: string): Promise<image.PixelMap | undefined> {
    const images = this.images;
    const context = this.context;
    if (!url || !images || !context) {
      return undefined;
    }
    const cached = images.cachedAvatar(url);
    if (cached) {
      return cached;
    }
    // A slow download can warm the shared cache without delaying the alert indefinitely.
    return new Promise<image.PixelMap | undefined>((resolve) => {
      const timer = setTimeout(() => { resolve(undefined); }, 800);
      images.avatar(context.cacheDir, url).then((photo: image.PixelMap | undefined) => {
        clearTimeout(timer);
        resolve(photo);
      }).catch(() => {
        clearTimeout(timer);
        resolve(undefined);
      });
    });
  }

  async notify(payload: NotifyPayload): Promise<void> {
    const handler = this.replyHandler;
    const msg = payload.message;
    if (!this.context || payload.noNotify || !msg || msg.recalled || msg.position === 'center' ||
      msg.contentType === 9) {
      return;
    }
    if (payload.selfId && msg.senderId === payload.selfId && msg.senderType !== 3) {
      return;
    }
    const key = payload.chatType + ':' + payload.chatId;
    const dedup = msg.msgId ? 'm:' + msg.msgId : key + ':' + msg.sendTime + ':' + msg.senderId + ':' + msg.text;
    if (this.seen.has(dedup)) {
      return;
    }
    this.remember(dedup);
    if (this.foreground) {
      return;
    }
    const id = this.conversationId(payload.chatType, payload.chatId);
    this.preparing.set(id, dedup);
    let icon: image.PixelMap | undefined = undefined;
    try {
      if (!await notificationManager.isNotificationEnabled() || this.preparing.get(id) !== dedup) {
        return;
      }
      icon = await this.conversationIcon(payload.avatarUrl);
      if (this.preparing.get(id) !== dedup) {
        return;
      }
    } catch (_error) {
      return;
    } finally {
      if (this.preparing.get(id) === dedup) {
        this.preparing.delete(id);
      }
    }
    if (handler !== this.replyHandler || this.foreground) {
      return;
    }
    const title = normalizeText(payload.name || (payload.chatType === 2 ? '群聊' : msg.nickname || payload.chatId), 60) ||
      '新消息';
    const summary = normalizeText(messageSummary(msg), 240) || '新消息';
    const text = payload.chatType === 2 ?
      normalizeText((msg.nickname || msg.senderId || '群成员') + ': ' + summary, 240) : summary;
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
    if (handler !== this.replyHandler || this.foreground) {
      return;
    }
    const request: notificationManager.NotificationRequest = {
      id: id,
      overlayIcon: icon,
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
      const button = await this.replyButton(id, {
        chatId: payload.chatId, chatType: payload.chatType, name: payload.name,
        avatarUrl: payload.avatarUrl, msgId: msg.msgId || ''
      }, payload.selfId, agent);
      if (button) {
        request.actionButtons = [button];
      }
    }
    await this.publishBackground(id, request, handler);
  }

  private async publishBackground(id: number, request: notificationManager.NotificationRequest,
    handler?: ReplyHandler): Promise<void> {
    if (this.foreground || handler !== this.replyHandler) {
      return;
    }
    try {
      await notificationManager.publish(request);
    } catch (_error) {
      if (request.overlayIcon && !this.foreground && handler === this.replyHandler) {
        request.overlayIcon = undefined;
        await this.publishBackground(id, request, handler);
      } else if (request.actionButtons && !this.foreground && handler === this.replyHandler) {
        request.actionButtons = undefined;
        await this.publishBackground(id, request, handler);
      }
      return;
    }
    // The ability may have returned to the foreground while the system was publishing.
    if (this.foreground || handler !== this.replyHandler) {
      this.replies.delete(id);
      notificationManager.cancel(id).catch((_error: BusinessError) => {});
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
