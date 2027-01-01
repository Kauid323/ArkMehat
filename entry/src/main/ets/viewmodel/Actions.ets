import { ApiError, ApiErrorKind } from 'yhclient';
import type { SessionScope, Conversation } from 'yhclient';

export function actionError(session: SessionScope, error: Error, expired: () => void): string {
  if (!session.isActive()) {
    return '';
  }
  if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
    expired();
    return '';
  }
  return error instanceof ApiError ? error.message : '操作失败，请重试';
}

export function conversation(id: string, type: number, name: string, avatar: string): Conversation {
  return { chatId: id, chatType: type, name: name || id, avatarUrl: avatar, content: '', unreadCount: 0,
    isAt: false, updateTime: 0, msgTime: 0, noNotify: false, isVip: false, chatName: name, certificationLevel: 0 };
}

// Keep page order and stop when an endpoint repeats its last page.
export function freshRows<T>(existing: T[], page: T[], key: (row: T) => string): T[] {
  const seen = new Set<string>();
  for (const row of existing) {
    const id = key(row);
    if (id) {
      seen.add(id);
    }
  }
  return page.filter((row: T) => {
    const id = key(row);
    if (!id) {
      return true;
    }
    if (seen.has(id)) {
      return false;
    }
    seen.add(id);
    return true;
  });
}
