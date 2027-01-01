import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { registerHooks, stripTypeScriptTypes } from 'node:module';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

registerHooks({
  resolve(specifier, context, nextResolve) {
    if (specifier === 'yhclient') {
      return { url: pathToFileURL(path.join(root, 'yhclient/src/main/ets/index.ets')).href, shortCircuit: true };
    }
    if (['@kit.NetworkKit', '@kit.CoreFileKit', '@kit.ArkTS'].includes(specifier) || specifier === '@kit.AssetStoreKit') {
      return { url: 'yh-stub:networkkit', shortCircuit: true };
    }
    if (specifier.startsWith('.') && path.extname(specifier) === '') {
      const parentPath = context.parentURL ? fileURLToPath(context.parentURL) : path.join(root, 'index.js');
      const candidate = path.resolve(path.dirname(parentPath), `${specifier}.ets`);
      if (fs.existsSync(candidate)) {
        return { url: pathToFileURL(candidate).href, shortCircuit: true };
      }
    }
    return nextResolve(specifier, context);
  },
  load(url, context, nextLoad) {
    if (url === 'yh-stub:networkkit') {
      return {
        format: 'module',
        source: `export const hash = { hash: async () => 'abcd' }; export const util = { generateRandomUUID: () => 'test-uuid' }; export const webSocket = {}; export const asset = {}; export const http = { createHttp() { throw new Error('测试不应直接调用 NetworkKit'); } };`,
        shortCircuit: true
      };
    }
    if (url.endsWith('.ets')) {
      // Node runs the store logic without ArkUI's observation decorators.
      const source = fs.readFileSync(new URL(url), 'utf8').replace(/@(ObservedV2|Trace|Computed)\b/g, '');
      return {
        format: 'module',
        source: stripTypeScriptTypes(source, { mode: 'transform' }),
        shortCircuit: true
      };
    }
    return nextLoad(url, context);
  }
});

const sdk = await import(pathToFileURL(path.join(root, 'yhclient/src/main/ets/index.ets')).href);

const { ProtoWriter } = await import('../yhclient/src/main/ets/protocol/ProtoWriter.ets');
const { HttpMethod } = await import('../yhclient/src/main/ets/network/RequestContext.ets');

class FakeTransport {
  constructor(handler) {
    this.handler = handler;
    this.requests = [];
  }

  async send(request) {
    this.requests.push(request);
    return this.handler(request);
  }
}

class FakeProvider {
  constructor(transports) {
    this.transports = transports;
    this.index = 0;
  }

  create() {
    const transport = this.transports[this.index];
    this.index += 1;
    return transport;
  }
}

function header(code, message = '') {
  const writer = new ProtoWriter();
  writer.writeInt32(2, code);
  if (message.length > 0) {
    writer.writeString(3, message);
  }
  return writer.toBytes();
}

function conversationItem(fields) {
  const writer = new ProtoWriter();
  if (fields.chatId !== undefined) writer.writeString(1, fields.chatId);
  if (fields.chatType !== undefined) writer.writeInt32(2, fields.chatType);
  if (fields.conversationName !== undefined) writer.writeString(3, fields.conversationName);
  if (fields.content !== undefined) writer.writeString(4, fields.content);
  if (fields.unreadCount !== undefined) writer.writeInt64(6, fields.unreadCount);
  if (fields.isAt !== undefined) writer.writeInt64(7, fields.isAt);
  if (fields.avatarUrl !== undefined) writer.writeString(9, fields.avatarUrl);
  if (fields.updateTime !== undefined) writer.writeInt64(10, fields.updateTime);
  if (fields.noNotify !== undefined) writer.writeInt64(11, fields.noNotify);
  if (fields.msgTime !== undefined) writer.writeInt64(12, fields.msgTime);
  if (fields.isVip !== undefined) writer.writeInt64(13, fields.isVip);
  if (fields.chatName !== undefined) writer.writeString(15, fields.chatName);
  if (fields.certificationLevel !== undefined) writer.writeInt64(16, fields.certificationLevel);
  return writer.toBytes();
}

function response(options = {}) {
  const code = options.code === undefined ? 1 : options.code;
  const message = options.message === undefined ? '' : options.message;
  const items = options.items === undefined ? [] : options.items;
  const total = options.total === undefined ? 0 : options.total;
  const hash = options.hash === undefined ? '' : options.hash;
  const writer = new ProtoWriter();
  writer.writeMessage(1, header(code, message));
  for (const item of items) {
    writer.writeMessage(2, item);
  }
  writer.writeInt64(3, total);
  if (hash.length > 0) {
    writer.writeString(4, hash);
  }
  return writer.toBytes();
}

function ok(body) {
  return { statusCode: 200, body: body };
}

function createSession(transport, accountId = 'account-1', token = 'token-1') {
  const factory = new sdk.SessionFactory(new FakeProvider([transport]));
  return factory.create(accountId, token);
}

function listFiles(dir) {
  const result = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      result.push(...listFiles(full));
    } else if (entry.isFile() && entry.name.endsWith('.ets')) {
      result.push(full);
    }
  }
  return result;
}

