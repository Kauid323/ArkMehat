import { asset } from '@kit.AssetStoreKit';
import type { BusinessError } from '@kit.BasicServicesKit';
import { decodeUtf8, encodeUtf8 } from '../protocol/Utf8';

interface SavedLogin {
  accountId: string;
  token: string;
}

// Store the identity and token as one device-local secret so they cannot get out of sync.
function loginKey(): asset.AssetMap {
  const key: asset.AssetMap = new Map();
  key.set(asset.Tag.ALIAS, encodeUtf8('arkmehat.current-login.v1'));
  return key;
}

export async function saveLogin(accountId: string, token: string): Promise<void> {
  const login: SavedLogin = { accountId: accountId, token: token.trim() };
  const record = loginKey();
  record.set(asset.Tag.SECRET, encodeUtf8(JSON.stringify(login)));
  record.set(asset.Tag.ACCESSIBILITY, asset.Accessibility.DEVICE_UNLOCKED);
  record.set(asset.Tag.CONFLICT_RESOLUTION, asset.ConflictResolution.OVERWRITE);
  try {
    await asset.add(record);
  } catch (error) {
    throw new Error('未能保存本机登录信息');
  }
}

export async function readLogin(): Promise<SavedLogin | undefined> {
  const query = loginKey();
  query.set(asset.Tag.RETURN_TYPE, asset.ReturnType.ALL);
  let records: asset.AssetMap[];
  try {
    records = await asset.query(query);
  } catch (error) {
    if ((error as BusinessError).code === asset.ErrorCode.NOT_FOUND) {
      return undefined;
    }
    throw new Error('暂时无法读取安全存储');
  }
  if (records.length === 0) {
    return undefined;
  }
  const secret = records[0].get(asset.Tag.SECRET);
  if (secret instanceof Uint8Array) {
    const login = JSON.parse(decodeUtf8(secret)) as SavedLogin;
    if (typeof login.accountId === 'string' && login.accountId.trim() &&
      typeof login.token === 'string' && login.token.trim()) {
      return login;
    }
  }
  throw new Error('本机登录信息不可用');
}

export async function clearLogin(): Promise<void> {
  try {
    await asset.remove(loginKey());
  } catch (error) {
    if ((error as BusinessError).code !== asset.ErrorCode.NOT_FOUND) {
      throw new Error('未能清除本机登录信息');
    }
  }
}
