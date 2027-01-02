package yhwire

// Protocol field numbers live here. Repeated entries retain wire order.
let schemaStream = Schema([
    Field(1, "msgId", TEXT),
    Field(2, "recvId", TEXT),
    Field(3, "chatId", TEXT),
    Field(4, "delta", TEXT)
])

let schemaMsgInput = Schema([
    Field(1, "chatId", TEXT),
    Field(2, "input", TEXT)
])

let schemaLiveMessage = Schema([
    Field(1, "roomId", TEXT),
    Field(2, "userId", TEXT),
    Field(3, "chatId", TEXT),
    Field(4, "chatType", I32),
    Field(5, "typ", TEXT),
    Field(6, "data", TEXT)
])

let schemaBotBoardMessage = Schema([
    Field(1, "botId", TEXT),
    Field(2, "chatId", TEXT),
    Field(3, "chatType", I32),
    Field(4, "content", TEXT),
    Field(5, "contentType", I32),
    Field(6, "sendTime", I64),
    Field(7, "botNickname", TEXT)
])

let schemaFileSend = Schema([
    Field(1, "userId", TEXT),
    Field(2, "chatId", TEXT),
    Field(3, "chatType", I32),
    Field(4, "typ", TEXT),
    Field(5, "data", TEXT),
    Field(6, "sendDid", TEXT),
    Field(7, "sessionId", TEXT)
])

let schemaRiskWarningMessage = Schema([
    Field(1, "chatId", TEXT),
    Field(2, "chatType", I32),
    Field(3, "content", TEXT)
])

let schemaLiveInviteMessage = Schema([
    Field(1, "roomId", TEXT),
    Field(2, "userId", TEXT),
    Field(3, "chatId", TEXT),
    Field(4, "chatType", I32),
    Field(5, "typ", TEXT),
    Field(6, "token", TEXT),
    Field(7, "avatarUrl", TEXT),
    Field(8, "nickname", TEXT)
])

let schemaCommonMessage = Schema([
    Field(1, "userId", TEXT),
    Field(2, "otherId", TEXT),
    Field(3, "info", TEXT),
    Field(4, "typ", TEXT)
])

let schemaUpdateChatName = Schema([
    Field(1, "chatId", TEXT),
    Field(2, "chatType", I32),
    Field(3, "name", TEXT)
])

let schemaUpdateChatAvatar = Schema([
    Field(1, "chatId", TEXT),
    Field(2, "chatType", I32),
    Field(3, "avatarUrl", TEXT)
])

let schemaHeader = Schema([
    Field(2, "code", I32),
    Field(3, "message", TEXT)
])

let schemaProfile = Schema([
    Field(1, "userId", TEXT),
    Field(2, "nickname", TEXT),
    Field(4, "avatarUrl", TEXT),
    Field(6, "phone", TEXT),
    Field(7, "email", TEXT),
    Field(9, "vip", I32)
])

let schemaProfileResponse = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "user", NESTED, child: schemaProfile)
])

let schemaConversation = Schema([
    Field(1, "chatId", TEXT),
    Field(2, "chatType", I32),
    Field(3, "conversationName", TEXT),
    Field(4, "content", TEXT),
    Field(6, "unreadCount", I64),
    Field(7, "isAt", FLAG),
    Field(9, "avatarUrl", TEXT),
    Field(10, "updateTime", I64),
    Field(11, "noNotify", FLAG),
    Field(12, "msgTime", I64),
    Field(13, "isVip", FLAG),
    Field(15, "chatName", TEXT),
    Field(16, "certificationLevel", I64)
])

let schemaConversations = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "conversations", NESTED, child: schemaConversation, repeated: true),
    Field(3, "total", I64),
    Field(4, "hash", TEXT)
])

let schemaSequence = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "sequence", I64)
])