test('T01 空会话列表', async () => {
  const transport = new FakeTransport(async () => ok(response({ code: 1, items: [], total: 0 })));
  const session = createSession(transport);
  const result = await session.api.conversation.list.execute({ page: 1, size: 30 });
  assert.deepEqual(result.conversations, []);
  assert.equal(result.total, 0);
  assert.equal(result.hash, '');
  session.dispose();
});

test('T02 中文、未知字段与名称回退', async () => {
  const item = new ProtoWriter();
  item.writeString(1, '100');
  item.writeInt32(2, 2);
  item.writeString(3, '测试群');
  item.writeString(4, '你好');
  item.writeInt64(6, 3);
  item.writeInt64(7, 1);
  item.writeString(9, 'https://example.com/a.png');
  item.writeInt64(10, 123);
  item.writeInt64(11, 1);
  item.writeInt64(12, 456);
  item.writeInt64(13, 1);
  item.writeString(15, '真实名称');
  item.writeInt64(16, 2);
  item.writeString(99, '未知字段');
  item.writeInt32(100, 42);

  const fallback = conversationItem({ chatId: '101', conversationName: '', chatName: '真实名称' });
  const idOnly = conversationItem({ chatId: '102' });
  const transport = new FakeTransport(async () => ok(response({
    code: 1,
    items: [item.toBytes(), fallback, idOnly],
    total: 3,
    hash: 'abc'
  })));
  const session = createSession(transport);
  const result = await session.api.conversation.list.execute({ page: 1, size: 30 });
  assert.equal(result.conversations.length, 3);
  assert.equal(result.total, 3);
  assert.equal(result.hash, 'abc');
  const first = result.conversations[0];
  assert.equal(first.chatId, '100');
  assert.equal(first.chatType, 2);
  assert.equal(first.name, '测试群');
  assert.equal(first.content, '你好');
  assert.equal(first.unreadCount, 3);
  assert.equal(first.isAt, true);
  assert.equal(first.avatarUrl, 'https://example.com/a.png');
  assert.equal(first.updateTime, 123);
  assert.equal(first.msgTime, 456);
  assert.equal(first.noNotify, true);
  assert.equal(first.isVip, true);
  assert.equal(first.chatName, '真实名称');
  assert.equal(first.certificationLevel, 2);
  assert.equal(result.conversations[1].name, '真实名称');
  assert.equal(result.conversations[2].name, '102');
  session.dispose();
});

test('T03 损坏 Protobuf 返回 Decode 错误', async () => {
  const valid = response({
    code: 1,
    items: [conversationItem({ chatId: '1', conversationName: '测试' })],
    total: 1
  });
  const truncated = valid.slice(0, valid.length - 1);
  const transport = new FakeTransport(async () => ok(truncated));
  const session = createSession(transport);
  await assert.rejects(
    () => session.api.conversation.list.execute({}),
    (error) => {
      assert.ok(error instanceof sdk.ApiError);
      assert.equal(error.kind, sdk.ApiErrorKind.Decode);
      return true;
    }
  );
  session.dispose();

  const badVarintTransport = new FakeTransport(async () => ok(new Uint8Array([0x08, 0x80])));
  const badSession = createSession(badVarintTransport);
  await assert.rejects(
    () => badSession.api.conversation.list.execute({}),
    (error) => {
      assert.ok(error instanceof sdk.ApiError);
      assert.equal(error.kind, sdk.ApiErrorKind.Decode);
      return true;
    }
  );
  badSession.dispose();
});

test('T04 云湖业务错误与登录失效', async () => {
  const authTransport = new FakeTransport(async () => ok(response({ code: 2, message: '登录失效' })));
  const authSession = createSession(authTransport);
  await assert.rejects(
    () => authSession.api.conversation.list.execute({}),
    (error) => {
      assert.ok(error instanceof sdk.ApiError);
      assert.equal(error.kind, sdk.ApiErrorKind.Auth);
      assert.equal(error.businessCode, 2);
      assert.equal(error.message, '登录失效');
      return true;
    }
  );
  authSession.dispose();

  const businessTransport = new FakeTransport(async () => ok(response({ code: 1100, message: '参数错误' })));
  const businessSession = createSession(businessTransport);
  await assert.rejects(
    () => businessSession.api.conversation.list.execute({}),
    (error) => {
      assert.ok(error instanceof sdk.ApiError);
      assert.equal(error.kind, sdk.ApiErrorKind.Business);
      assert.equal(error.businessCode, 1100);
      assert.equal(error.message, '参数错误');
      return true;
    }
  );
  businessSession.dispose();
});

