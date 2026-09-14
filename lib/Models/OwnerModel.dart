import 'package:cloud_firestore/cloud_firestore.dart';

class OwnerModel {
  final String id;
  final String name;
  final String phone;
  final String OwnerNationalId;
  final Timestamp DateofJoin;
  final int numberofVehicles;

  OwnerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.OwnerNationalId,
    required this.DateofJoin,
    required this.numberofVehicles,

  });

  factory OwnerModel.fromJson(Map<String, dynamic> json) {
    return OwnerModel(
      id: json["id"] ?? "",
      name: json["name"] ?? "",
      phone: json["phone"] ?? "",
      OwnerNationalId: json["OwnerNationalId"] ??
          json["national_id"] ??
          json["OwnerId"] ??
          "",
      DateofJoin: json["DateofJoin"] ?? Timestamp.now(),
      numberofVehicles: json["numberofVehicles"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "phone": phone,
      "OwnerNationalId": OwnerNationalId,
      "national_id": OwnerNationalId,
      "DateofJoin": DateofJoin,
      "numberofVehicles": numberofVehicles,
    };
  }

 
}
