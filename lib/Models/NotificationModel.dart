import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  String userId;
  String title;
  String body;
  String type;
  String status;
  String? motorcycleId;
  DateTime? createdAt;

  NotificationModel({
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.status,
    this.motorcycleId,
    this.createdAt,
  });

  factory NotificationModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return NotificationModel(
      userId: json["userId"] ?? "",
      title: json["title"] ?? "",
      body: json["body"] ?? "",
      type: json["type"] ?? "",
      status: json["status"] ?? "unread",
      motorcycleId: json["motorcycleId"],
      createdAt: json["createdAt"] is Timestamp
          ? (json["createdAt"] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "userId": userId,
      "title": title,
      "body": body,
      "type": type,
      "status": status,
      "motorcycleId": motorcycleId,
      "createdAt": FieldValue.serverTimestamp(),
    };
  }
}