test('T05 HTTP 错误、超时与网络错误', async () => {
  const httpTransport = new FakeTransport(async () => ({ statusCode: 500, body: new Uint8Array() }));
  const httpSession = createSession(httpTransport);
  await assert.rejects(
    () => httpSession.api.conversation.list.execute({}),
    (error) => {
      assert.ok(error instanceof sdk.ApiError);
      assert.equal(error.kind, sdk.ApiErrorKind.Http);
      assert.equal(error.statusCode, 500);
      return true;
    }
  );
  httpSession.dispose();

  const timeoutTransport = new FakeTransport(async () => {
    throw new sdk.ApiError(sdk.ApiErrorKind.Timeout, '请求超时');
  });
  const timeoutSession = createSession(timeoutTransport);
  await assert.rejects(
    () => timeoutSession.api.conversation.list.execute({}),
    (error) => {
      assert.ok(error instanceof sdk.ApiError);
      assert.equal(error.kind, sdk.ApiErrorKind.Timeout);
      return true;
    }
  );
  timeoutSession.dispose();

  const networkTransport = new FakeTransport(async () => {
    throw new Error('socket closed');
  });
  const networkSession = createSession(networkTransport);
  await assert.rejects(
    () => networkSession.api.conversation.list.execute({}),
    (error) => {
      assert.ok(error instanceof sdk.ApiError);
      assert.equal(error.kind, sdk.ApiErrorKind.Network);
      return true;
    }
  );
  networkSession.dispose();
});

test('T06 分页编码、路径与认证头', async () => {
  const transport = new FakeTransport(async () => ok(response({ code: 1 })));
  const session = createSession(transport, 'account-1', 'token-1');
  await session.api.conversation.list.execute({ page: 2, size: 30 });
  assert.equal(transport.requests.length, 1);
  const request = transport.requests[0];
  assert.equal(request.url, 'https://chat-go.jwzhd.com/v1/conversation/list');
  assert.equal(request.method, HttpMethod.POST);
  assert.equal(request.headers['token'], 'token-1');
  assert.equal(request.headers['Content-Type'], 'application/x-protobuf');
  assert.deepEqual(Array.from(request.body), [0x12, 0x04, 0x08, 0x1E, 0x10, 0x02]);
  session.dispose();
});

test('T07 账号隔离与退出后的迟到响应', async () => {
  let resolveA;
  const pendingA = new Promise((resolve) => {
    resolveA = resolve;
  });
  const transportA = new FakeTransport(() => pendingA);
  const transportB = new FakeTransport(async () => ok(response({
    code: 1,
    items: [conversationItem({ chatId: '200', conversationName: 'B 会话' })],
    total: 1
  })));
  const factory = new sdk.SessionFactory(new FakeProvider([transportA, transportB]));
  const sessionA = factory.create('account-a', 'token-a');
  const sessionB = factory.create('account-b', 'token-b');
  const requestA = sessionA.api.conversation.list.execute({ page: 1, size: 30 }).then(
    () => 'resolved',
    (error) => error
  );
  sessionA.dispose();
  const resultB = await sessionB.api.conversation.list.execute({ page: 1, size: 30 });
  assert.equal(resultB.conversations[0].name, 'B 会话');
  assert.equal(sessionA.isActive(), false);
  assert.equal(sessionB.isActive(), true);
  assert.notEqual(sessionA.generation(), sessionB.generation());
  assert.equal(Object.prototype.hasOwnProperty.call(sessionA, 'token'), false);
  assert.equal(transportA.requests[0].headers['token'], 'token-a');
  assert.equal(transportB.requests[0].headers['token'], 'token-b');
  resolveA(ok(response({
    code: 1,
    items: [conversationItem({ chatId: '100', conversationName: 'A 会话' })],
    total: 1
  })));
  const errorA = await requestA;
  assert.ok(errorA instanceof sdk.ApiError);
  assert.equal(errorA.kind, sdk.ApiErrorKind.Cancelled);
  sessionB.dispose();
});

test('T08 退出释放与无效凭据', async () => {
  const transport = new FakeTransport(async () => ok(response({ code: 1 })));
  const session = createSession(transport);
  session.dispose();
  assert.equal(session.isActive(), false);
  await assert.rejects(
    () => session.api.conversation.list.execute({}),
    (error) => {
      assert.ok(error instanceof sdk.ApiError);
      assert.equal(error.kind, sdk.ApiErrorKind.Cancelled);
      return true;
    }
  );
  assert.equal(transport.requests.length, 0);

  const factory = new sdk.SessionFactory(new FakeProvider([transport]));
  assert.throws(() => factory.create('account-1', '   '), /认证凭据不能为空/);
  assert.throws(() => factory.create('   ', 'token-1'), /账号 ID 不能为空/);
});

test('T09 应用层不接触底层网络与协议', () => {
  const files = listFiles(path.join(root, 'entry/src/main/ets'));
  const forbidden = ['http.createHttp', 'setToken', 'ChatApi', 'application/json', 'ProtoReader', 'ProtoWriter'];
  for (const file of files) {
    const content = fs.readFileSync(file, 'utf8');
    for (const token of forbidden) {
      assert.equal(content.includes(token), false, `${path.relative(root, file)} 不应包含 ${token}`);
    }
  }
  const indexContent = fs.readFileSync(path.join(root, 'entry/src/main/ets/pages/Index.ets'), 'utf8');
  assert.equal(indexContent.includes('from \'yhclient\''), true);
  const packageContent = fs.readFileSync(path.join(root, 'entry/oh-package.json5'), 'utf8');
  assert.equal(packageContent.includes('"yhclient": "file:../yhclient"'), true);
  const profileContent = fs.readFileSync(path.join(root, 'build-profile.json5'), 'utf8');
  assert.equal(profileContent.includes('"name": "yhclient"'), true);
  const moduleContent = fs.readFileSync(path.join(root, 'entry/src/main/module.json5'), 'utf8');
  assert.equal(moduleContent.includes('ohos.permission.INTERNET'), true);
});

