import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../Core/ColorsManger/Colorsmanger.dart';
import '../../../../../Core/Widgets/InfoTile.dart';
import '../../../../../Core/Widgets/StatusChip.dart';
import '../../../../../Core/routesMnager/RoutesManger.dart';
import '../../../../../Models/MotorcycleModel.dart';
import '../../../../../Models/OwnerModel.dart';
import '../../../../../Models/PaymentModel.dart';
import '../../../../../Models/UserModel (Operation Manager).dart';
import '../../../../../Models/representativeModel.dart';
import '../../../../../Providers/LocaleProvider.dart';
import '../../../../../Services/FirebaseServices.dart';
import '../../../../../l10n/app_localizations.dart';

class MotorCyclesOwner extends StatefulWidget {
  const MotorCyclesOwner({super.key, this.owner});

  final OwnerModel? owner;

  @override
  State<MotorCyclesOwner> createState() => _MotorCyclesOwnerState();
}

class _MotorCyclesOwnerState extends State<MotorCyclesOwner> {
  UserModel? currentUser;
  String? selectedMotorcycleIdFilter;

  @override
  void initState() {
    super.initState();
    if (widget.owner == null) {
      _loadCurrentUser();
    }
  }

  Future<void> _loadCurrentUser() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return;

    currentUser = await FirebaseServices.getUserById(firebaseUser.uid);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colorsmanger.bg,
      appBar: AppBar(
        backgroundColor: Colorsmanger.darkblue,
        foregroundColor: Colorsmanger.White,
        title: Text(local.motorcycles),
        actions: [
          IconButton(
            tooltip: "Language",
            onPressed: () => context.read<LocaleProvider>().toggleLocale(),
            icon: Text(
              context.watch<LocaleProvider>().isArabic ? "EN" : "AR",
              style: const TextStyle(
                color: Colorsmanger.White,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            tooltip: local.logout,
            onPressed: () async {
              await FirebaseServices.logout();
              if (!context.mounted) return;
              Navigator.pushReplacementNamed(context, RoutesManager.Logins);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<List<MotorcycleModel>>(
        stream: FirebaseServices.streamMotorcycles(),
        builder: (context, motorcyclesSnapshot) {
          return StreamBuilder<List<PaymentModel>>(
            stream: FirebaseServices.streamPayments(),
            builder: (context, paymentsSnapshot) {
              return StreamBuilder<List<RepresentativeModel>>(
                stream: FirebaseServices.streamRepresentatives(),
                builder: (context, representativesSnapshot) {
                  if (motorcyclesSnapshot.connectionState ==
                          ConnectionState.waiting ||
                      paymentsSnapshot.connectionState ==
                          ConnectionState.waiting ||
                      representativesSnapshot.connectionState ==
                          ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (motorcyclesSnapshot.hasError ||
                      paymentsSnapshot.hasError ||
                      representativesSnapshot.hasError) {
                    return Center(child: Text(local.could_not_load_motorcycles));
                  }

                  final allMotorcycles = motorcyclesSnapshot.data ?? [];
                  final payments = paymentsSnapshot.data ?? [];
                  final representatives = representativesSnapshot.data ?? [];
                  final ownerMotorcycles = _ownerMotorcycles(allMotorcycles);
                  final ownerMotorcycleIds =
                      ownerMotorcycles.map((motorcycle) => motorcycle.id).toSet();
                  final ownerIncome = _incomeForMotorcycles(
                    payments,
                    ownerMotorcycleIds,
                    representatives,
                  );
                  final totalIncome = payments
                      .where((payment) => payment.isPaid)
                      .fold<double>(0, (sum, payment) => sum + payment.amount);
                  final incomePercentage =
                      totalIncome == 0 ? 0.0 : (ownerIncome / totalIncome) * 100;
                  final rentedCount = ownerMotorcycles.where((motorcycle) {
                    return _activeRepresentativeForMotorcycle(
                          motorcycle,
                          representatives,
                        ) !=
                        null;
                  }).length;
                  final availableCount = ownerMotorcycles.length - rentedCount;

                  final validSelectedId = ownerMotorcycles.any(
                    (m) => m.id == selectedMotorcycleIdFilter,
                  )
                      ? selectedMotorcycleIdFilter
                      : null;

                  final displayMotorcycles = validSelectedId == null || validSelectedId.isEmpty
                      ? ownerMotorcycles
                      : ownerMotorcycles.where((m) => m.id == validSelectedId).toList();

                  return Column(
                    children: [
                      if (ownerMotorcycles.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colorsmanger.White,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String?>(
                                value: validSelectedId,
                                isExpanded: true,
                                hint: const Row(
                                  children: [
                                    Icon(Icons.filter_list, color: Colorsmanger.darkblue),
                                    SizedBox(width: 8),
                                    Text("All My Motorcycles"),
                                  ],
                                ),
                                items: [
                                  const DropdownMenuItem<String?>(
                                    value: null,
                                    child: Text("All My Motorcycles"),
                                  ),
                                  ...ownerMotorcycles.map((m) {
                                    return DropdownMenuItem<String?>(
                                      value: m.id,
                                      child: Text("${m.id} - ${m.name} (${m.licenseNumber})"),
                                    );
                                  }),
                                ],
                                onChanged: (id) {
                                  setState(() {
                                    selectedMotorcycleIdFilter = id;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                          itemCount: displayMotorcycles.isEmpty
                              ? 2
                              : displayMotorcycles.length + 1,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return _OwnerMotorcyclesSummary(
                                totalCount: ownerMotorcycles.length,
                                rentedCount: rentedCount,
                                availableCount: availableCount,
                                ownerIncome: ownerIncome,
                                incomePercentage: incomePercentage,
                              );
                            }

                            if (displayMotorcycles.isEmpty) {
                              return Card(
                                color: Colorsmanger.White,
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(local.no_motorcycles),
                                ),
                              );
                            }

                            final motorcycle = displayMotorcycles[index - 1];
                            final representative = _activeRepresentativeForMotorcycle(
                              motorcycle,
                              representatives,
                            );
                            final motorcycleIncome = _incomeForMotorcycles(
                              payments,
                              {motorcycle.id},
                              representatives,
                            );
                            final motorcyclePercentage = ownerIncome == 0
                                ? 0.0
                                : (motorcycleIncome / ownerIncome) * 100;

                            return _OwnerMotorcycleCard(
                              motorcycle: motorcycle,
                              representative: representative,
                              income: motorcycleIncome,
                              incomePercentage: motorcyclePercentage,
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  List<MotorcycleModel> _ownerMotorcycles(List<MotorcycleModel> motorcycles) {
    final owner = widget.owner;
    final user = currentUser;
    final ownerKeys = {
      owner?.id,
      owner?.name,
      owner?.phone,
      owner?.OwnerNationalId,
      user?.id,
      user?.name,
      user?.phone,
    }.whereType<String>().map((value) => value.trim()).where((value) {
      return value.isNotEmpty;
    }).toSet();

    return motorcycles.where((motorcycle) {
      return ownerKeys.contains(motorcycle.ownerId.trim()) ||
          ownerKeys.contains(motorcycle.ownerPhone.trim()) ||
          ownerKeys.contains(motorcycle.ownerNationalId.trim());
    }).toList();
  }

  RepresentativeModel? _activeRepresentativeForMotorcycle(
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

  double _incomeForMotorcycles(
    List<PaymentModel> payments,
    Set<String> motorcycleIds, [
    List<RepresentativeModel>? representatives,
  ]) {
    final repIds = representatives
        ?.where((r) => motorcycleIds.contains(r.motorcycleId))
        .map((r) => r.id)
        .toSet() ?? {};

    return payments
        .where((payment) {
          return payment.isPaid &&
              (motorcycleIds.contains(payment.motorcycleId) ||
                  (payment.motorcycleId.isEmpty &&
                      repIds.contains(payment.representativeId)));
        })
        .fold<double>(0, (acc, payment) => acc + payment.amount);
  }
}

class _OwnerMotorcyclesSummary extends StatelessWidget {
  const _OwnerMotorcyclesSummary({
    required this.totalCount,
    required this.rentedCount,
    required this.availableCount,
    required this.ownerIncome,
    required this.incomePercentage,
  });

  final int totalCount;
  final int rentedCount;
  final int availableCount;
  final double ownerIncome;
  final double incomePercentage;

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context)!;

    return Card(
      color: Colorsmanger.White,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InfoRow(
              icon: Icons.motorcycle,
              text: "${local.total_motorcycles}: $totalCount",
            ),
            const SizedBox(height: 6),
            InfoRow(
              icon: Icons.check_circle,
              text: "${local.available}: $availableCount",
            ),
            const SizedBox(height: 6),
            InfoRow(
              icon: Icons.assignment_ind,
              text: "${local.rented}: $rentedCount",
            ),
            const SizedBox(height: 6),
            InfoRow(
              icon: Icons.payments,
              text: "${local.owner_income}: ${ownerIncome.toStringAsFixed(2)}",
            ),
            const SizedBox(height: 6),
            InfoRow(
              icon: Icons.percent,
              text:
                  "${local.income_percentage}: ${incomePercentage.toStringAsFixed(1)}%",
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerMotorcycleCard extends StatelessWidget {
  const _OwnerMotorcycleCard({
    required this.motorcycle,
    required this.representative,
    required this.income,
    required this.incomePercentage,
  });

  final MotorcycleModel motorcycle;
  final RepresentativeModel? representative;
  final double income;
  final double incomePercentage;

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context)!;
    final subscriptionRenewalDate = DateFormat(
      'EEEE',
      Localizations.localeOf(context).languageCode,
    ).format(motorcycle.subscriptionRenewalDate.toDate());

    return Card(
      color: Colorsmanger.White,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: Colorsmanger.lightgrey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.motorcycle),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        motorcycle.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        motorcycle.licenseNumber,
                        style: const TextStyle(color: Colorsmanger.Grey),
                      ),
                    ],
                  ),
                ),
                StatusChip(
                  status: representative == null
                      ? local.available
                      : local.rented,
                ),
              ],
            ),
            const SizedBox(height: 12),
            InfoRow(icon: Icons.tag, text: motorcycle.id),
            const SizedBox(height: 6),
            InfoRow(icon: Icons.description, text: motorcycle.model),
            const SizedBox(height: 6),
            InfoRow(icon: Icons.palette, text: motorcycle.color),
            const SizedBox(height: 6),
            InfoRow(
              icon: Icons.calendar_today,
              text: "${local.subscription_renewal_date}: $subscriptionRenewalDate",
            ),
            const SizedBox(height: 6),
            InfoRow(
              icon: Icons.payments,
              text: "${local.owner_income}: ${income.toStringAsFixed(2)}",
            ),
            const SizedBox(height: 6),
            InfoRow(
              icon: Icons.percent,
              text:
                  "${local.income_percentage}: ${incomePercentage.toStringAsFixed(1)}%",
            ),
            if (representative != null) ...[
              const SizedBox(height: 6),
              InfoRow(
                icon: Icons.badge,
                text: "${local.representative}: ${representative!.name}",
              ),
              const SizedBox(height: 6),
              InfoRow(
                icon: Icons.phone,
                text:
                    "${local.representative_phone}: ${representative!.phone}",
              ),
            ],
          ],
        ),
      ),
    );
  }
}
