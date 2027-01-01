import type { LivePayload } from '../protocol/ws/LivePayload';
import { webSocket } from '@kit.NetworkKit';
import { HostConfig } from './HostConfig';
import { ApiError, ApiErrorKind } from './ApiError';
import { decodeSocket, draftPacket, heartbeatPacket, loginPacket } from '../protocol/ws/SocketProto';
import type { SocketPacket } from '../protocol/ws/SocketProto';
import { mapMessage } from '../api/v1/msg/ListMessage';
import type { ChatMessage } from '../api/v1/msg/ListMessage';

export interface LiveEvent {
  command: string;
  chatType: number;
  chatId: string;
  recvId: string;
  msgId: string;
  delta: string;
  message?: ChatMessage;
  payload?: LivePayload;
}

export interface LiveListener {
  connected(userId: string): void;
  disconnected(): void;
  expired(): void;
  receive(event: LiveEvent): void;
}

export class YunhuSocket {
  private socket?: webSocket.WebSocket;
  private listener?: LiveListener;
  private deviceId: string = '';
  private userId: string = '';
  private token: string;
  private readonly resolveId: () => Promise<string>;
  private attempt: number = 0;
  private generation: number = 0;
  private timer: number = -1;
  private ready: boolean = false;
  private lastAck: number = 0;

  constructor(token: string, resolveId: () => Promise<string>) {
    this.token = token.trim();
    this.resolveId = resolveId;
  }

  start(deviceId: string, listener: LiveListener): void {
    if (this.listener || !this.token) {
      return;
    }
    this.listener = listener;
    this.deviceId = deviceId;
    this.connect();
  }

  async sendDraft(chatId: string, input: string): Promise<boolean> {
    const socket = this.socket;
    if (!socket || !this.ready) {
      return false;
    }
    const sent = await socket.send(draftPacket(chatId, input, this.deviceId));
    return sent && socket === this.socket;
  }

  private async connect(): Promise<void> {
    if (!this.listener) {
      return;
    }
    const epoch = ++this.generation;
    try {
      const id = this.userId || await this.resolveId();
      if (epoch !== this.generation) {
        return;
      }
      this.userId = id;
      const ws = webSocket.createWebSocket();
      this.socket = ws;
      ws.on('open', (error) => {
        if (epoch !== this.generation) {
          return;
        }
        if (error) {
          this.retry(epoch);
          return;
        }
        this.login(epoch, ws);
      });
      ws.on('message', (error, data) => {
        if (epoch !== this.generation) {
          return;
        }
        if (error || typeof data === 'string') {
          // Yunhu returns plain text for invalid login/commands. Never log the payload.
          return;
        }
        let packet: SocketPacket;
        try {
          packet = decodeSocket(new Uint8Array(data));
        } catch (decodeError) {
          return;
        }
        this.accept(packet);
      });
      ws.on('error', () => { this.retry(epoch); });
      ws.on('close', () => { this.retry(epoch); });
      this.timer = setTimeout(() => { this.retry(epoch); }, 15000);
      if (!await ws.connect(HostConfig.SOCKET)) {
        this.retry(epoch);
      }
    } catch (error) {
      if (epoch === this.generation && error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.listener?.expired();
      } else {
        this.retry(epoch);
      }
    }
  }

  private async login(epoch: number, ws: webSocket.WebSocket): Promise<void> {
    try {
      if (!await ws.send(loginPacket(this.userId, this.token, this.deviceId))) {
        this.retry(epoch);
        return;
      }
      if (epoch === this.generation) {
        clearTimeout(this.timer);
        this.lastAck = Date.now();
        this.beat(epoch, ws);
      }
    } catch (error) {
      this.retry(epoch);
    }
  }

  private async beat(epoch: number, ws: webSocket.WebSocket): Promise<void> {
    if (epoch !== this.generation) {
      return;
    }
    if (Date.now() - this.lastAck > 45000 || (!this.ready && Date.now() - this.lastAck >= 14000)) {
      this.retry(epoch);
      return;
    }
    this.timer = setTimeout(() => { this.beat(epoch, ws); }, 15000);
    try {
      if (!await ws.send(heartbeatPacket())) {
        this.retry(epoch);
      }
    } catch (error) {
      this.retry(epoch);
    }
  }

  private accept(packet: SocketPacket): void {
    const cmd = packet.command;
    const ack = cmd === 'heartbeat_ack';
    if (!ack && cmd !== 'push_message' && cmd !== 'edit_message' && cmd !== 'blocked_message' &&
      cmd !== 'stream_message' && cmd !== 'recall_message' && cmd !== 'invite_apply' && !packet.payload) {
      return;
    }
    this.lastAck = Date.now();
    if (!this.ready) {
      this.ready = true;
      this.attempt = 0;
      this.listener?.connected(this.userId);
    }
    if (!ack) {
      this.listener?.receive({ command: cmd, payload: packet.payload, chatId: packet.chatId, chatType: packet.chatType,
        recvId: packet.recvId, msgId: packet.msgId, delta: packet.delta, message: packet.message ? mapMessage(packet.message) : undefined });
    }
  }

  private retry(epoch: number): void {
    if (epoch !== this.generation || !this.listener) {
      return;
    }
    this.release();
    this.listener.disconnected();
    const delay = Math.min(30000, 1000 * Math.pow(2, this.attempt++)) + Math.floor(Math.random() * 500);
    this.timer = setTimeout(() => { this.connect(); }, delay);
  }

  private release(): void {
    this.generation++;
    clearTimeout(this.timer);
    this.ready = false;
    const ws = this.socket;
    this.socket = undefined;
    if (ws) {
      try {
        ws.off('message');
        ws.off('open');
        ws.off('close');
        ws.off('error');
        ws.close(() => {});
      } catch (error) {
        // A failed connection can already be closed by NetworkKit.
      }
    }
  }

  dispose(): void {
    this.listener = undefined;
    this.token = '';
    this.release();
  }
}
