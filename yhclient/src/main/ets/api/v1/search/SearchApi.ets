import type { YunhuJsonResponse } from '../JsonResult';
import { ApiClient } from '../../../network/ApiClient';
import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { checkJsonResponse } from '../JsonResult';

export interface SearchHit { friendId: string; friendType: number; nickname: string; name: string; avatarUrl: string; hit: number; }
export interface HomeSearchRequest { word: string; }
export interface SearchSection { title: string; list: SearchHit[] | null; }
export interface HomeSearchResult { list: SearchSection[]; }
interface HomeSearchWire extends YunhuJsonResponse { data?: HomeSearchResult; }
export class HomeSearch extends JsonEndpoint<HomeSearchRequest, HomeSearchWire, HomeSearchResult> {
  readonly path = '/v1/search/home-search'; readonly method = HttpMethod.POST; readonly auth = AuthPolicy.Required;
  mapResponse(response: HomeSearchWire): HomeSearchResult { checkJsonResponse(response, '搜索失败'); return response.data ?? { list: [] }; }
}
export interface ChatSearchRequest { word: string; chatId: string; chatType: number; type: string; size: number; time: number; direction: number; }
export interface ChatSearchItem { id: string; sequence: number; chatId: string; chatType: number; name: string; avatarUrl: string; content: string; type: string; time: number; timeText: string; }
interface ChatSearchData { list: ChatSearchItem[]; }
interface ChatSearchWire extends YunhuJsonResponse { data?: ChatSearchData; }
export class ChatSearch extends JsonEndpoint<ChatSearchRequest, ChatSearchWire, ChatSearchItem[]> {
  readonly path = '/v1/search/chat-search'; readonly method = HttpMethod.POST; readonly auth = AuthPolicy.Required;
  mapResponse(response: ChatSearchWire): ChatSearchItem[] { checkJsonResponse(response, '聊天记录搜索失败'); return response.data?.list ?? []; }
}
export class SearchApi {
  readonly home: HomeSearch; readonly chat: ChatSearch;
  constructor(client: ApiClient) { this.home = new HomeSearch(client); this.chat = new ChatSearch(client); }
}
