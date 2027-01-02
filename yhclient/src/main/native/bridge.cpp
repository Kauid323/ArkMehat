#include <napi/native_api.h>
#include <pthread.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "Cangjie.h"

// The codec owns all wire decisions. These functions only translate values
// in the current ArkTS handle scope and manage a per-call output buffer.
struct Call {
    napi_env env;
    uint8_t *input = nullptr;
    size_t length = 0;
    uint8_t *output = nullptr;
    size_t capacity = 0;
    napi_value target = nullptr;
    bool failed = false;
    napi_value empty = nullptr;
    napi_value image = nullptr;
    struct Label { const char *key; napi_value value; } labels[16];
    size_t labelCount = 0;
    ~Call() { free(output); }
};

extern "C" {
napi_value yhObject(Call *c) {
    if (c->target) {
        auto target = c->target;
        c->target = nullptr;
        return target;
    }
    napi_value obj;
    return napi_create_object(c->env, &obj) == napi_ok ? obj : nullptr;
}

bool yhPut(Call *c, napi_value obj, const char *key, napi_value value, bool repeated) {
    auto env = c->env;
    if (!repeated) return napi_set_named_property(env, obj, key, value) == napi_ok;
    napi_value list;
    napi_valuetype type;
    if (napi_get_named_property(env, obj, key, &list) != napi_ok || napi_typeof(env, list, &type) != napi_ok) return false;
    if (type == napi_undefined && (napi_create_array(env, &list) != napi_ok ||
        napi_set_named_property(env, obj, key, list) != napi_ok)) return false;
    uint32_t n;
    return napi_get_array_length(env, list, &n) == napi_ok && napi_set_element(env, list, n, value) == napi_ok;
}

napi_value yhGet(Call *c, napi_value obj, const char *key) {
    napi_value value;
    napi_valuetype type;
    if (napi_get_named_property(c->env, obj, key, &value) != napi_ok || napi_typeof(c->env, value, &type) != napi_ok) {
        c->failed = true;
        return nullptr;
    }
    return type == napi_undefined ? nullptr : value;
}

napi_value yhScalar(Call *c, int64_t kind, int64_t value, int64_t length) {
    auto env = c->env;
    napi_value v;
    if (kind == 0) return napi_create_array(env, &v) == napi_ok ? v : nullptr;
    if (kind == 3) return napi_get_boolean(env, value != 0, &v) == napi_ok ? v : nullptr;
    if (kind < 3) return napi_create_int64(env, value, &v) == napi_ok ? v : nullptr;
    if (value < 0 || length < 0 || size_t(value) > c->length || size_t(length) > c->length - value) return nullptr;
    if (kind == 4) {
        if (!length) {
            if (!c->empty && napi_create_string_utf8(env, "", 0, &c->empty) != napi_ok) return nullptr;
            return c->empty;
        }
        const char *p = length ? reinterpret_cast<char *>(c->input + value) : "";
        return napi_create_string_utf8(env, p, length, &v) == napi_ok ? v : nullptr;
    }
    // Only opaque WebSocket Any.value escapes the input handle scope.
    napi_value buffer;
    void *p;
    if (napi_create_arraybuffer(env, length, &p, &buffer) != napi_ok) return nullptr;
    if (length) memcpy(p, c->input + value, length);
    return napi_create_typedarray(env, napi_uint8_array, length, buffer, 0, &v) == napi_ok ? v : nullptr;
}

napi_value yhField(Call *c, napi_value obj, const char *key, int64_t kind, int64_t value, int64_t length, bool many) {
    napi_value v = yhScalar(c, kind, value, length);
    return v && yhPut(c, obj, key, v, many) ? v : nullptr;
}

// Static display labels and empty strings are shared only within one handle scope.
napi_value yhJoin(Call *c, const char *prefix, napi_value first, const char *separator, napi_value second) {
    auto env = c->env;
    napi_value result;
    size_t head = strlen(prefix), mid = strlen(separator), a = 0, b = 0;
    if (!first && !second) {
        while (head && prefix[head - 1] == ' ') --head;
        for (size_t i = 0; i < c->labelCount; ++i) {
            if (c->labels[i].key == prefix) return c->labels[i].value;
        }
        if (napi_create_string_utf8(env, prefix, head, &result) != napi_ok) return nullptr;
        if (c->labelCount < 16) c->labels[c->labelCount++] = {prefix, result};
        return result;
    }
    if (first && (napi_coerce_to_string(env, first, &first) != napi_ok ||
        napi_get_value_string_utf8(env, first, nullptr, 0, &a) != napi_ok)) return nullptr;
    if (second && napi_get_value_string_utf8(env, second, nullptr, 0, &b) != napi_ok) return nullptr;
    size_t size = head + a + mid + b;
    char *s = static_cast<char *>(malloc(size + 1));
    if (!s) return nullptr;
    memcpy(s, prefix, head);
    bool ok = !first || napi_get_value_string_utf8(env, first, s + head, a + 1, &a) == napi_ok;
    memcpy(s + head + a, separator, mid);
    ok = ok && (!second || napi_get_value_string_utf8(env, second, s + head + a + mid, b + 1, &b) == napi_ok);
    if (!mid) while (size && strchr(" \t\r\n", s[size - 1])) --size;
    ok = ok && napi_create_string_utf8(env, s, size, &result) == napi_ok;
    free(s);
    return ok ? result : nullptr;
}

napi_value yhImage(Call *c, napi_value url, napi_value name) {
    napi_value empty = yhScalar(c, 4, 0, 0), receiver, result;
    napi_value args[] = {url ? url : empty, name ? name : empty};
    if (!c->image || napi_get_undefined(c->env, &receiver) != napi_ok) return nullptr;
    return napi_call_function(c->env, receiver, c->image, 2, args, &result) == napi_ok ? result : nullptr;
}
int64_t yhCount(Call *c, napi_value list) {
    uint32_t n;
    return napi_get_array_length(c->env, list, &n) == napi_ok ? int64_t(n) : -1;
}

napi_value yhAt(Call *c, napi_value list, int64_t i) {
    napi_value v;
    return napi_get_element(c->env, list, i, &v) == napi_ok ? v : nullptr;
}

int64_t yhNumber(Call *c, napi_value v, bool flag) {
    if (flag) {
        bool b;
        return napi_get_value_bool(c->env, v, &b) == napi_ok ? int64_t(b) : INT64_MIN;
    }
    double d;
    if (napi_get_value_double(c->env, v, &d) != napi_ok || !(d >= -9007199254740991. && d <= 9007199254740991.) ||
        double(int64_t(d)) != d) return INT64_MIN;
    return int64_t(d);
}

uint8_t *yhReserve(Call *c, int64_t size) {
    if (size < 0 || size > INT32_MAX) return nullptr;
    if (size_t(size) > c->capacity) {
        size_t cap = c->capacity ? c->capacity : 256;
        while (cap < size_t(size)) cap *= 2;
        auto p = static_cast<uint8_t *>(realloc(c->output, cap));
        if (!p) return nullptr;
        c->output = p;
        c->capacity = cap;
    }
    return c->output;
}

int64_t yhText(Call *c, napi_value v, int64_t start, int64_t length) {
    size_t n;
    char *p = length < 0 ? nullptr : reinterpret_cast<char *>(c->output + start);
    return napi_get_value_string_utf8(c->env, v, p, length + 1, &n) == napi_ok ? int64_t(n) : -1;
}

void yhShift(Call *c, int64_t start, int64_t length, int64_t delta) {
    memmove(c->output + start + delta, c->output + start, length);
}
}

