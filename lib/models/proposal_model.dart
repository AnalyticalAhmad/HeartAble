
class ProposalModel {
  final String id;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String receiverName;
  final String proposalMessage;
  final String status; // 'Pending' | 'Accepted' | 'Rejected'
  final DateTime createdDate;
  final String profilePicture;
  final String? conversationId;

  ProposalModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.proposalMessage,
    required this.status,
    required this.createdDate,
    required this.profilePicture,
    this.conversationId,
  });

  factory ProposalModel.fromJson(Map<String, dynamic> json) {
    // Determine proposal key source
    final proposalJson = json['proposal'] ?? json;
    
    // Parse sender/receiver user objects if populated
    final senderObj = proposalJson['senderId'];
    final receiverObj = proposalJson['receiverId'];
    
    String sId = '';
    String sName = '';
    if (senderObj is Map) {
      sId = senderObj['_id'] ?? '';
      sName = senderObj['fullName'] ?? '';
    } else {
      sId = senderObj ?? '';
    }

    String rId = '';
    String rName = '';
    if (receiverObj is Map) {
      rId = receiverObj['_id'] ?? '';
      rName = receiverObj['fullName'] ?? '';
    } else {
      rId = receiverObj ?? '';
    }

    return ProposalModel(
      id: proposalJson['_id'] ?? proposalJson['id'] ?? '',
      senderId: sId,
      senderName: sName,
      receiverId: rId,
      receiverName: rName,
      proposalMessage: proposalJson['proposalMessage'] ?? '',
      status: proposalJson['status'] ?? 'Pending',
      createdDate: DateTime.tryParse(proposalJson['createdDate'] ?? '') ?? DateTime.now(),
      profilePicture: json['profilePicture'] ?? '',
      conversationId: json['conversationId'] as String?,
    );
  }
}