let schemaContent = Schema([
    Field(1, "text", TEXT, optional: true),
    Field(2, "buttons", TEXT, optional: true),
    Field(3, "imageUrl", TEXT, optional: true),
    Field(4, "fileName", TEXT, optional: true),
    Field(5, "fileUrl", TEXT, optional: true),
    Field(6, "at", TEXT, repeated: true, optional: true),
    Field(7, "formJson", TEXT, optional: true),
    Field(8, "parent", TEXT, optional: true),
    Field(9, "imageName", TEXT, optional: true),
    Field(10, "postId", TEXT, optional: true),
    Field(11, "postTitle", TEXT, optional: true),
    Field(12, "postContent", TEXT, optional: true),
    Field(13, "postContentType", TEXT, optional: true),
    Field(14, "postImageUrl", TEXT, repeated: true, optional: true),
    Field(15, "expressionId", TEXT, optional: true),
    Field(16, "parentImgUrl", TEXT, optional: true),
    Field(17, "parentImgName", TEXT, optional: true),
    Field(18, "fileSize", I64, optional: true),
    Field(19, "videoUrl", TEXT, optional: true),
    Field(20, "videoDuration", I64, optional: true),
    Field(21, "audioUrl", TEXT, optional: true),
    Field(22, "audioDuration", I64, optional: true),
    Field(23, "parentVideoUrl", TEXT, optional: true),
    Field(24, "parentVideoDuration", I64, optional: true),
    Field(25, "stickerId", I64, optional: true),
    Field(26, "stickerPackId", I64, optional: true),
    Field(27, "liveJoinToken", TEXT, optional: true),
    Field(28, "liveInviteUserIds", TEXT, repeated: true, optional: true),
    Field(29, "liveType", TEXT, optional: true),
    Field(30, "liveDuration", I64, optional: true),
    Field(31, "liveStatus", I64, optional: true),
    Field(32, "liveStatusText", TEXT, optional: true),
    Field(33, "imageWidth", I64, optional: true),
    Field(34, "imageHeight", I64, optional: true),
    Field(35, "menu", TEXT, optional: true),
    Field(36, "llmParams", TEXT, optional: true),
    Field(37, "tip", TEXT, optional: true)
])

let schemaThin = Schema([
    Field(1, "header", NESTED, child: schemaHeader)
])

let schemaMessageTagGroup = Schema([
    Field(1, "id", I64),
    Field(2, "groupId", TEXT),
    Field(3, "tag", TEXT),
    Field(4, "color", TEXT)
])

let schemaMessageSender = Schema([
    Field(1, "senderId", TEXT),
    Field(2, "senderType", I32),
    Field(3, "senderNickname", TEXT),
    Field(4, "senderAvatarUrl", TEXT),
    Field(5, "isVip", I64),
    Field(6, "tags", TEXT, repeated: true),
    Field(7, "tagGroups", NESTED, child: schemaMessageTagGroup, repeated: true)
])

let schemaMessageInstruction = Schema([
    Field(1, "id", I64),
    Field(2, "name", TEXT),
    Field(3, "desc", TEXT),
    Field(4, "instructionType", I32)
])

let schemaMessageFileDownloadRecord = Schema([
    Field(1, "deviceId", TEXT),
    Field(2, "downloadPath", TEXT),
    Field(3, "createTime", I64)
])

let schemaMessage = Schema([
    Field(1, "msgId", TEXT),
    Field(2, "sender", NESTED, child: schemaMessageSender),
    Field(3, "position", TEXT),
    Field(4, "contentType", I32),
    Field(5, "content", NESTED, child: schemaContent),
    Field(6, "sendTime", I64),
    Field(7, "instructionInfo", NESTED, child: schemaMessageInstruction),
    Field(8, "recallTime", I64),
    Field(9, "parentId", TEXT, optional: true),
    Field(10, "sequence", I64),
    Field(11, "updateTime", I64),
    Field(12, "editTime", I64),
    Field(13, "fileDownloadRecord", NESTED, child: schemaMessageFileDownloadRecord)
])

let schemaMessages = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "items", NESTED, child: schemaMessage, repeated: true),
    Field(3, "total", I32, optional: true)
])

let schemaPush = Schema([
    Field(1, "msgId", TEXT),
    Field(2, "sender", NESTED, child: schemaMessageSender),
    Field(3, "recvId", TEXT),
    Field(4, "chatId", TEXT),
    Field(5, "chatType", I32),
    Field(6, "content", NESTED, child: schemaContent),
    Field(7, "contentType", I32),
    Field(8, "sendTime", I64),
    Field(9, "instructionInfo", NESTED, child: schemaMessageInstruction),
    Field(10, "recallTime", I64),
    Field(11, "parentId", TEXT, optional: true),
    Field(12, "sequence", I64),
    Field(13, "updateTime", I64),
    Field(14, "editTime", I64)
])

