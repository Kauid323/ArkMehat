#!/usr/bin/env bash
# Run with the API 26 command-line tools and the Linux x64 OHOS Cangjie SDK.
set -eo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
if [[ -z ${CANGJIE_HOME:-} ]]; then
  curl -fsSL --retry 3 --connect-timeout 30 -o sdk.tar.gz 'https://cangjie-lang.cn/v1/files/auth/downLoad?nsId=142267&fileName=cangjie-sdk-linux-x64-ohos-1.2.1.tar.gz&objectKey=6af2ee08e4bd101f57762f7f'
  echo '434bcb7787e14fdb52a59fef342a5c474a7a2443a871cc606980b9795c55baa1  sdk.tar.gz' | sha256sum -c -
  tar -xzf sdk.tar.gz
  export CANGJIE_HOME="$work/cangjie"
fi
# The binary SDK omits the embedding header. Use the exact matching runtime tag.
curl -fsSL --retry 3 -o Cangjie.h https://raw.gitcode.com/Cangjie/cangjie_runtime/raw/v1.2.1/runtime/src/Cangjie.h
echo '644244e3806a48846cf3489112092e17f262159db3acb0c069adbdfac748cd38  Cangjie.h' | sha256sum -c -
native="${OHOS_SDK_HOME:?Set OHOS_SDK_HOME to the OpenHarmony SDK directory}/native"
export PATH="$CANGJIE_HOME/bin:$native/llvm/bin:$PATH"
export LD_LIBRARY_PATH="$CANGJIE_HOME/runtime/lib/linux_x86_64_cjnative:$CANGJIE_HOME/tools/lib:${LD_LIBRARY_PATH:-}"
cjc --version
libdir="$native/sysroot/usr/lib/aarch64-linux-ohos"
runtime="$CANGJIE_HOME/runtime/lib/linux_ohos_aarch64_cjnative"
for obj in crti.o crtn.o; do
  ln -s "$libdir/$obj" "$obj"
done
clang++ --target=aarch64-linux-ohos --sysroot="$native/sysroot" -std=c++17 -O2 -fPIC -shared \
  -fno-exceptions -fno-rtti -nostdlib++ -I. "$root/yhclient/src/main/native/bridge.cpp" \
  -Wl,-soname,libyhproto.so,-z,defs -L"$runtime" -lcangjie-runtime -lace_napi.z -o libyhproto.so
cjc --target=aarch64-linux-ohos --sysroot="$native/sysroot" -B "$native/llvm/bin" \
  -L "$libdir" -L "$work" -lyhproto -O2 --output-type=dylib \
  "$root"/yhclient/src/main/cangjie/*.cj -o libyhwire.so
for lib in libcangjie-runtime.so libcangjie-std-core.so libboundscheck.so; do
  cp "$runtime/$lib" .
done
llvm-nm -D --defined-only libyhwire.so > symbols
for method in yhEncode yhDecode; do grep -w "$method" symbols; done
for lib in *.so; do
  llvm-strip --strip-debug "$lib"
  llvm-readelf -h -d "$lib" > elf.txt
  grep -Eq 'Machine:.*AArch64' elf.txt
  grep -Eq 'Type:.*DYN' elf.txt
  grep NEEDED elf.txt
  while read -r dep; do
    [[ -f "$dep" ]] || { echo "Missing runtime dependency $dep"; exit 1; }
  done < <(sed -nE 's/.*NEEDED.*\[(lib(cangjie[^]]*|boundscheck|yh[^]]*)\.so)\].*/\1/p' elf.txt)
done
out="$root/yhclient/libs/arm64-v8a"
mkdir -p "$out"
cp *.so "$out/"
