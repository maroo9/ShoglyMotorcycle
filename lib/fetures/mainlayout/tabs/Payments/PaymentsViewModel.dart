import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../Models/PaymentModel.dart';
import '../../../../Models/representativeModel.dart';
import '../../../../Services/FirebaseServices.dart';

class PaymentsViewModel extends ChangeNotifier {
  final TextEditingController amountController =
  TextEditingController();

  final TextEditingController notesController =
  TextEditingController();

  final GlobalKey<FormState> formKey =
  GlobalKey<FormState>();

  String paymentMethod = "Cash";
  bool isPaid = true;
  bool isSaving = false;
  DateTime selectedDate = DateTime.now();

  final List<String> paymentMethods = const [
    "Cash",
    "Instapay",
    "Wallet",
  ];

  void selectDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void changeDateByDays(int days) {
    selectedDate =
        selectedDate.add(Duration(days: days));

    notifyListeners();
  }

  void selectToday() {
    selectedDate = DateTime.now();
    notifyListeners();
  }

  bool get isSelectedDateToday {
    final now = DateTime.now();

    return selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
  }

  Stream<List<RepresentativeModel>>
  get representativesStream {
    return FirebaseServices.streamRepresentatives();
  }

  Stream<List<PaymentModel>> get paymentsStream {
    return FirebaseServices.streamPayments();
  }

  PaymentModel? paymentForRepresentative(
      RepresentativeModel representative,
      List<PaymentModel> payments, {
        DateTime? date,
      }) {
    final targetDate = date ?? selectedDate;

    for (final payment in payments) {
      if ((payment.representativeId ==
          representative.id ||
          payment.driverId ==
              representative.id) &&
          payment.isSameDay(targetDate)) {
        return payment;
      }
    }

    return null;
  }

  double totalPaid(
      List<PaymentModel> payments, {
        DateTime? date,
      }) {
    final targetDate = date ?? selectedDate;

    return payments
        .where(
          (payment) =>
      payment.isPaid &&
          payment.isSameDay(targetDate),
    )
        .fold<double>(
      0.0,
          (total, payment) =>
      total + payment.amount,
    );
  }

  void preparePayment(PaymentModel? payment) {
    amountController.text =
    payment == null
        ? ""
        : payment.amount.toString();

    notesController.text =
        payment?.notes ?? "";

    paymentMethod =
    payment?.paymentMethod.isNotEmpty == true
        ? payment!.paymentMethod
        : "Cash";

    isPaid =
        payment?.isPaid ?? true;

    notifyListeners();
  }

  void updatePaymentMethod(String? method) {
    if (method == null) return;

    paymentMethod = method;
    notifyListeners();
  }

  void updatePaidStatus(bool value) {
    isPaid = value;
    notifyListeners();
  }

  String _generateDocId(
      String repId,
      DateTime date,
      ) {
    final yyyy = date.year.toString();

    final mm =
    date.month.toString().padLeft(2, '0');

    final dd =
    date.day.toString().padLeft(2, '0');

    return "${repId}_$yyyy-$mm-$dd";
  }

  /// Saves only to the daily "Payments" collection.
  /// Safe to call repeatedly while editing the same day —
  /// it does NOT write to totalincomes anymore.
  Future<bool> savePayment(
      RepresentativeModel representative,
      ) async {
    if (formKey.currentState?.validate() != true) {
      return false;
    }

    isSaving = true;
    notifyListeners();

    final docId =
    _generateDocId(
      representative.id,
      selectedDate,
    );

    final now = DateTime.now();

    final paymentDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      now.hour,
      now.minute,
      now.second,
    );

    final payment = PaymentModel(
      id: docId,
      representativeId:
      representative.id,
      motorcycleId:
      representative.motorcycleId,
      driverId:
      representative.id,
      amount:
      double.tryParse(
        amountController.text.trim(),
      ) ??
          0,
      paymentMethod:
      paymentMethod,
      isPaid:
      isPaid,
      paymentDate:
      Timestamp.fromDate(
        paymentDateTime,
      ),
      notes:
      notesController.text.trim(),
    );

    try {
      // Only touches "Payments" — editable/overwritable all day long.
      await FirebaseServices.addPaymentsTofirestore(payment);

      return true;
    } catch (error) {
      debugPrint(
        "Failed to save payment: $error",
      );

      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  /// Archives the day's payments into "totalincomes" (permanent),
  /// then removes them from "Payments" — done atomically so
  /// totalincomes only ever grows, once per payment, right here.
  Future<bool> resetSelectedDay(
      List<PaymentModel> payments,
      ) async {
    isSaving = true;
    notifyListeners();

    try {
      final targetPayments = payments
          .where(
            (payment) =>
            payment.isSameDay(
              selectedDate,
            ),
      )
          .toList();

      if (targetPayments.isEmpty) {
        return true;
      }

      await FirebaseServices.archiveAndResetDay(
        targetPayments,
      );

      return true;
    } catch (error) {
      debugPrint(
        "Reset failed: $error",
      );

      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  String? amountValidator(
      String? value,
      ) {
    final amount =
    double.tryParse(
      value?.trim() ?? "",
    );

    if (amount == null ||
        amount < 0) {
      return "Enter a valid amount";
    }

    return null;
  }

  @override
  void dispose() {
    amountController.dispose();
    notesController.dispose();
    super.dispose();
  }
}