// libprotoc 34.0-rc1, yh-Tpdev/yhchatAPI@cbcb607 src/full.proto, independent of ProtoWriter.
const wire = Buffer.from('0a0c08ffffffffffffffff7f100112380a0334323110021a0ae4ba91e6b996f09f8c8a2206e4bda0e5a5bd30036080cae2d006720808021a04746573747a09e6b58be8af95e7bea418012203616263', 'hex');
const json = (data) => ok(Buffer.from(JSON.stringify(data)));
const { ConversationStore } = await import('../entry/src/main/ets/store/ConversationStore.ets');
const { ConversationViewModel } = await import('../entry/src/main/ets/viewmodel/ConversationViewModel.ets');

test('protoc 样本：分页与 hash、64 位 track_id、嵌套字段与 emoji', async () => {
  const transport = new FakeTransport(async () => ok(wire));
  const session = createSession(transport);
  const result = await session.api.conversation.list.execute({ page: 2, size: 30, hash: 'abc' });
  assert.equal(Buffer.from(transport.requests[0].body).toString('hex'), '1204081e10021a03616263');
  assert.equal(result.conversations[0].name, '云湖🌊');
  assert.equal(result.conversations[0].chatName, '测试群');
  assert.equal(result.conversations[0].msgTime, 1780000000);
  assert.equal(result.hash, 'abc');
  session.dispose();
});

test('拒绝第十个字节溢出的 varint，即使字段未知', async () => {
  const bytes = Buffer.concat([wire, Buffer.from('28ffffffffffffffffff02', 'hex')]);
  const session = createSession(new FakeTransport(async () => ok(bytes)));
  await assert.rejects(session.api.conversation.list.execute({}), { kind: 'Decode' });
  session.dispose();
});

test('邮箱登录 → 会话主界面 → 自动显示全部会话 → 本地退出', async () => {
  const signIn = new FakeTransport(async () => json({ code: 1, data: { token: 'mock-a', userId: '42' } }));
  const list = new FakeTransport(async (request) => {
    const page = request.body[5];
    return ok(response({ items: [conversationItem({ chatId: String(page), chatName: '会话' + page })], total: 2 }));
  });
  const factory = new sdk.SessionFactory(new FakeProvider([signIn, list]));
  const session = await factory.loginWithEmail(' me@example.org ', ' a密 🔑 ', 'install-id');
  assert.equal(session.accountId, '42');
  const req = signIn.requests[0];
  assert.equal(req.url, 'https://chat-go.jwzhd.com/v1/user/email-login');
  assert.equal(req.method, 'POST');
  assert.equal(req.headers.token, undefined);
  assert.equal(req.headers['Content-Type'], 'application/json');
  assert.deepEqual(JSON.parse(Buffer.from(req.body).toString()), {
    email: 'me@example.org', password: ' a密 🔑 ', platform: 'harmonyos', deviceId: 'install-id'
  });
  let vm = new ConversationViewModel(new ConversationStore(session, () => assert.fail("unexpected expiry")));
  await vm.store.refresh();
  assert.equal(list.requests[0].headers.token, 'mock-a');
  assert.equal(vm.conversations[0].name, '会话1');
  assert.equal(list.requests.length, 2);
  assert.deepEqual(vm.conversations.map(c => c.name), ['会话1', '会话2']);
  vm.store.dispose();
  session.dispose();
  assert.equal(session.isActive(), false);
});

test('错误密码、无凭据与畸形登录响应均拒绝进入主界面', async () => {
  for (const [reply, kind] of [[json({ code: -2, msg: '密码错误' }), 'Auth'],
    [json({ code: 1, data: { token: ' ' } }), 'Decode'], [ok(Buffer.from('{bad')), 'Decode']]) {
    const transport = new FakeTransport(async () => reply);
    const factory = new sdk.SessionFactory(new FakeProvider([transport]));
    await assert.rejects(factory.loginWithEmail('me@example.org', 'test', 'device'), { kind });
    assert.equal(transport.requests.length, 1);
  }
});

test('切换账号时清除旧列表，JSON 失效响应要求重新登录', async () => {
  let vm = new ConversationViewModel(new ConversationStore(createSession(new FakeTransport(async () => ok(wire))), () => assert.fail("unexpected expiry")));
  await vm.store.refresh();
  assert.equal(vm.conversations.length, 1);
  const login = new FakeTransport(async () => json({ code: 1, data: { token: 'mock-b' } }));
  const list = new FakeTransport(async () => json({ code: -101, msg: '未登录' }));
  const factory = new sdk.SessionFactory(new FakeProvider([login, list]));
  const session = await factory.loginWithEmail('b@example.org', 'test', 'device');
  assert.equal(session.accountId, 'b@example.org');
  vm.store.dispose();
  let expired = false;
  vm = new ConversationViewModel(new ConversationStore(session, () => { expired = true; }));
  await vm.store.refresh();
  assert.equal(expired, true);
  assert.deepEqual(vm.conversations, []);
  vm.store.dispose();
});

