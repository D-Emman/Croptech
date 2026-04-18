class AppNotification {
  final String id;
  final String userId;
  final String type;
  final String title;
  final String message;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.data,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      userId: json['userId'],
      type: json['type'],
      title: json['title'],
      message: json['message'],
      data: json['data'],
      isRead: json['isRead'] ?? false,
      readAt: json['readAt'] != null
          ? DateTime.parse(json['readAt'])
          : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  bool get isScamAlert => type == 'SCAM_ALERT';
  bool get isOrderNotification => type == 'ORDER';
  bool get isChatNotification => type == 'CHAT';
  bool get isSystemNotification => type == 'SYSTEM';
}

class ScamReport {
  final String id;
  final String reporterId;
  final String reportedUserId;
  final String? reportedProduceId;
  final String? reportedOrderId;
  final String reason;
  final String description;
  final List<String> evidence;
  final String status;
  final String severity;
  final String? investigatorId;
  final String? investigationNotes;
  final String? resolution;
  final DateTime? resolvedAt;
  final Map<String, dynamic>? scamAnalysis;
  final double? riskScore;
  final DateTime createdAt;
  final DateTime updatedAt;

  ScamReport({
    required this.id,
    required this.reporterId,
    required this.reportedUserId,
    this.reportedProduceId,
    this.reportedOrderId,
    required this.reason,
    required this.description,
    required this.evidence,
    required this.status,
    required this.severity,
    this.investigatorId,
    this.investigationNotes,
    this.resolution,
    this.resolvedAt,
    this.scamAnalysis,
    this.riskScore,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ScamReport.fromJson(Map<String, dynamic> json) {
    return ScamReport(
      id: json['id'],
      reporterId: json['reporterId'],
      reportedUserId: json['reportedUserId'],
      reportedProduceId: json['reportedProduceId'],
      reportedOrderId: json['reportedOrderId'],
      reason: json['reason'],
      description: json['description'],
      evidence: List<String>.from(json['evidence'] ?? []),
      status: json['status'] ?? 'PENDING',
      severity: json['severity'] ?? 'MEDIUM',
      investigatorId: json['investigatorId'],
      investigationNotes: json['investigationNotes'],
      resolution: json['resolution'],
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.parse(json['resolvedAt'])
          : null,
      scamAnalysis: json['scamAnalysis'],
      riskScore: json['riskScore']?.toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  bool get isPending => status == 'PENDING';
  bool get isInvestigating => status == 'INVESTIGATING';
  bool get isResolved => status == 'RESOLVED';
  bool get isDismissed => status == 'DISMISSED';
  bool get isHighSeverity => severity == 'HIGH' || severity == 'CRITICAL';
}