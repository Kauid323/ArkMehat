import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupBotListRequest {
  groupId: string;
}

export class GroupBotListBot {
  botId: string = '';
  botName: string = '';
  botNameId: number = 0;
  botAvatar: string = '';
  botAvatarId: number = 0;
  botDescription: string = '';
  createBy: string = '';
  createTime: number = 0;
  headcount: number = 0;
  private: number = 0;
  isStop: number = 0;
  settingJson: string = '';
  alwaysAgree: number = 0;
  type: number = 0;
  noNotify: number = 0;
  banId: number = 0;
  banEndTime: number = 0;
  isSticky: number = 0;
  delFlag: number = 0;
  groupLimit: number = 0;
  isBigModel: number = 0;
  banReason: string = '';
}

export class GroupBotListInstruction {
  id: number = 0;
  botId: string = '';
  name: string = '';
  desc: string = '';
  instructionType: number = 0;
  hintText: string = '';
  defaultText: string = '';
  createTime: number = 0;
  sort: number = 0;
  customJson: string = '';
  botName: string = '';
}

export class GroupBotListMenu {
  id: number = 0;
  botId: string = '';
  menuId: string = '';
  name: string = '';
  param: string = '';
  menuType: number = 0;
  createTime: number = 0;
  sort: number = 0;
  hidden: number = 0;
  menuAction: number = 0;
  status: string = '';
}

export class GroupBotListResult {
  bot: GroupBotListBot[] = [];
  instruction: GroupBotListInstruction[] = [];
  menu: GroupBotListMenu[] = [];
}

export class BotList extends ProtoEndpoint<GroupBotListRequest, GroupBotListResult> {
  readonly path: string = '/v1/group/bot-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupBotListRequest): Uint8Array {
    return encode('GroupBotListRequest', request);
  }

  decodeProto(bytes: Uint8Array): GroupBotListResult {
    return response<GroupBotListResult>('GroupBotListResult', bytes, new GroupBotListResult());
  }
}