test('自动汇总跨页重复项，遇到重复整页停止请求，刷新替换旧数据', async () => {
  const pages = [['a', 'b'], ['b', 'c'], ['b', 'c'], ['new']];
  const transport = new FakeTransport(async () => {
    const ids = pages.shift();
    return ok(response({ items: ids.map(chatId => conversationItem({ chatId })), total: ids[0] === 'new' ? 1 : 9 }));
  });
  let vm = new ConversationViewModel(new ConversationStore(createSession(transport), () => assert.fail("unexpected expiry")));
  await vm.store.refresh();
  assert.deepEqual(vm.conversations.map(c => c.chatId), ['a', 'b', 'c']);
  assert.equal(transport.requests.length, 3);
  await vm.store.refresh();
  assert.deepEqual(vm.conversations.map(c => c.chatId), ['new']);
  assert.equal(transport.requests.at(-1).body[5], 1);
  vm.store.dispose();
});

test('缺失总数时继续获取整页后的会话，后续网络错误保留已显示内容', async () => {
  const items = Array.from({ length: 30 }, (_, i) => conversationItem({ chatId: String(i) }));
  const transport = new FakeTransport(async req => req.body[5] === 1 ? ok(response({ items })) :
    { statusCode: 503, body: new Uint8Array() });
  let vm = new ConversationViewModel(new ConversationStore(createSession(transport), () => assert.fail("unexpected expiry")));
  await vm.store.refresh();
  assert.equal(transport.requests.length, 2);
  assert.equal(vm.conversations.length, 30);
  assert.ok(vm.store.message.length > 0);
  vm.store.dispose();
});

test('自动加载途中切换账号，旧分页返回后不能修改新列表或继续请求', async () => {
  const started = Promise.withResolvers();
  const pending = Promise.withResolvers();
  const old = new FakeTransport(async req => {
    if (req.body[5] === 1) return ok(response({ items: [conversationItem({ chatId: 'old' })], total: 3 }));
    started.resolve();
    return pending.promise;
  });
  const oldSession = createSession(old);
  let vm = new ConversationViewModel(new ConversationStore(oldSession, () => assert.fail("unexpected expiry")));
  const oldStore = vm.store;
  const loading = oldStore.refresh();
  await started.promise;
  assert.deepEqual(oldStore.items.map(c => c.chatId), ['old']);
  oldStore.dispose();
  oldSession.dispose();
  const next = createSession(new FakeTransport(async () => ok(wire)), 'new');
  vm = new ConversationViewModel(new ConversationStore(next, () => assert.fail('unexpected expiry')));
  await vm.store.refresh();
  pending.resolve(ok(response({ items: [conversationItem({ chatId: 'late' })], total: 3 })));
  await loading;
  assert.deepEqual(oldStore.items.map(c => c.chatId), ['old']);
  assert.equal(old.requests.length, 2);
  assert.deepEqual(vm.conversations.map(c => c.chatId), ['421']);
  vm.store.dispose();
});

test('文档清单：按域名核对分组、路径、方法与认证策略', () => {
  const session = createSession(new FakeTransport());
  const rows = fs.readFileSync(path.join(root, 'scripts/yhclient.routes.txt'), 'utf8').trim().split(/\r?\n/);
  const keys = new Set();
  for (const row of rows) {
    const [host, method, route, name, auth] = row.split(' ');
    assert.ok(!keys.has(host + route), row);
    keys.add(host + route);
    const [group, prop] = name.split('.');
    if (!prop) {
      assert.equal(typeof sdk.SessionFactory.prototype[group], 'function', row);
      continue;
    }
    const endpoint = session.api[group]?.[prop];
    assert.equal(typeof endpoint?.execute, 'function', row);
    if (group === 'media') continue;
    assert.equal(endpoint.path, route, row);
    assert.equal(endpoint.method, method, row);
    assert.equal(endpoint.auth, auth === 'token' ? 'required' : 'none', row);
  }
  session.dispose();
});

test('客户端、Web、七牛和 RSS 查询编码与 token 隔离', async () => {
  const transport = new FakeTransport(async req => req.url.includes('auto-update') ?
    ok(Buffer.from('<rss/>')) : json({ code: 1, data: { user: { userId: '1' } } }));
  const session = createSession(transport);
  const api = session.api;
  await api.user.logout.execute({ deviceId: 'abc' });
  assert.equal((await api.web.userInfo.execute()).user.userId, '1');
  await api.misc.queryUploadHosts.execute({ ak: 'a&b', bucket: 'x/y' });
  assert.equal(await api.misc.autoUpdate.execute({ platform: 'windows', userId: 'a b' }), '<rss/>');
  const [logout, web, query, rss] = transport.requests;
  assert.deepEqual(JSON.parse(Buffer.from(logout.body)), { 'device-id': 'abc' });
  assert.equal(logout.headers.token, 'token-1');
  assert.equal(web.url, 'https://chat-web-go.jwzhd.com/v1/user/info');
  assert.equal(web.headers.token, 'token-1');
  assert.equal(query.url, 'https://api.qiniu.com/v4/query?ak=a%26b&bucket=x%2Fy');
  assert.equal(rss.url, 'https://chat-go.jwzhd.com/v1/misc/auto-update?platform=windows&userId=a%20b');
  for (const req of [query, rss]) {
    assert.equal(req.headers.token, undefined);
    assert.equal(req.body.length, 0);
  }
  session.dispose();
});

