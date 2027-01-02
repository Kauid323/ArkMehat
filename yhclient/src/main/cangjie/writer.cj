package yhwire

class Writer {
    let ctx: Int64
    var pos: Int64 = 0

    init(ctx: Int64) { this.ctx = ctx }

    func reserve(count: Int64): CPointer<UInt8> {
        let ptr = unsafe { yhReserve(ctx, pos + count) }
        if (ptr.isNull()) { throw Exception("Output buffer allocation failed") }
        return ptr
    }

    func varint(value: UInt64): Unit {
        let ptr = reserve(10)
        var remaining = value
        while (remaining >= 128) {
            unsafe { ptr.write(pos, UInt8(remaining & 127) | 128) }
            remaining = remaining >> 7
            pos++
        }
        unsafe { ptr.write(pos, UInt8(remaining)) }
        pos++
    }

    func fieldI32(tag: UInt64, value: Int64): Unit {
        let number = unsafe { yhNumber(ctx, value, false) }
        if (number < -2147483648 || number > 4294967295) { throw Exception("Invalid int32") }
        varint(tag)
        varint(UInt64(number))
    }

    func fieldI64(tag: UInt64, value: Int64): Unit {
        let number = unsafe { yhNumber(ctx, value, false) }
        if (number == Int64.Min) { throw Exception("Invalid integer") }
        varint(tag)
        varint(UInt64(number))
    }

    func fieldFLAG(tag: UInt64, value: Int64): Unit {
        let number = unsafe { yhNumber(ctx, value, true) }
        if (number == Int64.Min) { throw Exception("Invalid flag") }
        varint(tag)
        varint(UInt64(number))
    }

    func fieldTEXT(tag: UInt64, value: Int64): Unit {
        varint(tag)
        let size = unsafe { yhText(ctx, value, 0, -1) }
        if (size < 0) { throw Exception("Invalid text") }
        varint(UInt64(size))
        reserve(size + 1)
        let written = unsafe { yhText(ctx, value, pos, size) }
        if (written != size) { throw Exception("Invalid UTF-8") }
        pos += size
    }

    func finishChild(prefix: Int64): Unit {
        let size = pos - prefix - 1
        var width: Int64 = 1
        var remaining = size
        while (remaining >= 128) {
            remaining = remaining >> 7
            width++
        }
        if (width > 1) {
            reserve(width - 1)
            unsafe { yhShift(ctx, prefix + 1, size, width - 1) }
        }
        pos = prefix
        varint(UInt64(size))
        pos += size
    }
}
@C
public func yhEncode(ctx: Int64, name: CString, obj: Int64): Int64 {
    try {
        let writer = Writer(ctx)
        writeRoot(writer, name.toString(), obj)
        return writer.pos
    } catch (_: Exception) {
        return -1
    }
}
