import { ChatApi, Conversation } from '../services/ChatApi';

@Entry
@Component
struct Index {
  @State token: string = '';
  @State conversations: Conversation[] = [];
  @State message: string = '使用云湖账号令牌连接';
  @State loading: boolean = false;
  private api: ChatApi = new ChatApi();

  private async connect(): Promise<void> {
    if (this.token.trim().length === 0) {
      this.message = '请先输入云湖 API token';
      return;
    }
    this.loading = true;
    this.message = '正在连接云湖…';
    this.api.setToken(this.token);
    try {
      this.conversations = await this.api.listConversations();
      this.message = `已加载 ${this.conversations.length} 个会话`;
    } catch (error) {
      this.message = error instanceof Error ? error.message : '连接失败，请检查网络和 token';
    } finally {
      this.loading = false;
    }
  }

  build() {
    Column({ space: 16 }) {
      Row() {
        Text('Ark').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#3458DB')
        Text('Mehat').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#18243B')
        Blank()
        Text('云湖聊天').fontSize(13).fontColor('#667085')
      }.width('100%')

      TextInput({ placeholder: '粘贴云湖 API token', text: this.token })
        .type(InputType.Password).onChange((value: string) => { this.token = value; })
        .backgroundColor('#FFFFFF').borderRadius(12).height(52).padding({ left: 14, right: 14 })
      Button(this.loading ? '正在连接…' : '连接并加载会话')
        .width('100%').height(48).backgroundColor('#3458DB').enabled(!this.loading)
        .onClick(() => { this.connect(); })
      Text(this.message).fontSize(13).fontColor('#667085').width('100%')
      Text('会话').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#18243B').width('100%')

      if (this.conversations.length === 0) {
        Column({ space: 8 }) {
          Text('还没有会话').fontSize(16).fontColor('#344054')
          Text('连接账号后，将在这里显示你的云湖对话。').fontSize(13).fontColor('#98A2B3')
        }.width('100%').padding(20).backgroundColor('#FFFFFF').borderRadius(14).alignItems(HorizontalAlign.Start)
      } else {
        List({ space: 10 }) {
          ForEach(this.conversations, (chat: Conversation) => {
            ListItem() {
              Row({ space: 12 }) {
                Text(chat.name.slice(0, 1)).fontSize(20).fontColor('#3458DB')
                  .width(44).height(44).textAlign(TextAlign.Center).backgroundColor('#E9EDFF').borderRadius(22)
                Column({ space: 5 }) {
                  Text(chat.name).fontSize(16).fontWeight(FontWeight.Medium).fontColor('#18243B')
                  Text(chat.lastMessage || `会话 ID：${chat.chatId}`).fontSize(12).fontColor('#98A2B3').maxLines(1)
                }.alignItems(HorizontalAlign.Start)
              }.width('100%').padding(14).backgroundColor('#FFFFFF').borderRadius(14)
            }
          }, (chat: Conversation) => chat.chatId)
        }.width('100%').layoutWeight(1)
      }
    }
    .width('100%').height('100%').padding({ left: 20, right: 20, top: 28, bottom: 16 })
    .backgroundColor('#F6F7FB')
  }
}
