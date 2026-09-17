import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../Models/MotorcycleIncomeRecordModel.dart';
import '../../../../Models/MotorcycleModel.dart';
import '../../../../Models/OwnerModel.dart';
import '../../../../Models/UserModel (Operation Manager).dart';
import '../../../../Models/representativeModel.dart';
import '../../../../Services/FirebaseServices.dart';


class MotorcycleOwnerViewmodel
    extends ChangeNotifier {
  static const double pricePerWorkingDay =
  105.0;

  static const double investmentAmount =
  50000.0;

  OwnerModel? owner;

  UserModel? currentUser;

  List<MotorcycleModel> allMotorcycles = [];

  List<MotorcycleModel> ownerMotorcycles = [];

  List<MotorcycleIncomeRecordModel> totalIncomes = [];

  List<RepresentativeModel> representatives =
  [];

  String? selectedMotorcycleIdFilter;

  bool isLoading = true;

  String? errorMessage;

  MotorcycleOwnerViewmodel({
    this.owner,
  });

  // ========================================================================
  // LOAD CURRENT USER
  // ========================================================================

  Future<void> loadCurrentUser() async {
    if (owner != null) {
      isLoading = false;
      notifyListeners();
      return;
    }

    final firebaseUser =
        FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      isLoading = false;
      notifyListeners();
      return;
    }

    try {
      currentUser =
      await FirebaseServices.getUserById(
        firebaseUser.uid,
      );

      _updateOwnerMotorcycles();

      isLoading = false;
      errorMessage = null;

      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();

      notifyListeners();
    }
  }

  // ========================================================================
  // OWNER
  // ========================================================================

  void setOwner(OwnerModel? value) {
    owner = value;

    _updateOwnerMotorcycles();

    notifyListeners();
  }

  // ========================================================================
  // MOTORCYCLES
  // ========================================================================

  void setMotorcycles(
      List<MotorcycleModel> motorcycles,
      ) {
    allMotorcycles = motorcycles;

    _updateOwnerMotorcycles();

    notifyListeners();
  }

  // ========================================================================
  // TOTAL INCOMES
  // ========================================================================

  void setTotalIncomes(
      List<MotorcycleIncomeRecordModel> values,
      ) {
    totalIncomes = values;

    notifyListeners();
  }

  // ========================================================================
  // REPRESENTATIVES
  // ========================================================================

  void setRepresentatives(
      List<RepresentativeModel> values,
      ) {
    representatives = values;

    notifyListeners();
  }

  // ========================================================================
  // FIND OWNER MOTORCYCLES
  // ========================================================================

  void _updateOwnerMotorcycles() {
    ownerMotorcycles =
        _ownerMotorcycles(
          allMotorcycles,
        );

    if (selectedMotorcycleIdFilter !=
        null &&
        !ownerMotorcycles.any(
              (motorcycle) =>
          motorcycle.id ==
              selectedMotorcycleIdFilter,
        )) {
      selectedMotorcycleIdFilter =
      null;
    }
  }

  List<MotorcycleModel> _ownerMotorcycles(
      List<MotorcycleModel> motorcycles,
      ) {
    final currentOwner = owner;

    final user = currentUser;

    final ownerKeys = {
      currentOwner?.id,
      currentOwner?.name,
      currentOwner?.phone,
      currentOwner?.OwnerNationalId,
      user?.id,
      user?.name,
      user?.phone,
    }
        .whereType<String>()
        .map(
          (value) => value.trim(),
    )
        .where(
          (value) => value.isNotEmpty,
    )
        .toSet();

    return motorcycles.where(
          (motorcycle) {
        return ownerKeys.contains(
          motorcycle.ownerId.trim(),
        ) ||
            ownerKeys.contains(
              motorcycle.ownerPhone.trim(),
            ) ||
            ownerKeys.contains(
              motorcycle.ownerNationalId
                  .trim(),
            );
      },
    ).toList();
  }

  // ========================================================================
  // MOTORCYCLE FILTER
  // ========================================================================

  void selectMotorcycle(
      String? motorcycleId,
      ) {
    selectedMotorcycleIdFilter =
        motorcycleId;

    notifyListeners();
  }

  void clearMotorcycleFilter() {
    selectedMotorcycleIdFilter = null;

    notifyListeners();
  }

  List<MotorcycleModel>
  get displayMotorcycles {
    if (selectedMotorcycleIdFilter ==
        null ||
        selectedMotorcycleIdFilter!
            .isEmpty) {
      return ownerMotorcycles;
    }

    return ownerMotorcycles
        .where(
          (motorcycle) =>
      motorcycle.id ==
          selectedMotorcycleIdFilter,
    )
        .toList();
  }

  // ========================================================================
  // REPRESENTATIVE
  // ========================================================================

  RepresentativeModel?
  activeRepresentativeForMotorcycle(
      MotorcycleModel motorcycle,
      ) {
    for (final representative
    in representatives) {
      if (representative.isActive &&
          representative.motorcycleId ==
              motorcycle.id) {
        return representative;
      }
    }

    return null;
  }

  // ========================================================================
  // COUNTS
  // ========================================================================

  int get totalMotorcycles =>
      ownerMotorcycles.length;

  int get rentedCount {
    return ownerMotorcycles.where(
          (motorcycle) {
        return activeRepresentativeForMotorcycle(
          motorcycle,
        ) !=
            null;
      },
    ).length;
  }

  int get availableCount {
    return ownerMotorcycles.length -
        rentedCount;
  }

  // ========================================================================
  // FIND TOTAL INCOME DOCUMENT
  // ========================================================================
  //
  // NOTE: totalincomes can hold MULTIPLE records per motorcycle
  // (one per day it was archived/reset). We sum them all below —
  // do not assume there's only one record per motorcycle.
  // ========================================================================

  List<MotorcycleIncomeRecordModel>
  incomeRecordsForMotorcycle(
      String motorcycleId,
      ) {
    return totalIncomes
        .where(
          (income) =>
      income.motorcycleId ==
          motorcycleId,
    )
        .toList();
  }

  // ========================================================================
  // MOTORCYCLE TOTAL INCOME (EGP)
  // ========================================================================

  double incomeForMotorcycle(
      String motorcycleId,
      ) {
    return incomeRecordsForMotorcycle(
      motorcycleId,
    ).fold<double>(
      0,
          (total, income) =>
      total + income.TOTAL,
    );
  }

  // ========================================================================
  // OWNER TOTAL INCOME (EGP)
  // ========================================================================

  double get ownerIncome {
    final motorcycleIds =
    ownerMotorcycles
        .map(
          (motorcycle) =>
      motorcycle.id,
    )
        .toSet();

    return totalIncomes
        .where(
          (income) =>
          motorcycleIds.contains(
            income.motorcycleId,
          ),
    )
        .fold<double>(
      0,
          (
          total,
          income,
          ) =>
      total + income.TOTAL,
    );
  }

  // ========================================================================
  // WORKING DAYS
  // ========================================================================
  //
  // A day is priced at `pricePerWorkingDay` (105 EGP). Any amount paid
  // that doesn't fully cover a day still counts as a full working day
  // (e.g. 205 EGP -> 1.95 -> counted as 2 days). We always round UP
  // (ceil) so this is the single source of truth for "days" everywhere
  // in the UI, and ROI is always derived from THIS integer, not from
  // the raw fractional income/105 value.
  // ========================================================================

  int _daysFromIncome(double income) {
    if (income <= 0) return 0;
    return (income / pricePerWorkingDay).ceil();
  }

  int get ownerWorkingDays {
    return _daysFromIncome(ownerIncome);
  }

  int workingDaysForMotorcycle(
      String motorcycleId,
      ) {
    return _daysFromIncome(
      incomeForMotorcycle(motorcycleId),
    );
  }

  // ========================================================================
  // ROI  ->  (numberOfDays * pricePerWorkingDay / investmentAmount) * 100
  // ========================================================================

  double calculateRoi(int days) {
    return ((days * pricePerWorkingDay) /
        investmentAmount) *
        100;
  }

  double get ownerRoi {
    return calculateRoi(ownerWorkingDays);
  }

  double roiForMotorcycle(
      String motorcycleId,
      ) {
    return calculateRoi(
      workingDaysForMotorcycle(motorcycleId),
    );
  }

  // ========================================================================
  // INCOME PERCENTAGE
  // ========================================================================

  double calculateIncomePercentage(
      double income,
      double totalIncome,
      ) {
    if (totalIncome == 0) {
      return 0;
    }

    return (income / totalIncome) *
        100;
  }

  double get ownerIncomePercentage {
    final total =
    totalIncomes.fold<double>(
      0,
          (
          total,
          income,
          ) =>
      total + income.TOTAL,
    );

    return calculateIncomePercentage(
      ownerIncome,
      total,
    );
  }

  double incomePercentageForMotorcycle(
      String motorcycleId,
      ) {
    if (ownerIncome == 0) {
      return 0;
    }

    final motorcycleIncome =
    incomeForMotorcycle(
      motorcycleId,
    );

    return (motorcycleIncome /
        ownerIncome) *
        100;
  }

  // ========================================================================
  // BACKWARD-COMPAT ALIASES (kept in case other screens reference these)
  // ========================================================================

  MotorcycleIncomeRecordModel?
  totalIncomeForMotorcycle(
      String motorcycleId,
      ) {
    final records =
    incomeRecordsForMotorcycle(motorcycleId);

    return records.isEmpty
        ? null
        : records.first;
  }

  double get currentTotalIncome => ownerIncome;

  double get currentWorkingDays =>
      ownerWorkingDays.toDouble();

  double get currentRoi => ownerRoi;

  // ========================================================================
  // REFRESH
  // ========================================================================

  void refresh() {
    _updateOwnerMotorcycles();

    notifyListeners();
  }

  // ========================================================================
  // ERROR
  // ========================================================================

  void clearError() {
    errorMessage = null;

    notifyListeners();
  }
}