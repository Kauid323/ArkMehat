import { encode, response } from '../Codec';

interface RecallWire {
  ids: string[];
  chatId: string;
  chatType: number;
}

export function encodeRecall(ids: string[], chatId: string, chatType: number): Uint8Array {
  const fields: RecallWire = { ids: ids, chatId: chatId, chatType: chatType };
  return encode('Recall', fields);
}

export function decodeThinResponse(bytes: Uint8Array): void {
  response<Object>('Thin', bytes);
}