test('分页字段、消息序列、重复 @ 与引用内容解码', async () => {
  const session = createSession(new FakeTransport());
  const api = session.api;
  assert.deepEqual([...api.friend.requestList.encodeRequest({ size: 10, page: 2 })], [10,4,8,10,16,2]);
  assert.deepEqual([...api.group.listMember.encodeRequest({ size: 10, page: 2, groupId: 'g' })], [18,4,8,10,16,2,26,1,103]);
  const bySeq = api.msg.listMessageBySeq;
  assert.deepEqual([...bySeq.encodeRequest({ size: 4, sequence: 12, chatType: 2, chatId: 'g', beforeSize: 3, afterSize: 1 })],
    [16,4,24,12,32,2,42,1,103,48,3,56,1]);
  const content = new ProtoWriter();
  content.writeString(1, '正文');
  content.writeString(6, 'a');
  content.writeString(6, 'b');
  content.writeString(8, '引用');
  const msg = new ProtoWriter();
  msg.writeString(1, 'id');
  msg.writeInt32(4, 1);
  msg.writeMessage(5, content.toBytes());
  msg.writeString(9, 'parent');
  const sender = new ProtoWriter();
  sender.writeString(1, '42');
  sender.writeString(6, '管理员');
  msg.writeMessage(2, sender.toBytes());
  const result = bySeq.decode(response({ items: [msg.toBytes()], total: 21 }));
  assert.equal(result.total, 21);
  assert.equal(result.messages[0].parentId, 'parent');
  assert.deepEqual(result.messages[0].sender.tags, ['管理员']);
  assert.deepEqual([...api.msg.listMessageByMidSeq.encodeRequest({ chatId: 'g', chatType: 2, msgId: 'm',
    beforeSize: 0, afterSize: 3, sequence: 7, size: 4 })], [16,4,24,7,32,2,42,1,103,48,0,56,3,66,1,109]);
  assert.deepEqual(result.messages[0].content.at, ['a', 'b']);
  assert.equal(result.messages[0].quote, '引用');
  assert.throws(() => api.friend.requestList.decode(Uint8Array.from([10,11,16,155,255,255,255,255,255,255,255,255,1])),
    { kind: 'Auth', businessCode: -101 });
  session.dispose();
});

test('SSE 跨字节、跨行、DONE 和会话释放', async () => {
  const received = [];
  const transport = new FakeTransport(req => new Promise((resolve, reject) => {
    req.cancelToken.onCancel(() => reject(new Error('cancelled')));
    for (const byte of Buffer.from('event: text\r\ndata: 云湖\r\ndata: 😊\r\n\r\ndata: [DONE]\n\ndata: late\n\n')) {
      req.onChunk(Uint8Array.of(byte));
    }
  }));
  const session = createSession(transport);
  const speech = session.api.msg.audioToText.execute({ chatType: 2, chatId: 'g', msgId: 'm' }, e => received.push(e));
  await speech.finished;
  assert.deepEqual(received, [{ event: 'text', data: '云湖\n😊' }]);
  const group = session.api.group.eventSse.execute({ groupId: 'a&b' }, () => {});
  assert.ok(transport.requests[1].url.endsWith('?groupId=a%26b'));
  assert.equal(transport.requests[1].headers.Accept, 'text/event-stream');
  session.dispose();
  await assert.rejects(group.finished, { kind: 'Cancelled' });
});

test('WebSocket 草稿收发和风险提示按 Any.value 解码', async () => {
  const { draftPacket, decodeSocket } = await import('../yhclient/src/main/ets/protocol/ws/SocketProto.ets');
  const draft = JSON.parse(draftPacket('g', '', 'device'));
  assert.equal(draft.cmd, 'inputInfo');
  assert.deepEqual(draft.data, { chatId: 'g', input: '', deviceId: 'device' });
  function packet(command, body) {
    const head = new ProtoWriter();
    const any = new ProtoWriter();
    const envelope = new ProtoWriter();
    head.writeString(2, command);
    any.writeMessage(2, body.toBytes());
    envelope.writeMessage(1, head.toBytes());
    envelope.writeMessage(2, any.toBytes());
    return decodeSocket(envelope.toBytes());
  }
  const body = new ProtoWriter();
  body.writeString(1, 'g');
  body.writeString(2, '草稿');
  assert.equal(packet('draft_input', body).payload.input, '草稿');
  const warning = new ProtoWriter();
  warning.writeString(1, 'g');
  warning.writeInt32(2, 2);
  warning.writeString(3, '提示');
  const event = packet('risk_warning', warning);
  assert.equal(event.chatType, 2);
  assert.equal(event.payload.content, '提示');
});