let schemaGroupListMemberUser1 = Schema([
    Field(1, "userId", TEXT),
    Field(2, "nickname", TEXT),
    Field(3, "nicknameId", I64),
    Field(4, "avatarUrl", TEXT),
    Field(5, "avatarId", I64),
    Field(6, "isVip", I64)
])

let schemaGroupListMemberGroupMember = Schema([
    Field(1, "groupId", TEXT),
    Field(2, "user", NESTED, child: schemaGroupListMemberUser1),
    Field(3, "userLevel", I32),
    Field(4, "gag", I64),
    Field(5, "isGagging", I64)
])

let schemaGroupListMemberResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "members", NESTED, child: schemaGroupListMemberGroupMember, repeated: true),
    Field(3, "membersTotal", I64)
])

let schemaGroupInfoAddFriendTagGroup = Schema([
    Field(1, "id", I64),
    Field(2, "groupId", TEXT),
    Field(3, "tag", TEXT),
    Field(4, "color", TEXT)
])

let schemaGroupInfoAddFriendGroup = Schema([
    Field(1, "groupId", TEXT),
    Field(2, "name", TEXT),
    Field(3, "avatarUrl", TEXT),
    Field(4, "avatarId", I64),
    Field(5, "introduction", TEXT),
    Field(6, "headcount", I64),
    Field(7, "createBy", TEXT),
    Field(8, "alwaysAgree", I64),
    Field(9, "myLevel", I64),
    Field(10, "readHistory", I64),
    Field(11, "category", TEXT),
    Field(12, "categoryId", I64),
    Field(13, "private", I32),
    Field(14, "noNotify", I32),
    Field(15, "baId", I64),
    Field(16, "baName", TEXT),
    Field(17, "banId", I64),
    Field(18, "banEndTime", I64),
    Field(19, "isSticky", I64),
    Field(20, "admins", TEXT, repeated: true),
    Field(21, "gag", I64),
    Field(22, "msgTypeLimit", TEXT),
    Field(23, "masterId", TEXT),
    Field(24, "isRecommend", I64),
    Field(25, "isGagging", I64),
    Field(26, "tags", TEXT, repeated: true),
    Field(27, "tagGroups", NESTED, child: schemaGroupInfoAddFriendTagGroup, repeated: true),
    Field(28, "myGroupNickname", TEXT),
    Field(29, "keyword", TEXT),
    Field(30, "hideMember", I64),
    Field(31, "blockFriends", I64),
    Field(32, "autoDeleteMessage", I64),
    Field(33, "stopMemberUploadGroupFile", I64),
    Field(34, "banReason", TEXT)
])

let schemaGroupInfoAddFriendResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "data", NESTED, child: schemaGroupInfoAddFriendGroup)
])

let schemaGroupCreateGroupResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "groupId", TEXT)
])

let schemaGroupBotListBot = Schema([
    Field(1, "botId", TEXT),
    Field(2, "botName", TEXT),
    Field(3, "botNameId", I64),
    Field(4, "botAvatar", TEXT),
    Field(5, "botAvatarId", I64),
    Field(6, "botDescription", TEXT),
    Field(7, "createBy", TEXT),
    Field(8, "createTime", I64),
    Field(9, "headcount", I64),
    Field(10, "private", I32),
    Field(11, "isStop", I64),
    Field(12, "settingJson", TEXT),
    Field(13, "alwaysAgree", I64),
    Field(14, "type", I32),
    Field(15, "noNotify", I32),
    Field(16, "banId", I64),
    Field(17, "banEndTime", I64),
    Field(18, "isSticky", I64),
    Field(19, "delFlag", I64),
    Field(20, "groupLimit", I64),
    Field(21, "isBigModel", I64),
    Field(22, "banReason", TEXT)
])

let schemaGroupBotListInstruction = Schema([
    Field(1, "id", I64),
    Field(2, "botId", TEXT),
    Field(3, "name", TEXT),
    Field(4, "desc", TEXT),
    Field(5, "instructionType", I32),
    Field(6, "hintText", TEXT),
    Field(7, "defaultText", TEXT),
    Field(8, "createTime", I64),
    Field(9, "sort", I64),
    Field(10, "customJson", TEXT),
    Field(11, "botName", TEXT)
])