using Encode = int64_t (*)(Call *, const char *, napi_value);
using Decode = napi_value (*)(Call *, const char *, uint8_t *, int64_t);
static Encode encode;
static Decode decode;
static pthread_once_t once = PTHREAD_ONCE_INIT;

// Register N-API before opening the CJ dependency tree. Keep the runtime
// loaded for the process lifetime and preserve the loader's first failure.
static char loadError[512];
static void LoadCodec() {
    void *runtime = dlopen("libcangjie-runtime.so", RTLD_NOW | RTLD_LOCAL);
    if (!runtime) {
        const char *detail = dlerror();
        snprintf(loadError, sizeof(loadError), "libcangjie-runtime.so: %s", detail ? detail : "dlopen failed");
        return;
    }
    auto init = reinterpret_cast<decltype(&InitCJRuntime)>(dlsym(runtime, "InitCJRuntime"));
    auto load = reinterpret_cast<decltype(&LoadCJLibraryWithInit)>(dlsym(runtime, "LoadCJLibraryWithInit"));
    auto find = reinterpret_cast<decltype(&FindCJSymbol)>(dlsym(runtime, "FindCJSymbol"));
    if (!init || !load || !find) {
        snprintf(loadError, sizeof(loadError), "Missing Cangjie runtime API");
        return;
    }
    RuntimeParam param{};
    int status = init(&param);
    if (status != E_OK) {
        snprintf(loadError, sizeof(loadError), "InitCJRuntime: %d", status);
        return;
    }
    const char *lib = "libyhwire.so";
    status = load(lib);
    if (status != E_OK) {
        const char *detail = dlerror();
        snprintf(loadError, sizeof(loadError), "libyhwire.so: %d %s", status, detail ? detail : "");
        return;
    }
    encode = reinterpret_cast<Encode>(find(lib, "yhEncode"));
    decode = reinterpret_cast<Decode>(find(lib, "yhDecode"));
    if (!encode || !decode) snprintf(loadError, sizeof(loadError), "Missing yhEncode/yhDecode");
}

