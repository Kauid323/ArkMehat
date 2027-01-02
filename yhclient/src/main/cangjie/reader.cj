package yhwire

// Opaque handles are scoped to a single synchronous N-API call. No JS or input
// buffer reference is retained by the codec after returning to the caller.
foreign {
    func yhObject(ctx: Int64): Int64
    func yhPut(ctx: Int64, obj: Int64, key: CString, value: Int64, repeated: Bool): Bool
    func yhGet(ctx: Int64, obj: Int64, key: CString): Int64
    func yhField(ctx: Int64, obj: Int64, key: CString, kind: Int64, value: Int64, length: Int64, many: Bool): Int64
    func yhJoin(ctx: Int64, prefix: CString, first: Int64, separator: CString, second: Int64): Int64
    func yhImage(ctx: Int64, url: Int64, name: Int64): Int64
    func yhCount(ctx: Int64, value: Int64): Int64
    func yhAt(ctx: Int64, value: Int64, index: Int64): Int64
    func yhNumber(ctx: Int64, value: Int64, flag: Bool): Int64
    func yhReserve(ctx: Int64, size: Int64): CPointer<UInt8>
    func yhText(ctx: Int64, value: Int64, start: Int64, length: Int64): Int64
    func yhShift(ctx: Int64, start: Int64, length: Int64, delta: Int64): Unit
}

let I32: Int64 = 1
let I64: Int64 = 2
let FLAG: Int64 = 3
let TEXT: Int64 = 4
let BYTES: Int64 = 5

class Reader {
    let ctx: Int64
    let data: CPointer<UInt8>
    var pos: Int64 = 0

    init(ctx: Int64, data: CPointer<UInt8>) {
        this.ctx = ctx
        this.data = data
    }

    func varint(limit: Int64): UInt64 {
        var value: UInt64 = 0
        for (shift in 0..64 : 7) {
            if (pos >= limit) { throw Exception("Truncated varint") }
            let b = unsafe { data.read(pos) }
            pos++
            if (shift == 63 && b > 1) { throw Exception("Varint overflow") }
            value = value | (UInt64(b & 127) << shift)
            if (b < 128) { return value }
        }
        throw Exception("Varint overflow")
    }

    func endOf(length: UInt64, limit: Int64): Int64 {
        if (length > UInt64(limit - pos)) { throw Exception("Truncated field") }
        return pos + Int64(length)
    }

    func skip(wire: Int64, limit: Int64): Unit {
        match (wire) {
            case 0 => varint(limit); return
            case 1 => pos = endOf(8, limit)
            case 2 => pos = endOf(varint(limit), limit)
            case 5 => pos = endOf(4, limit)
            case _ => throw Exception("Unsupported wire type")
        }
    }

    var last: Int64 = 0

    func tag(limit: Int64): UInt64 {
        let b = unsafe { data.read(pos) }
        if (b >= 8 && b < 128) {
            pos++
            return UInt64(b)
        }
        let result = varint(limit)
        if (result < 8 || result > 0xffffffff) { throw Exception("Invalid field") }
        return result
    }

    func bound(limit: Int64): Int64 { return endOf(varint(limit), limit) }

    func object(): Int64 {
        let obj = unsafe { yhObject(ctx) }
        if (obj == 0) { throw Exception("Object allocation failed") }
        return obj
    }

    func put(obj: Int64, key: CString, value: Int64, many: Bool): Unit {
        if (value == 0 || unsafe { !yhPut(ctx, obj, key, value, many) }) {
            throw Exception("Invalid property")
        }
    }

    func scalar(obj: Int64, key: CString, kind: Int64, value: Int64, size: Int64, many: Bool): Int64 {
        let handle = unsafe { yhField(ctx, obj, key, kind, value, size, many) }
        if (handle == 0) { throw Exception("Invalid scalar") }
        return handle
    }

    func defaultField(obj: Int64, key: CString, kind: Int64): Unit {
        scalar(obj, key, kind, 0, 0, false)
        return
    }

    func fieldI32(obj: Int64, key: CString, limit: Int64, many: Bool): Int64 {
        last = Int64(Int32(varint(limit)))
        return scalar(obj, key, I32, last, 0, many)
    }

    func fieldI64(obj: Int64, key: CString, limit: Int64, many: Bool): Int64 {
        last = Int64(varint(limit))
        return scalar(obj, key, I64, last, 0, many)
    }

    func fieldFLAG(obj: Int64, key: CString, limit: Int64, many: Bool): Int64 {
        return scalar(obj, key, FLAG, Int64(varint(limit)), 0, many)
    }

    func fieldTEXT(obj: Int64, key: CString, limit: Int64, many: Bool): Int64 {
        let stop = bound(limit)
        last = stop - pos
        let handle = scalar(obj, key, TEXT, pos, last, many)
        pos = stop
        return if (last == 0) { 0 } else { handle }
    }

    func fieldBYTES(obj: Int64, key: CString, limit: Int64, many: Bool): Int64 {
        let stop = bound(limit)
        let handle = scalar(obj, key, BYTES, pos, stop - pos, many)
        pos = stop
        return handle
    }
}
@C
public func yhDecode(ctx: Int64, name: CString, data: CPointer<UInt8>, length: Int64): Int64 {
    try {
        return readRoot(Reader(ctx, data), name.toString(), length)
    } catch (_: Exception) {
        return 0
    }
}