test('五种上传凭证只用于对应的七牛表单', async () => {
  const transport = new FakeTransport(async req => req.form ?
    json({ key: req.form.key, hash: 'etag', fsize: 8 }) : json({ code: 1, data: { token: 'ticket' } }));
  const session = createSession(transport);
  const types = sdk.AttachmentType;
  for (const [type, suffix, groupDisk] of [[types.Image, ''], [types.Video, '-video'], [types.File, '2'],
    [types.Audio, '-audio'], [types.File, '-group-disk', true]]) {
    const receipt = await session.api.media.upload.execute({ type, groupDisk, name: 'test', path: 'test', size: 8,
      width: 0, height: 0, extension: 'dat', mime: 'application/octet-stream' });
    const [ticket, upload] = transport.requests.slice(-2);
    assert.equal(ticket.url, 'https://chat-go.jwzhd.com/v1/misc/qiniu-token' + suffix);
    assert.equal(ticket.headers.token, type === types.Audio ? undefined : 'token-1');
    assert.equal(upload.headers.token, undefined);
    assert.equal(upload.form.ticket, 'ticket');
    assert.equal(receipt.hash, 'etag');
    assert.equal(receipt.token, undefined);
  }
  session.dispose();
});

test('验证码与 Web 换票登录均先校验用户身份，再建立独立会话', async () => {
  for (const web of [true, false]) {
    const signIn = new FakeTransport(async () => json({ code: 1, data: { token: 'issued' } }));
    const user = new ProtoWriter();
    user.writeString(1, '42');
    const identity = new FakeTransport(async () => ok(response({ items: [user.toBytes()] })));
    const factory = new sdk.SessionFactory(new FakeProvider([signIn, identity, new FakeTransport()]));
    const session = web ? await factory.loginWithWebToken('a+b') : await factory.loginWithVerification('123', '456', 'device');
    const req = signIn.requests[0];
    assert.equal(req.headers.token, undefined);
    assert.equal(req.url, web ? 'https://chat-web-go.jwzhd.com/v1/user/get-token?token=a%2Bb' :
      'https://chat-go.jwzhd.com/v1/user/verification-login');
    assert.equal(identity.requests[0].headers.token, 'issued');
    assert.equal(session.accountId, '42');
    session.dispose();
  }
});

const { MessageStore } = await import('../entry/src/main/ets/store/MessageStore.ets');
const { MessageSender } = await import('../entry/src/main/ets/store/MessageSender.ets');
const { DetailViewModel } = await import('../entry/src/main/ets/viewmodel/DetailViewModel.ets');
const { conversation, freshRows } = await import('../entry/src/main/ets/viewmodel/Actions.ets');

test('同 ID 的用户和群分别置顶，删除失败不移除本地会话', async () => {
  const transport = new FakeTransport(async req => {
    if (req.url.endsWith('/sticky/list')) return json({ code: 1, data: { sticky: [{ chatType: 2, chatId: '42' }] } });
    if (req.url.endsWith('/conversation/remove')) return json({ code: -1, msg: '删除失败' });
    return json({ code: 1 });
  });
  const session = createSession(transport);
  const store = new ConversationStore(session, () => assert.fail('unexpected expiry'));
  const vm = new ConversationViewModel(store);
  const group = conversation('42', 2, '开发群', '');
  const person = conversation('42', 1, '开发者', '');
  store.items = [person, group];
  await store.loadPins();
  assert.deepEqual(vm.conversations, [group, person]);
  await store.change(group, 'pin');
  assert.ok(transport.requests[1].url.endsWith('/sticky/delete'));
  assert.deepEqual(vm.conversations, [person, group]);
  await store.change(group, 'remove');
  assert.equal(store.items.length, 2);
  assert.match(store.message, /删除失败/);
  store.dispose();
  session.dispose();
});

test('引用发送保留父消息，编辑不移动消息，撤回后旧快照不能恢复原文', async () => {
  const transport = new FakeTransport(async () => ok(response()));
  const session = createSession(transport);
  const store = new MessageStore();
  const chat = conversation('g', 2, '开发群', '');
  const sender = new MessageSender(session, chat, store);
  const original = { msgId: 'original', senderId: '42', senderType: 1, nickname: '云', text: '你好',
    sendTime: 100, updateTime: 0, sequence: 1, contentType: 1, quote: '', recalled: false, edited: false };
  store.merge([original], false);
  store.replyTo = original;
  store.draft = '收到';
  await sender.send('42');
  assert.equal(store.items.length, 2);
  assert.equal(store.items[1].parentId, 'original');
  assert.equal(store.items[1].quote, '云: 你好');
  assert.equal(store.replyTo, undefined);
  const body = Buffer.from(transport.requests[0].body);
  assert.ok(body.includes(Buffer.from('云: 你好')) && body.includes(Buffer.from('original')));
  store.patchText('original', '修改后', false);
  assert.equal(store.items[0].text, '修改后');
  store.merge([original], false);
  assert.equal(store.items[0].edited, true);
  store.patchText('original', '', true);
  store.merge([original], false);
  assert.equal(store.items[0].recalled, true);
  assert.equal(store.items[0].text, '');
  session.dispose();
});