let schemaGroupBotListMenu = Schema([
    Field(1, "id", I64),
    Field(2, "botId", TEXT),
    Field(3, "menuId", TEXT),
    Field(4, "name", TEXT),
    Field(5, "param", TEXT),
    Field(6, "menuType", I32),
    Field(7, "createTime", I64),
    Field(8, "sort", I64),
    Field(9, "hidden", I64),
    Field(10, "menuAction", I32),
    Field(99, "status", TEXT)
])

let schemaGroupBotListResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "bot", NESTED, child: schemaGroupBotListBot, repeated: true),
    Field(3, "instruction", NESTED, child: schemaGroupBotListInstruction, repeated: true),
    Field(4, "menu", NESTED, child: schemaGroupBotListMenu, repeated: true)
])

let schemaFriendRequestListFriendRequestItem = Schema([
    Field(1, "recvNickname", TEXT),
    Field(2, "recvAvatarUrl", TEXT),
    Field(3, "senderNickname", TEXT),
    Field(4, "senderAvatarUrl", TEXT),
    Field(5, "groupName", TEXT),
    Field(6, "groupAvatarUrl", TEXT),
    Field(7, "senderId", TEXT),
    Field(8, "userId", TEXT),
    Field(9, "chatType", I32),
    Field(10, "typ", I64),
    Field(11, "chatId", TEXT),
    Field(12, "recvId", TEXT),
    Field(13, "agree", I64),
    Field(14, "agreeTime", I64),
    Field(15, "agreeReason", TEXT),
    Field(16, "createTime", I64),
    Field(17, "createTimeText", TEXT),
    Field(18, "requestId", I64),
    Field(19, "botName", TEXT),
    Field(20, "botAvatarUrl", TEXT),
    Field(21, "ignore", I64),
    Field(22, "operatorNickname", TEXT),
    Field(23, "remark", TEXT),
    Field(24, "isVip", I64)
])

let schemaFriendRequestListResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "friendRequests", NESTED, child: schemaFriendRequestListFriendRequestItem, repeated: true),
    Field(3, "total", I64),
    Field(4, "nothandleTotal", I64)
])

let schemaFriendAddressBookListAddressBookInfo = Schema([
    Field(1, "id", TEXT),
    Field(2, "name", TEXT),
    Field(3, "avatarUrl", TEXT),
    Field(4, "isMine", I64),
    Field(5, "noNotify", I64),
    Field(6, "typ", I64),
    Field(7, "isVip", I64),
    Field(8, "nickname", TEXT)
])

let schemaFriendAddressBookListAddressBookItem = Schema([
    Field(1, "title", TEXT),
    Field(2, "list", NESTED, child: schemaFriendAddressBookListAddressBookInfo, repeated: true),
    Field(3, "chatType", I32)
])

let schemaFriendAddressBookListResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "list", NESTED, child: schemaFriendAddressBookListAddressBookItem, repeated: true),
    Field(3, "hash", TEXT)
])

let schemaUserMedalMedal = Schema([
    Field(1, "id", I64),
    Field(2, "name", TEXT),
    Field(3, "desc", TEXT),
    Field(4, "imageUrl", TEXT),
    Field(5, "sort", I64)
])

let schemaUserMedalResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "medal", NESTED, child: schemaUserMedalMedal, repeated: true)
])

let schemaInstructionListData = Schema([
    Field(1, "commandId", I64),
    Field(2, "botId", TEXT),
    Field(3, "commandName", TEXT),
    Field(5, "instructionType", I32),
    Field(7, "commandDefaultText", TEXT),
    Field(10, "commandSettingsJson", TEXT)
])

let schemaInstructionListResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "data", NESTED, child: schemaInstructionListData)
])

let schemaUserClientsClientsInfo = Schema([
    Field(1, "userId", TEXT),
    Field(3, "platform", TEXT),
    Field(4, "deviceId", TEXT),
    Field(5, "loginTimestamp", I64)
])

let schemaUserClientsResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "devices", NESTED, child: schemaUserClientsClientsInfo, repeated: true)
])

