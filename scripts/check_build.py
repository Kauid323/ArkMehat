"""Screen the public source tree, HAR members and unsigned HAP before upload."""
import json
import re
import subprocess
import sys
import tarfile
import zipfile
from pathlib import Path


SENSITIVE = re.compile(
    rb'-----BEGIN (?:[A-Z]+ )*PRIVATE KEY-----|gh[pousr]_[\w]{30,}|github_pat_[\w]{30,}'
    rb'|[\'"]?(?:token|password|api[_-]?key|storePassword|keyPassword)[\'"]?\s*[:=]\s*[\'"][^\'"\r\n]{12,}[\'"]'
    rb'|[a-z]:[\\/]+Users[\\/]|/(?:home|Users)/[\w.-]+/', re.I)


def check(name, data):
    if re.search(r'(?i)(?:^|/)(?:local\.properties|\.env(?:\..*)?)$|\.(?:p12|p7b|pem|key|cer|jks)$', name) or SENSITIVE.search(data):
        raise SystemExit(f'Potential credential or local path: {name}')


def check_package_member(name, data):
    if name.lower().endswith('.map'):
        raise SystemExit(f'Source map must not be packaged: {name}')
    check(name, data)


def check_native(names):
    required = {'libyhproto.so', 'libyhwire.so', 'libcangjie-runtime.so',
                'libcangjie-std-core.so', 'libboundscheck.so', 'libc++.so', 'libc++_shared.so'}
    found = {name.split('/')[-1] for name in names if 'libs/arm64-v8a/' in name}
    if required - found:
        raise SystemExit(f'Missing ARM64 libraries: {sorted(required - found)}')


def check_har(path):
    with tarfile.open(path) as archive:
        files = [item for item in archive if item.isfile()]
        if not any(item.name.endswith('/oh-package.json5') for item in files):
            raise SystemExit('Missing HAR package manifest')
        check_native(item.name for item in files)
        for item in files:
            check_package_member(item.name, archive.extractfile(item).read())
    print(f'{path}: {len(files)} files')


def check_hap(path):
    with zipfile.ZipFile(path) as archive:
        check_native(archive.namelist())
        for name in archive.namelist():
            check_package_member(name, archive.read(name))
        app = json.loads(archive.read('module.json'))['app']
    expected = json.loads(Path('AppScope/app.json5').read_text())['app']
    for key in ('bundleName', 'versionCode', 'versionName'):
        if app[key] != expected[key]:
            raise SystemExit(f'Unexpected {key} in HAP')
    for key, api in [('minAPIVersion', 24), ('targetAPIVersion', 26)]:
        print(f'{key}: {app[key]}')
        # HarmonyOS may encode the platform in the high digits (e.g. 60001023).
        if int(app[key]) % 1000 != api:
            raise SystemExit(f'Expected API {api}')
    print(f'{path}: {app["bundleName"]} {app["versionName"]}')


if __name__ == '__main__':
    if len(sys.argv) == 1:
        for name in subprocess.check_output(['git', 'ls-files', '-z']).decode().split('\0'):
            if name:
                check(name, Path(name).read_bytes())
    else:
        har, hap = sys.argv[1:]
        check_har(har)
        check_hap(hap)