test('群成员操作校验角色、目标和禁言时长，登录失效回到账号流程', async () => {
  const transport = new FakeTransport(async req => req.url.endsWith('/friend/apply') ?
    json({ code: -101, msg: 'expired' }) : json({ code: 1 }));
  const session = createSession(transport);
  let expired = false;
  const model = new DetailViewModel(session, { id: 'g', type: 2, name: '群', avatarUrl: '' }, () => { expired = true; });
  await model.run('mute', '42');
  model.owner = true;
  await model.run('remove', session.accountId);
  assert.equal(transport.requests.length, 0);
  await model.run('mute', '42');
  assert.deepEqual(JSON.parse(Buffer.from(transport.requests[0].body)), { groupId: 'g', userId: '42', gag: 600 });
  await model.run('apply', '你好');
  assert.equal(expired, true);
  session.dispose();
});

const { articleBlocks } = await import('../entry/src/main/ets/viewmodel/ArticleBlocks.ets');

test('文章只展开 Markdown 云湖图片，保留普通链接、外站和纯文本原文', () => {
  const url = 'https://chat-img2.jwznb.com/a.webp?v=2';
  const tail = '末尾 [链接](' + url + ') ![外部](https://chat-img.jwznb.com.example.org/b.jpg)';
  const body = '标题 ![示例](' + url + ')' + tail;
  assert.deepEqual(articleBlocks(body, 1), [{ text: body, image: '' }]);
  assert.deepEqual(articleBlocks(body, 2), [
    { text: '标题 ', image: '' }, { text: '示例', image: url }, { text: tail, image: '' }
  ]);
});

test('手机号图形验证和发短信使用公开接口，不发送滑块字段', async () => {
  const transport = new FakeTransport(async req => json(req.url.endsWith('/captcha') ?
    { code: 1, data: { id: 'picture', b64s: 'png' } } : { code: 1 }));
  const api = new sdk.SessionFactory(new FakeProvider([transport])).publicApi();
  const picture = await api.userCaptcha.execute();
  const request = { mobile: '13800000000', id: picture.id, code: 'aB23', platform: 'harmonyos' };
  await api.verificationGetVerificationCode.execute(request);
  assert.equal(transport.requests[0].url, 'https://chat-go.jwzhd.com/v1/user/captcha');
  const sms = transport.requests[1];
  assert.equal(sms.url, 'https://chat-go.jwzhd.com/v1/verification/get-verification-code');
  assert.equal(sms.headers.token, undefined);
  assert.deepEqual(JSON.parse(Buffer.from(sms.body).toString()), request);
  api.dispose();
});

test('通讯录全量请求、分组头像和增量 hash', async () => {
  const body = new ProtoWriter();
  body.writeMessage(1, header(1));
  for (const type of [1, 2, 3]) {
    const entry = new ProtoWriter();
    entry.writeString(1, '42');
    entry.writeString(3, 'https://example.org/' + type + '/avatar.png');
    entry.writeString(8, '昵称' + type);
    const group = new ProtoWriter();
    group.writeMessage(2, entry.toBytes());
    group.writeInt32(3, type);
    body.writeMessage(2, group.toBytes());
  }
  body.writeString(3, 'abc');
  const transport = new FakeTransport(async () => ok(body.toBytes()));
  const session = createSession(transport);
  const endpoint = session.api.friend.addressBookList;
  const book = await endpoint.execute({});
  assert.deepEqual([...transport.requests[0].body], [18, 0]);
  assert.equal(transport.requests[0].headers.token, 'token-1');
  assert.deepEqual(book.list.map(group => group.chatType), [1, 2, 3]);
  assert.equal(book.list[1].list[0].nickname, '昵称2');
  assert.equal(book.list[1].list[0].avatarUrl, 'https://example.org/2/avatar.png');
  assert.deepEqual([...endpoint.encodeRequest({ hash: book.hash })], [18, 3, 97, 98, 99]);
  session.dispose();
});

test('推送、补拉和历史插入不触发本地发送定位', () => {
  const store = new MessageStore();
  const items = store.items;
  let sends = 0;
  let live = 0;
  store.onLocalSend = () => sends++;
  store.onLive = () => live++;
  const row = n => ({ msgId: String(n), sequence: n, sendTime: n, senderId: '42', senderType: 1, text: '消息' });
  store.merge([row(2)], false);
  store.push(row(3), 'push_message');
  store.merge([row(3), row(4)], false, true);
  store.merge([row(1)], true);
  assert.equal(store.items, items);
  assert.deepEqual(items.map(item => item.sequence), [1, 2, 3, 4]);
  assert.equal(live, 2);
  assert.equal(sends, 0);
  store.outgoingId = 'local';
  store.beginText('me');
  assert.equal(sends, 1);
});

test('分页去除重叠记录，整页重复停止，保留无标识内容', () => {
  const key = item => item.id;
  const first = [{ id: 'a' }, { id: 'b' }];
  assert.deepEqual(freshRows(first, first, key), []);
  assert.deepEqual(freshRows(first, [{ id: 'b' }, { id: 'c' }, { id: 'c' }, {}], key), [{ id: 'c' }, {}]);
});
