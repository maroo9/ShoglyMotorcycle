import 'package:cloud_firestore/cloud_firestore.dart';

class DebtRepayment {
  final String id;
  final double amount;
  final DateTime date;
  final String note;

  const DebtRepayment({required this.id, required this.amount, required this.date, this.note = ''});

  factory DebtRepayment.fromJson(Map<String, dynamic> json) => DebtRepayment(
        id: json['id'] ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        date: json['date'] is Timestamp ? (json['date'] as Timestamp).toDate() : DateTime.now(),
        note: json['note'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'date': Timestamp.fromDate(date),
        'note': note,
      };
}

class DebtModel {
  final String id;
  final String personName;
  final String? representativeId;
  final double originalAmount;
  final DateTime date;
  final String note;
  final List<DebtRepayment> repayments;

  const DebtModel({
    required this.id,
    required this.personName,
    this.representativeId,
    required this.originalAmount,
    required this.date,
    this.note = '',
    this.repayments = const [],
  });

  double get repaidAmount => repayments.fold(0, (total, item) => total + item.amount);
  double get remainingAmount => (originalAmount - repaidAmount).clamp(0, originalAmount).toDouble();
  bool get isPaid => remainingAmount <= 0.001;

  factory DebtModel.fromJson(Map<String, dynamic> json) => DebtModel(
        id: json['id'] ?? '',
        personName: json['personName'] ?? '',
        representativeId: json['representativeId'],
        originalAmount: (json['originalAmount'] as num?)?.toDouble() ?? 0,
        date: json['date'] is Timestamp ? (json['date'] as Timestamp).toDate() : DateTime.now(),
        note: json['note'] ?? '',
        repayments: ((json['repayments'] as List?) ?? [])
            .whereType<Map>()
            .map((item) => DebtRepayment.fromJson(Map<String, dynamic>.from(item)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'personName': personName,
        'representativeId': representativeId,
        'originalAmount': originalAmount,
        'date': Timestamp.fromDate(date),
        'note': note,
        'repayments': repayments.map((item) => item.toJson()).toList(),
      };
}
////llll