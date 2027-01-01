import { util } from '@kit.ArkTS';
import { ApiError, ApiErrorKind } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';
import { Sticker } from './Stickers';
import type { ChatAttachment } from './Stickers';
import { Delivery, MessageStore } from './MessageStore';

export class MessageSender {
  private readonly session: SessionScope;
  private readonly chat: Conversation;
  private readonly store: MessageStore;

  constructor(session: SessionScope, chat: Conversation, store: MessageStore) {
    this.session = session;
    this.chat = chat;
    this.store = store;
  }

  private async lookup(): Promise<boolean> {
    const msgId = this.store.outgoingId;
    try {
      const result = await this.session.api.msg.listMessageByMidSeq.execute({
        chatId: this.chat.chatId, chatType: this.chat.chatType, msgId: msgId
      });
      const row = result.messages.find(item => item.msgId === msgId);
      if (row && this.session.isActive() && !this.store.find(msgId)) {
        this.store.merge([row], false);
      }
      return !!row;
    } catch (error) {
      if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        throw error;
      }
      return false;
    }
  }

  async send(selfId: string, attachment?: ChatAttachment): Promise<void> {
    const state = this.store;
    if (!this.session.isActive() || (!attachment && !state.draft.trim()) || state.delivery === Delivery.Sending) {
      return;
    }
    const reuse = !!state.outgoingId && (attachment ? attachment === state.outgoingAttachment :
      !state.outgoingAttachment && state.replyTo?.msgId === state.outgoingReply?.msgId && state.draft === state.outgoingText &&
      state.draftMentions.length === state.outgoingMentions.length && state.draftMentions.every((mark, i) =>
        mark.target.id === state.outgoingMentions[i].target.id && mark.offset === state.outgoingMentions[i].offset));
    const retry = reuse && state.delivery === Delivery.Uncertain;
    if (!reuse) {
      state.outgoingReply = attachment ? undefined : state.replyTo;
      state.outgoingAttachment = attachment;
      state.outgoingText = attachment ? '' : state.draft;
      state.outgoingMentions = attachment ? [] : state.draftMentions;
      state.outgoingId = state.pendingMessage?.row.msgId ?? util.generateRandomUUID().replace(/-/g, '');
      state.delivery = Delivery.Pending;
    }
    state.delivery = Delivery.Sending;
    state.sendError = '';
    // The request owns outgoingText; the editor now belongs to the next message.
    if (!attachment) {
      state.replyTo = undefined;
      state.draft = '';
      state.draftMentions = [];
    }
    if (!attachment || attachment instanceof Sticker) {
      state.beginMessage(selfId);
    }
    // Even an explicit retry rechecks the original id first and keeps it on resubmission.
    if (retry && (await this.lookup() || state.find(state.outgoingId))) {
      if (this.session.isActive()) {
        state.confirm();
      }
      return;
    }
    if (!this.session.isActive()) {
      return;
    }
    let sequence = 0;
    try {
      const result = await this.session.api.msg.sendMessage.execute({
        chatId: this.chat.chatId, chatType: this.chat.chatType, msgId: state.outgoingId, text: state.outgoingText,
        parentId: state.outgoingReply?.msgId,
        contentType: attachment?.type,
        content: attachment instanceof Sticker ? attachment.content : state.outgoingContent(),
        attachment: attachment instanceof Sticker ? undefined : attachment
      });
      sequence = result.sequence;
    } catch (error) {
      if (!this.session.isActive()) {
        return;
      }
      if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        throw error;
      }
      if (state.find(state.outgoingId)) {
        state.confirm();
        return;
      }
      if (error instanceof ApiError && (error.kind === ApiErrorKind.Business || error.kind === ApiErrorKind.Encode)) {
        state.fail(Delivery.Failed, error.message || '发送失败');
        return;
      }
      if (!await this.lookup() && !state.find(state.outgoingId)) {
        if (this.session.isActive()) {
          state.fail(Delivery.Uncertain, '发送结果未知，可同步确认或手动重试');
        }
        return;
      }
    }
    if (this.session.isActive()) {
      state.acceptSent(selfId, sequence);
      state.confirm();
    }
  }
}