let schemaGroupTagMembersUser1 = Schema([
    Field(1, "userId", TEXT),
    Field(2, "nickname", TEXT),
    Field(3, "nicknameId", I64),
    Field(4, "avatarUrl", TEXT),
    Field(5, "avatarId", I64),
    Field(6, "isVip", I64)
])

let schemaGroupTagMembersGroupMember = Schema([
    Field(1, "groupId", TEXT),
    Field(2, "user", NESTED, child: schemaGroupTagMembersUser1),
    Field(3, "userLevel", I32),
    Field(4, "gag", I64),
    Field(5, "isGagging", I64)
])

let schemaGroupTagMembersResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "members", NESTED, child: schemaGroupTagMembersGroupMember, repeated: true),
    Field(3, "membersTotal", I64)
])

let schemaBotJoinGroupListGroup = Schema([
    Field(1, "id", TEXT),
    Field(2, "name", TEXT),
    Field(3, "avatarUrl", TEXT)
])

let schemaBotJoinGroupListResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "group", NESTED, child: schemaBotJoinGroupListGroup, repeated: true),
    Field(3, "total", I32)
])

let schemaBotFollowerListUser = Schema([
    Field(1, "userId", TEXT),
    Field(2, "name", TEXT),
    Field(4, "avatarUrl", TEXT),
    Field(6, "isVip", FLAG)
])

let schemaBotFollowerListResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "user", NESTED, child: schemaBotFollowerListUser, repeated: true),
    Field(3, "total", I32)
])

let schemaBotCreateBotBot = Schema([
    Field(1, "botId", TEXT),
    Field(2, "botName", TEXT),
    Field(3, "botNameId", I64),
    Field(4, "botAvatar", TEXT),
    Field(5, "botAvatarId", I64),
    Field(6, "botDescription", TEXT),
    Field(7, "createBy", TEXT),
    Field(8, "createTime", I64),
    Field(9, "headcount", I64),
    Field(10, "private", I32),
    Field(11, "isStop", I64),
    Field(12, "settingJson", TEXT),
    Field(13, "alwaysAgree", I64),
    Field(14, "type", I32),
    Field(15, "noNotify", I32),
    Field(16, "banId", I64),
    Field(17, "banEndTime", I64),
    Field(18, "isSticky", I64),
    Field(19, "delFlag", I64),
    Field(20, "groupLimit", I64),
    Field(21, "isBigModel", I64),
    Field(22, "banReason", TEXT)
])

let schemaBotCreateBotResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "data", NESTED, child: schemaBotCreateBotBot)
])

let schemaBotBoardBotBoardMessage = Schema([
    Field(1, "botId", TEXT),
    Field(2, "chatId", TEXT),
    Field(3, "chatType", I32),
    Field(4, "content", TEXT),
    Field(5, "contentType", I32),
    Field(6, "sendTime", I64),
    Field(7, "botNickname", TEXT)
])

let schemaBotBoardResult = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "data", NESTED, child: schemaBotBoardBotBoardMessage)
])

let schemaMsgPicListMessageByMidSeqRequest = Schema([
    Field(3, "imageId", I64),
    Field(4, "chatType", I32),
    Field(5, "chatId", TEXT),
    Field(6, "earlierQuantities", I64),
    Field(7, "latestQuantities", I64)
])

let schemaMsgButtonReportRequest = Schema([
    Field(2, "msgId", TEXT),
    Field(3, "chatType", I32),
    Field(4, "chatId", TEXT),
    Field(5, "senderId", TEXT),
    Field(6, "value", TEXT)
])

let schemaPagination = Schema([
    Field(1, "size", I32),
    Field(2, "page", I32)
])

let schemaGroupListMemberRequest = Schema([
    Field(2, "pagination", NESTED, child: schemaPagination),
    Field(3, "groupId", TEXT),
    Field(4, "memberName", TEXT)
])

let schemaGroupInfoAddFriendRequest = Schema([
    Field(2, "keyword", TEXT)
])

