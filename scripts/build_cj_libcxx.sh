#!/usr/bin/env bash
# Sourced by build_cangjie.sh inside its temporary build directory.
# Cangjie 1.2.1 targets the OHOS platform's std::__h. The app NDK only
# exports std::__n1. Build the required libc++ components with the platform
# namespace, using the app NDK for the common C++ ABI and unwinder.
curl -fsSL --retry 3 -o libcxx.tar.xz \
  https://github.com/llvm/llvm-project/releases/download/llvmorg-15.0.4/libcxx-15.0.4.src.tar.xz
echo '425160c72644123860dcc5d0e1eef2064cb7c65c19328ab9e0b316dab1fc2af3  libcxx.tar.xz' | sha256sum -c -
src=libcxx-15.0.4.src
tar -xf libcxx.tar.xz "$src/include" "$src/src"
cat > "$src/include/__config_site" <<'HEADER'
#pragma once
#define _LIBCPP_ABI_VERSION 1
#define _LIBCPP_ABI_NAMESPACE __h
#define _LIBCPP_HAS_MUSL_LIBC
#define _LIBCPP_HAS_THREAD_API_PTHREAD
#define _LIBCPP_HAS_NO_VENDOR_AVAILABILITY_ANNOTATIONS
#define _LIBCPP_HAS_NO_LOCALIZATION
#define _LIBCPP_HAS_NO_FILESYSTEM_LIBRARY
#define _LIBCPP_ENABLE_ASSERTIONS_DEFAULT 0
HEADER
shared=$(find "$native" -path '*/aarch64-linux-ohos/libc++_shared.so' -print -quit)
test -n "$shared" || { echo 'Missing arm64 NDK libc++_shared.so'; exit 1; }
cp -L "$shared" .
clang++ --target=aarch64-linux-ohos --sysroot="$native/sysroot" -std=c++20 -O2 -fPIC -shared \
  -nostdinc++ -nostdlib++ -isystem "$src/include" -I"$src/src" -D_LIBCPP_BUILDING_LIBRARY \
  "$src"/src/{algorithm,atomic,charconv,ryu/d2fixed,ryu/d2s,ryu/f2s,chrono,condition_variable,condition_variable_destructor,future,hash,memory,mutex,mutex_destructor,stdexcept,string,system_error,thread,vector,verbose_abort}.cpp \
  -Wl,-soname,libc++.so,-z,defs -L. -lc++_shared -o libc++.so
# Check all C++ imports rather than trusting a matching file name.
llvm-nm -D --undefined-only libcangjie-runtime.so | awk '$1=="U" && $2 ~ /^(_Z|__cxa_)/ {print $2}' | sort -u > imports
llvm-nm -D --defined-only libc++.so libc++_shared.so "$libdir/libc.so" | awk 'NF==3 {print $3}' | sort -u > exports
comm -23 imports exports > missing
if [[ -s missing ]]; then cat missing; exit 1; fi
