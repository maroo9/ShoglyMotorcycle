import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../Models/MotorcycleModel.dart';
import '../../../../Models/PaymentModel.dart';
import '../../../../Models/representativeModel.dart';
import '../../../../Services/FirebaseServices.dart';

class MotorcyclesViewModel extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController modelController = TextEditingController();
  final TextEditingController licenseController = TextEditingController();
  final TextEditingController colorController = TextEditingController();
  final TextEditingController ownerController = TextEditingController();
  final TextEditingController ownerPhoneController = TextEditingController();
  final TextEditingController ownerNationalIdController =
      TextEditingController();
  final TextEditingController subscriptionRenewalDateController =
      TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String searchText = "";
  String? selectedMotorcycleIdFilter;
  bool isSaving = false;
  DateTime? selectedSubscriptionRenewalDate;
  MotorcycleModel? editingMotorcycle;
  FloatingActionButtonLocation fabLocation =
      FloatingActionButtonLocation.endFloat;

  void selectMotorcycleIdFilter(String? id) {
    selectedMotorcycleIdFilter = id;
    notifyListeners();
  }

  void updateSearch(String value) {
    searchText = value.trim().toLowerCase();
    notifyListeners();
  }

  void updateFabLocation(FloatingActionButtonLocation location) {
    fabLocation = location;
    notifyListeners();
  }

  List<MotorcycleModel> filterMotorcycles(List<MotorcycleModel> motorcycles) {
    var filtered = motorcycles;

    if (selectedMotorcycleIdFilter != null &&
        selectedMotorcycleIdFilter!.isNotEmpty) {
      filtered = filtered
          .where((m) => m.id == selectedMotorcycleIdFilter)
          .toList();
    }

    if (searchText.isNotEmpty) {
      filtered = filtered.where((motorcycle) {
        final searchableText = [
          motorcycle.id,
          motorcycle.name,
          motorcycle.model,
          motorcycle.licenseNumber,
          motorcycle.color,
          motorcycle.ownerId,
          motorcycle.ownerPhone,
          motorcycle.ownerNationalId,
          motorcycle.status,
        ].join(" ").toLowerCase();

        return searchableText.contains(searchText);
      }).toList();
    }

    return filtered;
  }

  Stream<List<MotorcycleModel>> get motorcyclesStream {
    return FirebaseServices.streamMotorcycles();
  }

  Stream<List<RepresentativeModel>> get representativesStream {
    return FirebaseServices.streamRepresentatives();
  }

  Stream<List<PaymentModel>> get paymentsStream {
    return FirebaseServices.streamPayments();
  }

  double incomeForMotorcycle(
    MotorcycleModel motorcycle,
    List<PaymentModel> payments,
    List<RepresentativeModel> representatives,
  ) {
    final repIds = representatives
        .where((r) => r.motorcycleId == motorcycle.id)
        .map((r) => r.id)
        .toSet();

    return payments
        .where((payment) {
          return payment.isPaid &&
              (payment.motorcycleId == motorcycle.id ||
                  (payment.motorcycleId.isEmpty &&
                      repIds.contains(payment.representativeId)));
        })
        .fold<double>(0, (acc, payment) => acc + payment.amount);
  }

  double totalPaymentsIncome(List<PaymentModel> payments) {
    return payments
        .where((payment) => payment.isPaid)
        .fold<double>(0, (acc, payment) => acc + payment.amount);
  }

  double incomePercentage(double motorcycleIncome, double totalIncome) {
    if (totalIncome == 0) return 0.0;
    return (motorcycleIncome / totalIncome) * 100;
  }

  RepresentativeModel? activeRepresentativeForMotorcycle(
    MotorcycleModel motorcycle,
    List<RepresentativeModel> representatives,
  ) {
    for (final representative in representatives) {
      if (representative.isActive &&
          representative.motorcycleId == motorcycle.id) {
        return representative;
      }
    }
    return null;
  }



  void prepareForm([MotorcycleModel? motorcycle, String localeName = "en"]) {
    editingMotorcycle = motorcycle;
    selectedSubscriptionRenewalDate =
        motorcycle?.subscriptionRenewalDate.toDate() ?? DateTime.now();
    nameController.text = motorcycle?.name ?? "";
    modelController.text = motorcycle?.model ?? "";
    licenseController.text = motorcycle?.licenseNumber ?? "";
    colorController.text = motorcycle?.color ?? "";
    ownerController.text = motorcycle?.ownerId ?? "";
    ownerPhoneController.text = motorcycle?.ownerPhone ?? "";
    ownerNationalIdController.text = motorcycle?.ownerNationalId ?? "";
    subscriptionRenewalDateController.text = formatSubscriptionRenewalDate(
      selectedSubscriptionRenewalDate!,
      localeName,
    );
    notifyListeners();
  }

  void selectSubscriptionRenewalDate(DateTime date, String localeName) {
    selectedSubscriptionRenewalDate = date;
    subscriptionRenewalDateController.text =
        formatSubscriptionRenewalDate(date, localeName);
    notifyListeners();
  }

  String formatSubscriptionRenewalDate(DateTime date, String localeName) {
    return DateFormat('EEEE', localeName).format(date);
  }

  Future<bool> saveMotorcycle() async {
    if (formKey.currentState?.validate() != true) return false;

    isSaving = true;
    notifyListeners();

    final currentMotorcycle = editingMotorcycle;
    final motorcycle = MotorcycleModel(
      id: currentMotorcycle?.id ??
          "motor_${DateTime.now().microsecondsSinceEpoch}",
      name: nameController.text.trim(),
      model: modelController.text.trim(),
      licenseNumber: licenseController.text.trim(),
      color: colorController.text.trim(),
      ownerId: ownerController.text.trim(),
      ownerPhone: ownerPhoneController.text.trim(),
      ownerNationalId: ownerNationalIdController.text.trim(),
      driverId: currentMotorcycle?.driverId,
      imageUrl: currentMotorcycle?.imageUrl ?? "",
      status: currentMotorcycle?.status ?? "Available",
      createdAt: currentMotorcycle?.createdAt ?? Timestamp.now(),
      subscriptionRenewalDate: Timestamp.fromDate(
        selectedSubscriptionRenewalDate ?? DateTime.now(),
      ),
      representativeId: currentMotorcycle?.representativeId,
      isRented: currentMotorcycle?.isRented ?? false,
    );

    try {
      await FirebaseServices.addMotorCyclesTofirestore(motorcycle);
      clearForm();
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> logout() {
    return FirebaseServices.logout();
  }

  String? requiredValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return "$label is required";
    }
    return null;
  }

  void clearForm() {
    editingMotorcycle = null;
    nameController.clear();
    modelController.clear();
    licenseController.clear();
    colorController.clear();
    ownerController.clear();
    ownerPhoneController.clear();
    ownerNationalIdController.clear();
    subscriptionRenewalDateController.clear();
    selectedSubscriptionRenewalDate = null;
  }

  @override
  void dispose() {
    searchController.dispose();
    nameController.dispose();
    modelController.dispose();
    licenseController.dispose();
    colorController.dispose();
    ownerController.dispose();
    ownerPhoneController.dispose();
    ownerNationalIdController.dispose();
    subscriptionRenewalDateController.dispose();
    super.dispose();
  }
}
