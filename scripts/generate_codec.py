"""Compile the wire table to typed Cangjie tag switches and straight-line writers."""
from pathlib import Path
from sys import argv

source = Path(argv[1]).read_text(encoding='utf8')
schemas = {}
for block in source.strip().split('\n\n'):
    name, *rows = block.splitlines()
    schemas[name] = [row.split() for row in rows]

scalars = {'I32', 'I64', 'FLAG', 'TEXT', 'BYTES'}
writers = {n for n in schemas if n.endswith('Request')} | {'BySeq', 'Send', 'Recall'}
for name in list(writers):
    writers.update(t.rstrip('*?') for _, _, t in schemas[name] if t.rstrip('*?') not in scalars)
readers = (schemas.keys() - writers) | {'Content'}
# These fields feed the flattened ChatMessage directly, without reading JS properties.
tracked = {
    'MessageSender': {'senderId', 'senderType', 'senderNickname', 'senderAvatarUrl'},
    'Content': {'text', 'parent', 'imageUrl', 'imageName', 'imageWidth', 'imageHeight',
                'fileName', 'postTitle', 'audioDuration', 'tip', 'liveStatusText'},
    'MessageInstruction': {'name'},
}
messages = {'Message', 'Push'}
metadata = {'recallTime', 'editTime', 'updateTime'}
keys = {key for fields in schemas.values() for _, key, _ in fields}
keys.update('messages nickname avatarUrl quote edited recalled'.split())
print('package yhwire\n')
for key in sorted(keys):
    print(f'let key_{key} = unsafe {{ LibC.mallocCString("{key}") }}')


def reader(name, fields):
    extra = ', row: Projection' if name in tracked else ''
    print(f'func read{name}(r: Reader, limit: Int64{extra}): Int64 {{')
    print('    let obj = r.object()')
    if name in messages:
        print('    let row = Projection()')
    defaults = []
    cases = []
    for number, key, spec in fields:
        kind = spec.rstrip('*?')
        many = '*' in spec
        output = 'messages' if name == 'Messages' and key == 'items' else key
        tag = int(number) * 8 + (0 if kind in ('I32', 'I64', 'FLAG') else 2)
        lines = [f'            case {tag} =>']
        if name in messages and key in metadata:
            lines.append(f'row.{key} = Int64(r.varint(limit))')
        else:
            if kind not in scalars:
                arg = ', row' if kind in tracked else ''
                lines.append(f'let child = read{kind}(r, r.bound(limit){arg})')
                put = f'r.put(obj, key_{output}, child, {str(many).lower()})'
                if name in messages and key != 'sender':
                    put = f'row.{key} = child'
                lines.append(f'if (child != 0) {{ {put} }}' if kind == 'Message' else put)
            else:
                call = f'r.field{kind}(obj, key_{output}, limit, {str(many).lower()})'
                if key in tracked.get(name, set()) or (name in messages and key == 'parentId'):
                    call = f'row.{key} = ' + call
                if name in messages and key in ('contentType', 'sequence', 'msgId'):
                    lines.append(call)
                    lines.append('row.hasId = r.last != 0' if key == 'msgId' else f'row.{key} = r.last')
                else:
                    lines.append(call)
                    if key == 'audioDuration' and name == 'Content':
                        lines.append('if (r.last == 0) { row.audioDuration = 0 }')
            if '?' not in spec and (many or kind in scalars):
                bit = 1 << len(defaults)
                lines.append(f'seen = seen | {bit}')
                default = '0' if many else kind
                defaults.append(f'    if ((seen & {bit}) == 0) {{ r.defaultField(obj, key_{output}, {default}) }}')
        cases.append(lines[0] + '\n' + '\n'.join('                ' + x for x in lines[1:]))
    if defaults:
        print('    var seen: UInt64 = 0')
    print('    while (r.pos < limit) {\n        let tag = r.tag(limit)\n        match (tag) {')
    print('\n'.join(cases))
    print('            case _ => r.skip(Int64(tag & 7), limit)\n        }\n    }')
    if name == 'Message':
        print('    if (!row.hasId && row.sequence == 0) { return 0 }')
    print('\n'.join(defaults))
    if name in messages:
        if name == 'Push':
            print('    r.defaultField(obj, key_position, TEXT)')
        print('    row.finish(r, obj)')
    print('    return obj\n}\n')


def writer(name, fields):
    print(f'func write{name}(w: Writer, obj: Int64): Unit {{')
    for number, key, spec in fields:
        kind = spec.rstrip('*?')
        tag = int(number) * 8 + (2 if kind == 'TEXT' or kind not in scalars else 0)
        print(f'    let v{number} = unsafe {{ yhGet(w.ctx, obj, key_{key}) }}')
        print(f'    if (v{number} != 0) {{')
        if kind not in scalars:
            print(f'        w.varint({tag})\n        let prefix = w.pos\n        w.pos++')
            print(f'        write{kind}(w, v{number})\n        w.finishChild(prefix)')
        elif '*' in spec:
            print(f'        let count = unsafe {{ yhCount(w.ctx, v{number}) }}')
            print('        if (count < 0) { throw Exception("Invalid array") }')
            print(f'        for (i in 0..count) {{ w.field{kind}({tag}, unsafe {{ yhAt(w.ctx, v{number}, i) }}) }}')
        else:
            print(f'        w.field{kind}({tag}, v{number})')
        print('    }')
    print('}\n')


for name, fields in schemas.items():
    if name in readers:
        reader(name, fields)
    if name in writers:
        writer(name, fields)
print('func readRoot(r: Reader, name: String, limit: Int64): Int64 {\n    match (name) {')
for name in sorted(readers - tracked.keys()):
    print(f'        case "{name}" => read{name}(r, limit)')
print('        case _ => throw Exception("Unknown response")\n    }\n}')
print('func writeRoot(w: Writer, name: String, obj: Int64): Unit {\n    match (name) {')
for name in sorted(writers):
    print(f'        case "{name}" => write{name}(w, obj)')
print('        case _ => throw Exception("Unknown request")\n    }\n}')