let schemaGroupEditGroupRequest = Schema([
    Field(2, "chatId", TEXT),
    Field(3, "name", TEXT),
    Field(4, "introduction", TEXT),
    Field(5, "avatarUrl", TEXT),
    Field(6, "alwaysAgree", I64),
    Field(7, "readHistory", I64),
    Field(8, "category", TEXT),
    Field(9, "categoryId", I64),
    Field(10, "private", I32),
    Field(11, "hideMember", I64),
    Field(12, "blockFriends", I64)
])

let schemaGroupDismissGroupRequest = Schema([
    Field(2, "groupId", TEXT)
])

let schemaGroupCreateGroupRequest = Schema([
    Field(2, "name", TEXT),
    Field(3, "introduction", TEXT),
    Field(4, "avatarUrl", TEXT)
])

let schemaGroupBotListRequest = Schema([
    Field(2, "groupId", TEXT)
])

let schemaFriendRequestListRequest = Schema([
    Field(1, "pagination", NESTED, child: schemaPagination)
])

let schemaFriendAddressBookListRequest = Schema([
    Field(2, "hash", TEXT)
])

let schemaInstructionListRequest = Schema([
    Field(3, "botId", TEXT)
])

let schemaUserEditNicknameRequest = Schema([
    Field(3, "nickname", TEXT)
])

let schemaUserEditAvatarRequest = Schema([
    Field(2, "avatarUrl", TEXT)
])

let schemaGroupTagMembersRequest = Schema([
    Field(2, "pagination", NESTED, child: schemaPagination),
    Field(3, "groupId", TEXT),
    Field(4, "tagId", I64)
])

let schemaBotJoinGroupListRequest = Schema([
    Field(2, "pagination", NESTED, child: schemaPagination),
    Field(3, "botId", TEXT),
    Field(4, "keywords", TEXT)
])

let schemaBotFollowerListRequest = Schema([
    Field(2, "pagination", NESTED, child: schemaPagination),
    Field(3, "botId", TEXT),
    Field(4, "keywords", TEXT)
])

let schemaBotCreateBotRequest = Schema([
    Field(2, "name", TEXT),
    Field(3, "introduction", TEXT),
    Field(4, "avatarUrl", TEXT),
    Field(5, "private", FLAG)
])

let schemaBotBoardRequest = Schema([
    Field(3, "id", TEXT),
    Field(4, "chatType", I32)
])

let schemaConversationRequest = Schema([
    Field(2, "pagination", NESTED, child: schemaPagination),
    Field(3, "hash", TEXT)
])

let schemaMedia = Schema([
    Field(1, "key", TEXT),
    Field(2, "hash", TEXT),
    Field(3, "mime", TEXT),
    Field(5, "height", I64),
    Field(6, "width", I64),
    Field(7, "size", I64),
    Field(8, "key", TEXT),
    Field(9, "extension", TEXT)
])

let schemaSend = Schema([
    Field(2, "msgId", TEXT),
    Field(3, "chatId", TEXT),
    Field(4, "chatType", I32),
    Field(5, "content", NESTED, child: schemaContent),
    Field(6, "contentType", I32),
    Field(7, "instructionId", I64),
    Field(8, "parentId", TEXT),
    Field(9, "attachment", NESTED, child: schemaMedia)
])

let schemaRecall = Schema([
    Field(2, "ids", TEXT, repeated: true),
    Field(3, "chatId", TEXT),
    Field(4, "chatType", I32)
])

let schemaDetailRequest = Schema([
    Field(2, "id", TEXT)
])

let schemaListRequest = Schema([
    Field(2, "size", I32),
    Field(3, "previous", TEXT),
    Field(4, "chatType", I32),
    Field(5, "chatId", TEXT)
])

let schemaBySeq = Schema([
    Field(2, "size", I32),
    Field(3, "sequence", I32),
    Field(4, "chatType", I32),
    Field(5, "chatId", TEXT),
    Field(6, "beforeSize", I32),
    Field(7, "afterSize", I32),
    Field(8, "msgId", TEXT)
])

let schemaMeta = Schema([
    Field(2, "command", TEXT)
])

let schemaAnyPayload = Schema([
    Field(2, "payload", BYTES)
])

let schemaEnvelope = Schema([
    Field(1, "meta", NESTED, child: schemaMeta),
    Field(2, "body", NESTED, child: schemaAnyPayload)
])