static napi_value Fail(napi_env env, const char *message) {
    bool pending = false;
    napi_is_exception_pending(env, &pending);
    if (!pending) napi_throw_error(env, nullptr, message);
    return nullptr;
}

static napi_value Invoke(napi_env env, napi_callback_info info) {
    pthread_once(&once, LoadCodec);
    if (!encode || !decode) return Fail(env, loadError);
    size_t argc = 4, n;
    napi_value args[4];
    void *mode;
    char name[96];
    if (napi_get_cb_info(env, info, &argc, args, nullptr, &mode) != napi_ok || argc < 2 ||
        napi_get_value_string_utf8(env, args[0], name, sizeof(name), &n) != napi_ok) return Fail(env, "Invalid schema");
    Call call{env};
    napi_value result, buffer;
    void *data;
    if (mode) {
        napi_typedarray_type type;
        size_t offset;
        if (napi_get_typedarray_info(env, args[1], &type, &call.length, &data, &buffer, &offset) != napi_ok ||
            type != napi_uint8_array || (call.length && !data)) return Fail(env, "Expected Uint8Array");
        napi_valuetype targetType;
        if (argc >= 3 && napi_typeof(env, args[2], &targetType) == napi_ok && targetType == napi_object) {
            call.target = args[2];
        }
        if (argc == 4) call.image = args[3];
        call.input = static_cast<uint8_t *>(data);
        result = decode(&call, name, call.input, call.length);
        return result ? result : Fail(env, "Invalid Protobuf response");
    }
    int64_t size = encode(&call, name, args[1]);
    if (size < 0 || call.failed || size_t(size) > call.capacity ||
        napi_create_arraybuffer(env, size, &data, &buffer) != napi_ok) return Fail(env, "Invalid Protobuf request");
    if (size) memcpy(data, call.output, size);
    return napi_create_typedarray(env, napi_uint8_array, size, buffer, 0, &result) == napi_ok ? result : Fail(env, "Buffer allocation failed");
}

static napi_value Init(napi_env env, napi_value exports) {
    napi_property_descriptor methods[] = {
        {"encode", nullptr, Invoke, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"decode", nullptr, Invoke, nullptr, nullptr, nullptr, napi_default, &once}
    };
    return napi_define_properties(env, exports, 2, methods) == napi_ok ? exports : nullptr;
}

static napi_module module = {1, 0, nullptr, Init, "yhproto", nullptr, {nullptr}};
extern "C" __attribute__((constructor)) void RegisterYhProto() { napi_module_register(&module); }
