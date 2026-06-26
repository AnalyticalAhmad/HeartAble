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
      createdDate: DateTime.parse(json['createdDate'] ?? json['createdAt'] ?? DateTime.now().toIso8601String()),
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

  ConversationModel({
    required this.id,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.recipientId,
    required this.recipientName,
    required this.recipientPhoto,
    required this.verificationStatus,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final recipient = json['recipient'] ?? {};
    return ConversationModel(
      id: json['_id'] ?? json['id'] ?? '',
      lastMessage: json['lastMessage'] ?? '',
      lastMessageTime: DateTime.parse(json['lastMessageTime'] ?? json['updatedAt'] ?? DateTime.now().toIso8601String()),
      recipientId: recipient['_id'] ?? '',
      recipientName: recipient['fullName'] ?? 'User',
      recipientPhoto: recipient['profilePicture'] ?? '',
      verificationStatus: recipient['verificationStatus'] ?? 'Pending',
    );
  }
}
