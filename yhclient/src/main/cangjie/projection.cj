package yhwire

let blank = unsafe { LibC.mallocCString("") }
let space = unsafe { LibC.mallocCString(" ") }
let slash = unsafe { LibC.mallocCString("/") }
let seconds = unsafe { LibC.mallocCString(" 秒") }
let labelRecall = unsafe { LibC.mallocCString("撤回了一条消息") }
let labelImage = unsafe { LibC.mallocCString("[图片]") }
let labelFile = unsafe { LibC.mallocCString("[文件] ") }
let labelForm = unsafe { LibC.mallocCString("[表单]") }
let labelArticle = unsafe { LibC.mallocCString("[文章] ") }
let labelSticker = unsafe { LibC.mallocCString("[表情]") }
let labelHint = unsafe { LibC.mallocCString("[提示]") }
let labelVideo = unsafe { LibC.mallocCString("[视频]") }
let labelVoice = unsafe { LibC.mallocCString("[语音]") }
let labelAudio = unsafe { LibC.mallocCString("[语音] ") }
let labelVideoCall = unsafe { LibC.mallocCString("[视频通话]") }
let labelAudioCall = unsafe { LibC.mallocCString("[语音通话]") }
let labelUnknown = unsafe { LibC.mallocCString("[暂不支持的消息]") }

// All handles belong to this call's N-API scope. Zero represents an absent
// value (or empty text), never an ArkTS number. Keep the nested values for
// replies and attachments and reuse their handles in the visible row.
class Projection {
    var hasId = false
    var sequence: Int64 = 0
    var contentType: Int64 = 0
    var editTime: Int64 = 0
    var updateTime: Int64 = 0
    var recallTime: Int64 = 0
    var senderId: Int64 = 0
    var senderType: Int64 = 0
    var senderNickname: Int64 = 0
    var senderAvatarUrl: Int64 = 0
    var name: Int64 = 0
    var text: Int64 = 0
    var parent: Int64 = 0
    var imageUrl: Int64 = 0
    var imageName: Int64 = 0
    var imageWidth: Int64 = 0
    var imageHeight: Int64 = 0
    var fileName: Int64 = 0
    var postTitle: Int64 = 0
    var audioDuration: Int64 = 0
    var tip: Int64 = 0
    var liveStatusText: Int64 = 0
    var content: Int64 = 0
    var instructionInfo: Int64 = 0
    var fileDownloadRecord: Int64 = 0
    var parentId: Int64 = 0

    func alias(r: Reader, obj: Int64, key: CString, handle: Int64, kind: Int64): Unit {
        if (handle == 0) { r.defaultField(obj, key, kind) }
        else { r.put(obj, key, handle, false) }
    }

    func display(ctx: Int64): Int64 {
        let hint = if (tip != 0) { tip } else { liveStatusText }
        unsafe {
            if (recallTime > 0) { return yhJoin(ctx, labelRecall, 0, blank, 0) }
            match (contentType) {
                case 2 => return yhJoin(ctx, labelImage, 0, blank, 0)
                case 4 => return yhJoin(ctx, labelFile, fileName, blank, 0)
                case 5 => return yhJoin(ctx, labelForm, 0, blank, 0)
                case 6 => return yhJoin(ctx, labelArticle, postTitle, blank, 0)
                case 7 => return yhJoin(ctx, labelSticker, 0, blank, 0)
                case 9 =>
                    if (hint != 0) { return hint }
                    if (text != 0) { return text }
                    return yhJoin(ctx, labelHint, 0, blank, 0)
                case 10 => return yhJoin(ctx, labelVideo, 0, blank, 0)
                case 11 =>
                    if (audioDuration == 0) { return yhJoin(ctx, labelVoice, 0, blank, 0) }
                    return yhJoin(ctx, labelAudio, audioDuration, seconds, 0)
                case 12 =>
                    if (hint != 0) { return hint }
                    return yhJoin(ctx, labelVideoCall, 0, blank, 0)
                case 13 =>
                    if (hint != 0) { return hint }
                    return yhJoin(ctx, labelAudioCall, 0, blank, 0)
                case _ =>
                    let body = if (text != 0) { text } else { hint }
                    if (name != 0) { return yhJoin(ctx, slash, name, space, body) }
                    if (body != 0) { return body }
                    return yhJoin(ctx, labelUnknown, 0, blank, 0)
            }
        }
    }

    func finish(r: Reader, obj: Int64): Unit {
        if (recallTime == 0) {
            if (content != 0) { r.put(obj, key_content, content, false) }
            if (parentId != 0) { r.put(obj, key_parentId, parentId, false) }
            if (instructionInfo != 0) { r.put(obj, key_instructionInfo, instructionInfo, false) }
            if (fileDownloadRecord != 0) { r.put(obj, key_fileDownloadRecord, fileDownloadRecord, false) }
        } else {
            parent = 0
        }
        alias(r, obj, key_senderId, senderId, TEXT)
        alias(r, obj, key_senderType, senderType, I32)
        alias(r, obj, key_nickname, if (senderNickname == 0) { senderId } else { senderNickname }, TEXT)
        alias(r, obj, key_avatarUrl, senderAvatarUrl, TEXT)
        alias(r, obj, key_quote, parent, TEXT)
        alias(r, obj, key_imageWidth, imageWidth, I64)
        alias(r, obj, key_imageHeight, imageHeight, I64)
        if ((contentType == 2 || contentType == 7) && recallTime == 0) {
            r.put(obj, key_imageUrl, unsafe { yhImage(r.ctx, imageUrl, imageName) }, false)
        } else {
            r.defaultField(obj, key_imageUrl, TEXT)
        }
        r.put(obj, key_text, display(r.ctx), false)
        if (editTime > updateTime) { updateTime = editTime }
        if (recallTime > updateTime) { updateTime = recallTime }
        r.scalar(obj, key_updateTime, I64, updateTime, 0, false)
        r.scalar(obj, key_edited, FLAG, if (editTime > 0) { 1 } else { 0 }, 0, false)
        r.scalar(obj, key_recalled, FLAG, if (recallTime > 0) { 1 } else { 0 }, 0, false)
        return
    }
}
