import 'package:cloud_firestore/cloud_firestore.dart'; // If using Firestore

class MotorcycleIncomeRecordModel {
  final String id;
  final String motorcycleId;
  final String representativeId;
  final double TOTAL;
  final DateTime date;
  final String note; // e.g., "Daily Reset Archive"

  const MotorcycleIncomeRecordModel({
    required this.id,
    required this.motorcycleId,
    required this.representativeId,
    required this.date,
    this.note = '',
    required this.TOTAL,
  });

  factory MotorcycleIncomeRecordModel.fromjson(Map<String, dynamic> map, String docId) {
    return MotorcycleIncomeRecordModel(
      id: docId,
      motorcycleId: map['motorcycleId'] ?? '',
      representativeId: map['representativeId'] ?? '',
      date: _dateFrom(map['date']),
      note: map['note'] ?? '',
      TOTAL: (map['TOTAL'] as num?)?.toDouble() ?? 0.0,

    );
  }

  Map<String, dynamic> tojson() {
    return {
      'motorcycleId': motorcycleId,
      'representativeId': representativeId,
      'date': Timestamp.fromDate(date),
      'note': note,
      'TOTAL': TOTAL,
    };
  }

  static DateTime _dateFrom(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }
}