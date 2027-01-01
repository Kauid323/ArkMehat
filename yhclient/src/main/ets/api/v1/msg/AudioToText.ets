import { EventEndpoint } from '../EventEndpoint';
import { HttpMethod } from '../../../network/RequestContext';

export interface MsgAudioToTextRequest {
  chatType: number;
  chatId: string;
  msgId: string;
}

export class AudioToText extends EventEndpoint<MsgAudioToTextRequest> {
  readonly path: string = '/v1/msg/audio-to-text';
  readonly method: HttpMethod = HttpMethod.POST;
}
