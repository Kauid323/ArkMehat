import { http } from '@kit.NetworkKit';

const API_BASE: string = 'https://chat-go.jwzhd.com';

export interface Conversation {
  chatId: string;
  name: string;
  lastMessage?: string;
}

export class ChatApi {
  private token: string = '';

  setToken(token: string): void {
    this.token = token.trim();
  }

  async listConversations(): Promise<Conversation[]> {
    const client = http.createHttp();
    try {
      const response = await client.request(`${API_BASE}/v1/conversation/list`, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'token': this.token },
        extraData: {}
      });
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error(`会话请求失败（HTTP ${response.responseCode}）`);
      }
      const result = JSON.parse(response.result as string) as Record<string, Object>;
      if (Number(result['code']) !== 1) {
        throw new Error(String(result['msg'] ?? '云湖 API 返回错误'));
      }
      const data = result['data'] as Record<string, Object>;
      const list = (data['list'] ?? data['conversations'] ?? []) as Array<Record<string, Object>>;
      return list.map((item: Record<string, Object>) => ({
        chatId: String(item['chatId'] ?? item['userId'] ?? ''),
        name: String(item['name'] ?? item['chatName'] ?? item['nickName'] ?? item['chatId'] ?? '未命名会话'),
        lastMessage: String(item['lastMessage'] ?? item['lastMsg'] ?? '')
      }));
    } finally {
      client.destroy();
    }
  }
}
