// lib/src/models/notification_model.dart

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime? timestamp;
  final bool isRead;
  final Map<String, dynamic>? referralData; // ✅ store related referral info

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.timestamp,
    this.isRead = false,
    this.referralData,
  });

  // ✅ Create from JSON (e.g., from API or database)
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'])
          : null,
      isRead: json['isRead'] == 1 || json['isRead'] == true,
      referralData: json['referralData'] != null
          ? Map<String, dynamic>.from(json['referralData'])
          : null,
    );
  }

  // ✅ Convert to JSON (for saving to SQLite or sending to API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'timestamp': timestamp?.toIso8601String(),
      'isRead': isRead,
      'referralData': referralData,
    };
  }

  // ✅ Copy with changes (useful for marking as read)
  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    DateTime? timestamp,
    bool? isRead,
    Map<String, dynamic>? referralData,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      referralData: referralData ?? this.referralData,
    );
  }
}