let schemaUserAttribute = Schema([
    Field(1, "lastActive", TEXT),
    Field(2, "introduction", TEXT)
])

let schemaRemark = Schema([
    Field(1, "text", TEXT)
])

let schemaUserDetail = Schema([
    Field(1, "id", TEXT),
    Field(2, "name", TEXT),
    Field(4, "avatarUrl", TEXT),
    Field(6, "medals", NESTED, child: schemaUserMedalMedal, repeated: true),
    Field(7, "registered", TEXT),
    Field(11, "onlineDays", I64),
    Field(12, "streak", I64),
    Field(18, "note", NESTED, child: schemaRemark),
    Field(19, "attr", NESTED, child: schemaUserAttribute)
])

let schemaGroupDetail = Schema([
    Field(1, "id", TEXT),
    Field(2, "name", TEXT),
    Field(3, "avatarUrl", TEXT),
    Field(5, "introduction", TEXT),
    Field(6, "members", I64),
    Field(7, "creator", TEXT),
    Field(8, "alwaysAgree", I64),
    Field(9, "level", I64),
    Field(10, "readHistory", I64),
    Field(11, "category", TEXT),
    Field(12, "categoryId", I64),
    Field(13, "private", I64),
    Field(22, "msgTypeLimit", TEXT),
    Field(23, "ownerId", TEXT),
    Field(24, "recommended", I64),
    Field(28, "nickname", TEXT),
    Field(29, "keyword", TEXT),
    Field(30, "hideMember", I64),
    Field(31, "blockFriends", I64),
    Field(32, "autoDeleteMessage", I64),
    Field(33, "stopMemberUploadGroupFile", I64)
])

let schemaBotDetail = Schema([
    Field(1, "id", TEXT),
    Field(2, "name", TEXT),
    Field(4, "avatarUrl", TEXT),
    Field(6, "introduction", TEXT),
    Field(7, "creatorId", TEXT),
    Field(9, "users", I64),
    Field(11, "stopped", FLAG)
])

let schemaUserDetailResponse = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "data", NESTED, child: schemaUserDetail)
])

let schemaGroupDetailResponse = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "data", NESTED, child: schemaGroupDetail)
])

let schemaBotDetailResponse = Schema([
    Field(1, "header", NESTED, child: schemaHeader),
    Field(2, "data", NESTED, child: schemaBotDetail)
])

