import 'package:cloud_firestore/cloud_firestore.dart';

class MotorcycleModel {
  final String id;
  final String name;
  final String model;
  final String licenseNumber;
  final String color;
  final String ownerId;
  final String ownerPhone;
  final String ownerNationalId;
  final String? driverId;
  final String imageUrl;
  final String status;
  final Timestamp createdAt;
  final Timestamp subscriptionRenewalDate;
  final String? representativeId;
  final bool isRented;

  MotorcycleModel({
    required this.id,
    required this.name,
    required this.model,
    required this.licenseNumber,
    required this.color,
    required this.ownerId,
    this.ownerPhone = "",
    this.ownerNationalId = "",
    this.driverId,
    required this.imageUrl,
    required this.status,
    required this.createdAt,
    required this.subscriptionRenewalDate,
    this.representativeId,
    this.isRented = false,
  });

  factory MotorcycleModel.fromJson(Map<String, dynamic> json) {
    return MotorcycleModel(
      id: json["id"] ?? "",
      name: json["name"] ?? "",
      model: json["model"] ?? "",
      licenseNumber: json["licenseNumber"] ?? "",
      color: json["color"] ?? "",
      ownerId: json["ownerId"] ?? "",
      ownerPhone: json["ownerPhone"] ?? "",
      ownerNationalId: json["ownerNationalId"] ??
          json["OwnerNationalId"] ??
          json["national_id"] ??
          json["OwnerId"] ??
          "",
      driverId: json["driverId"],
      imageUrl: json["imageUrl"] ?? "",
      status: json["status"] ?? "Available",
      createdAt: json["createdAt"] ?? Timestamp.now(),
      subscriptionRenewalDate: json["subscriptionRenewalDate"] ??
          json["createdAt"] ??
          Timestamp.now(),
      representativeId: json["representativeId"],
      isRented: json["isRented"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "model": model,
      "licenseNumber": licenseNumber,
      "color": color,
      "ownerId": ownerId,
      "ownerPhone": ownerPhone,
      "national_id": ownerNationalId,
      "driverId": driverId,
      "imageUrl": imageUrl,
      "status": status,
      "createdAt": createdAt,
      "subscriptionRenewalDate": subscriptionRenewalDate,
      "representativeId": representativeId,
      "isRented": isRented,
    };
  }
}
