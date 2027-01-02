package yhwire

// Opaque handles are scoped to a single synchronous N-API call. No JS or input
// buffer reference is retained by the codec after returning to the caller.
foreign {
    func yhObject(ctx: Int64): Int64
    func yhPut(ctx: Int64, obj: Int64, key: CString, value: Int64, repeated: Bool): Bool
    func yhGet(ctx: Int64, obj: Int64, key: CString): Int64
    func yhScalar(ctx: Int64, kind: Int64, value: Int64, length: Int64): Int64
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
let NESTED: Int64 = 6

class Field {
    let number: Int64
    var mask: UInt64 = 0
    let key: CString
    let kind: Int64
    let child: ?Schema
    let repeated: Bool
    let optional: Bool

    init(number: Int64, key: String, kind: Int64, child!: ?Schema = None,
         repeated!: Bool = false, optional!: Bool = false) {
        this.number = number
        // Interned once for the lifetime of the static schema table.
        this.key = unsafe { LibC.mallocCString(key) }
        this.kind = kind
        this.child = child
        this.repeated = repeated
        this.optional = optional
    }
}

class Schema {
    let fields: Array<Field>
    let byNumber: Array<?Field>

    init(fields: Array<Field>) {
        this.fields = fields
        let index = Array<?Field>(fields[fields.size - 1].number + 1, repeat: None)
        var bit: UInt64 = 1
        for (field in fields) {
            field.mask = bit
            bit = bit << 1
            index[field.number] = field
        }
        byNumber = index
    }
}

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

    func readField(f: Field, limit: Int64): Int64 {
        if (f.kind < TEXT) {
            let raw = varint(limit)
            var value = Int64(raw)
            if (f.kind == I32) { value = Int64(Int32(raw)) }
            return unsafe { yhScalar(ctx, f.kind, value, 0) }
        }
        let stop = endOf(varint(limit), limit)
        if (let Some(child) <- f.child) { return message(child, stop) }
        let start = pos
        pos = stop
        return unsafe { yhScalar(ctx, f.kind, start, stop - start) }
    }

    func message(schema: Schema, limit: Int64): Int64 {
        let obj = unsafe { yhObject(ctx) }
        if (obj == 0) { throw Exception("Object allocation failed") }
        var seen: UInt64 = 0
        while (pos < limit) {
            let tag = varint(limit)
            if (tag < 8 || tag > 0xffffffff) { throw Exception("Invalid field") }
            let number = Int64(tag >> 3)
            let wire = Int64(tag & 7)
            if (number < schema.byNumber.size) {
                if (let Some(f) <- schema.byNumber[number]) {
                    if ((wire == 2 && f.kind >= TEXT) || (wire == 0 && f.kind < TEXT)) {
                        let value = readField(f, limit)
                        if (value == 0 || unsafe { !yhPut(ctx, obj, f.key, value, f.repeated) }) {
                            throw Exception("Invalid field value")
                        }
                        seen = seen | f.mask
                        continue
                    }
                }
            }
            skip(wire, limit)
        }
        for (f in schema.fields) {
            if (f.optional || (seen & f.mask) != 0 || (f.kind == NESTED && !f.repeated)) {
                continue
            }
            let kind = if (f.repeated) { 0 } else { f.kind }
            let value = unsafe { yhScalar(ctx, kind, 0, 0) }
            if (value == 0 || unsafe { !yhPut(ctx, obj, f.key, value, false) }) {
                throw Exception("Invalid default")
            }
        }
        return obj
    }
}

@C
public func yhDecode(ctx: Int64, name: CString, data: CPointer<UInt8>, length: Int64): Int64 {
    try {
        return Reader(ctx, data).message(lookup(name.toString()), length)
    } catch (_: Exception) {
        return 0
    }
}
