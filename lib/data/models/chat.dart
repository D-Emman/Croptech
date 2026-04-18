class Chat {
  final String id;
  final String farmerId;
  final String businessId;
  final String? orderId;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final double? scamRiskScore;
  final List<String> scamIndicators;
  final bool isFlagged;
  final DateTime createdAt;
  final DateTime updatedAt;

  Chat({
    required this.id,
    required this.farmerId,
    required this.businessId,
    this.orderId,
    this.lastMessage,
    this.lastMessageAt,
    this.scamRiskScore,
    required this.scamIndicators,
    required this.isFlagged,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      farmerId: json['farmerId'],
      businessId: json['businessId'],
      orderId: json['orderId'],
      lastMessage: json['lastMessage'],
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.parse(json['lastMessageAt'])
          : null,
      scamRiskScore: json['scamRiskScore']?.toDouble(),
      scamIndicators: List<String>.from(json['scamIndicators'] ?? []),
      isFlagged: json['isFlagged'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  bool get isHighRisk => scamRiskScore != null && scamRiskScore! > 70;
}

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final String messageType;
  final String? mediaUrl;
  final double? sentimentScore;
  final double? scamRiskScore;
  final bool isSuspicious;
  final DateTime? analyzedAt;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    this.messageType = 'TEXT',
    this.mediaUrl,
    this.sentimentScore,
    this.scamRiskScore,
    required this.isSuspicious,
    this.analyzedAt,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      chatId: json['chatId'],
      senderId: json['senderId'],
      content: json['content'],
      messageType: json['messageType'] ?? 'TEXT',
      mediaUrl: json['mediaUrl'],
      sentimentScore: json['sentimentScore']?.toDouble(),
      scamRiskScore: json['scamRiskScore']?.toDouble(),
      isSuspicious: json['isSuspicious'] ?? false,
      analyzedAt: json['analyzedAt'] != null
          ? DateTime.parse(json['analyzedAt'])
          : null,
      isRead: json['isRead'] ?? false,
      readAt: json['readAt'] != null
          ? DateTime.parse(json['readAt'])
          : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  bool get hasScamRisk => scamRiskScore != null && scamRiskScore! > 50;
}