func lookup(name: String): Schema {
    match (name) {
        case "Stream" => schemaStream
        case "MsgInput" => schemaMsgInput
        case "LiveMessage" => schemaLiveMessage
        case "BotBoardMessage" => schemaBotBoardMessage
        case "FileSend" => schemaFileSend
        case "RiskWarningMessage" => schemaRiskWarningMessage
        case "LiveInviteMessage" => schemaLiveInviteMessage
        case "CommonMessage" => schemaCommonMessage
        case "UpdateChatName" => schemaUpdateChatName
        case "UpdateChatAvatar" => schemaUpdateChatAvatar
        case "ProfileResponse" => schemaProfileResponse
        case "Header" => schemaHeader
        case "Profile" => schemaProfile
        case "Conversation" => schemaConversation
        case "Conversations" => schemaConversations
        case "Sequence" => schemaSequence
        case "Content" => schemaContent
        case "Thin" => schemaThin
        case "MessageTagGroup" => schemaMessageTagGroup
        case "MessageSender" => schemaMessageSender
        case "MessageInstruction" => schemaMessageInstruction
        case "MessageFileDownloadRecord" => schemaMessageFileDownloadRecord
        case "Message" => schemaMessage
        case "Messages" => schemaMessages
        case "Push" => schemaPush
        case "GroupListMemberUser1" => schemaGroupListMemberUser1
        case "GroupListMemberGroupMember" => schemaGroupListMemberGroupMember
        case "GroupListMemberResult" => schemaGroupListMemberResult
        case "GroupInfoAddFriendTagGroup" => schemaGroupInfoAddFriendTagGroup
        case "GroupInfoAddFriendGroup" => schemaGroupInfoAddFriendGroup
        case "GroupInfoAddFriendResult" => schemaGroupInfoAddFriendResult
        case "GroupCreateGroupResult" => schemaGroupCreateGroupResult
        case "GroupBotListBot" => schemaGroupBotListBot
        case "GroupBotListInstruction" => schemaGroupBotListInstruction
        case "GroupBotListMenu" => schemaGroupBotListMenu
        case "GroupBotListResult" => schemaGroupBotListResult
        case "FriendRequestListFriendRequestItem" => schemaFriendRequestListFriendRequestItem
        case "FriendRequestListResult" => schemaFriendRequestListResult
        case "FriendAddressBookListAddressBookInfo" => schemaFriendAddressBookListAddressBookInfo
        case "FriendAddressBookListAddressBookItem" => schemaFriendAddressBookListAddressBookItem
        case "FriendAddressBookListResult" => schemaFriendAddressBookListResult
        case "UserMedalMedal" => schemaUserMedalMedal
        case "UserMedalResult" => schemaUserMedalResult
        case "InstructionListData" => schemaInstructionListData
        case "InstructionListResult" => schemaInstructionListResult
        case "UserClientsClientsInfo" => schemaUserClientsClientsInfo
        case "UserClientsResult" => schemaUserClientsResult
        case "GroupTagMembersUser1" => schemaGroupTagMembersUser1
        case "GroupTagMembersGroupMember" => schemaGroupTagMembersGroupMember
        case "GroupTagMembersResult" => schemaGroupTagMembersResult
        case "BotJoinGroupListGroup" => schemaBotJoinGroupListGroup
        case "BotJoinGroupListResult" => schemaBotJoinGroupListResult
        case "BotFollowerListUser" => schemaBotFollowerListUser
        case "BotFollowerListResult" => schemaBotFollowerListResult
        case "BotCreateBotBot" => schemaBotCreateBotBot
        case "BotCreateBotResult" => schemaBotCreateBotResult
        case "BotBoardBotBoardMessage" => schemaBotBoardBotBoardMessage
        case "BotBoardResult" => schemaBotBoardResult
        case "MsgPicListMessageByMidSeqRequest" => schemaMsgPicListMessageByMidSeqRequest
        case "MsgButtonReportRequest" => schemaMsgButtonReportRequest
        case "GroupListMemberRequest" => schemaGroupListMemberRequest
        case "Pagination" => schemaPagination
        case "GroupInfoAddFriendRequest" => schemaGroupInfoAddFriendRequest
        case "GroupEditGroupRequest" => schemaGroupEditGroupRequest
        case "GroupDismissGroupRequest" => schemaGroupDismissGroupRequest
        case "GroupCreateGroupRequest" => schemaGroupCreateGroupRequest
        case "GroupBotListRequest" => schemaGroupBotListRequest
        case "FriendRequestListRequest" => schemaFriendRequestListRequest
        case "FriendAddressBookListRequest" => schemaFriendAddressBookListRequest
        case "InstructionListRequest" => schemaInstructionListRequest
        case "UserEditNicknameRequest" => schemaUserEditNicknameRequest
        case "UserEditAvatarRequest" => schemaUserEditAvatarRequest
        case "GroupTagMembersRequest" => schemaGroupTagMembersRequest
        case "BotJoinGroupListRequest" => schemaBotJoinGroupListRequest
        case "BotFollowerListRequest" => schemaBotFollowerListRequest
        case "BotCreateBotRequest" => schemaBotCreateBotRequest
        case "BotBoardRequest" => schemaBotBoardRequest
        case "ConversationRequest" => schemaConversationRequest
        case "Media" => schemaMedia
        case "Send" => schemaSend
        case "Recall" => schemaRecall
        case "DetailRequest" => schemaDetailRequest
        case "ListRequest" => schemaListRequest
        case "BySeq" => schemaBySeq
        case "Envelope" => schemaEnvelope
        case "Meta" => schemaMeta
        case "AnyPayload" => schemaAnyPayload
        case "UserAttribute" => schemaUserAttribute
        case "Remark" => schemaRemark
        case "UserDetail" => schemaUserDetail
        case "GroupDetail" => schemaGroupDetail
        case "BotDetail" => schemaBotDetail
        case "UserDetailResponse" => schemaUserDetailResponse
        case "GroupDetailResponse" => schemaGroupDetailResponse
        case "BotDetailResponse" => schemaBotDetailResponse
        case _ => throw Exception("Unknown message")
    }
}
