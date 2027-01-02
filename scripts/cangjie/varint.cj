package varint

// Number of bytes needed for a Protobuf unsigned varint.
public func encodedSize(value: UInt64): Int64 {
    var remaining = value
    var size: Int64 = 1
    while (remaining >= 128) {
        remaining = remaining >> 7
        size++
    }
    return size
}
