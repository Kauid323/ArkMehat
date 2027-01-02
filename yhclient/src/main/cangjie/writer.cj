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

    func writeField(f: Field, value: Int64): Unit {
        if (f.kind < TEXT) {
            let number = unsafe { yhNumber(ctx, value, f.kind == FLAG) }
            if (number == Int64.Min || (f.kind == I32 && (number < -2147483648 || number > 4294967295))) {
                throw Exception("Invalid integer")
            }
            varint(UInt64(f.number * 8))
            varint(UInt64(number))
            return
        }
        varint(UInt64(f.number * 8 + 2))
        if (let Some(child) <- f.child) {
            // Most children fit in one byte of length. Only move a larger child once.
            let prefix = pos
            pos++
            message(child, value)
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
        } else {
            let size = unsafe { yhText(ctx, value, 0, -1) }
            if (size < 0) { throw Exception("Invalid text") }
            varint(UInt64(size))
            reserve(size + 1)
            let written = unsafe { yhText(ctx, value, pos, size) }
            if (written != size) { throw Exception("Invalid UTF-8") }
            pos += size
        }
    }

    func message(schema: Schema, obj: Int64): Unit {
        for (f in schema.fields) {
            let value = unsafe { yhGet(ctx, obj, f.key) }
            if (value == 0) { continue }
            if (f.repeated) {
                let count = unsafe { yhCount(ctx, value) }
                if (count < 0) { throw Exception("Invalid repeated field") }
                for (i in 0..count) {
                    let item = unsafe { yhAt(ctx, value, i) }
                    if (item == 0) { throw Exception("Missing item") }
                    writeField(f, item)
                }
            } else {
                writeField(f, value)
            }
        }
    }
}

@C
public func yhEncode(ctx: Int64, name: CString, obj: Int64): Int64 {
    try {
        let writer = Writer(ctx)
        writer.message(lookup(name.toString()), obj)
        return writer.pos
    } catch (_: Exception) {
        return -1
    }
}
