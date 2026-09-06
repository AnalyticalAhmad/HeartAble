class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String messageText;
  final String messageType; // 'Text' | 'Image' | 'Proposal'
  final bool readStatus;
  final DateTime createdDate;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.messageText,
    required this.messageType,
    required this.readStatus,
    required this.createdDate,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'] ?? json['id'] ?? '',
      conversationId: json['conversationId'] ?? '',
      senderId: json['senderId'] ?? '',
      messageText: json['messageText'] ?? '',
      messageType: json['messageType'] ?? 'Text',
      readStatus: json['readStatus'] ?? false,
      createdDate: DateTime.parse(json['createdDate'] ??
          json['createdAt'] ??
          DateTime.now().toIso8601String()),
    );
  }

  MessageModel copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? messageText,
    String? messageType,
    bool? readStatus,
    DateTime? createdDate,
  }) {
    return MessageModel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      messageText: messageText ?? this.messageText,
      messageType: messageType ?? this.messageType,
      readStatus: readStatus ?? this.readStatus,
      createdDate: createdDate ?? this.createdDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'messageText': messageText,
      'messageType': messageType,
      'readStatus': readStatus,
      'createdDate': createdDate.toIso8601String(),
    };
  }
}

class ConversationModel {
  final String id;
  final String lastMessage;
  final DateTime lastMessageTime;
  final String recipientId;
  final String recipientName;
  final String recipientPhoto;
  final String verificationStatus;
  final int unreadCount;
  final String lastMessageSenderId;

  ConversationModel({
    required this.id,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.recipientId,
    required this.recipientName,
    required this.recipientPhoto,
    required this.verificationStatus,
    this.unreadCount = 0,
    this.lastMessageSenderId = '',
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final recipient = json['recipient'] ?? {};
    return ConversationModel(
      id: json['_id'] ?? json['id'] ?? '',
      lastMessage: json['lastMessage'] ?? '',
      lastMessageTime: DateTime.parse(json['lastMessageTime'] ??
          json['updatedAt'] ??
          DateTime.now().toIso8601String()),
      recipientId: recipient['_id'] ?? '',
      recipientName: recipient['fullName'] ?? 'User',
      recipientPhoto: recipient['profilePicture'] ?? '',
      verificationStatus: recipient['verificationStatus'] ?? 'Pending',
      unreadCount: json['unreadCount'] ?? 0,
      lastMessageSenderId: json['lastMessageSenderId']?.toString() ?? '',
    );
  }

  ConversationModel copyWith({
    String? id,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? recipientId,
    String? recipientName,
    String? recipientPhoto,
    String? verificationStatus,
    int? unreadCount,
    String? lastMessageSenderId,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      recipientPhoto: recipientPhoto ?? this.recipientPhoto,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      unreadCount: unreadCount ?? this.unreadCount,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
    );
  }
}
