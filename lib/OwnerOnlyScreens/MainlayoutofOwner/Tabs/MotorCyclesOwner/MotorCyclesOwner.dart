import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../Core/ColorsManger/Colorsmanger.dart';
import '../../../../../Core/Widgets/InfoTile.dart';
import '../../../../../Core/Widgets/StatusChip.dart';
import '../../../../../Core/routesMnager/RoutesManger.dart';

import '../../../../../Models/MotorcycleModel.dart';
import '../../../../../Models/OwnerModel.dart';
import '../../../../../Models/representativeModel.dart';

import '../../../../../Providers/LocaleProvider.dart';

import '../../../../../Services/FirebaseServices.dart';


import '../../../../../l10n/app_localizations.dart';
import '../../../../Models/MotorcycleIncomeRecordModel.dart';
import 'MotorcycleOwnerViewmodel.dart';

class MotorCyclesOwner
    extends StatelessWidget {
  const MotorCyclesOwner({
    super.key,
    this.owner,
  });

  final OwnerModel? owner;

  @override
  Widget build(
      BuildContext context,
      ) {
    return ChangeNotifierProvider(
      create: (_) =>
          MotorcycleOwnerViewmodel(
            owner: owner,
          ),
      child:
      const _MotorCyclesOwnerBody(),
    );
  }
}

// ============================================================================
// BODY
// ============================================================================

class _MotorCyclesOwnerBody
    extends StatefulWidget {
  const _MotorCyclesOwnerBody();

  @override
  State<_MotorCyclesOwnerBody>
  createState() =>
      _MotorCyclesOwnerBodyState();
}

class _MotorCyclesOwnerBodyState
    extends State<_MotorCyclesOwnerBody> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback(
          (_) {
        if (!mounted) return;

        context
            .read<
            MotorcycleOwnerViewmodel>()
            .loadCurrentUser();
      },
    );
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    final local =
    AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor:
      Colorsmanger.bg,

      // ======================================================================
      // APP BAR
      // ======================================================================

      appBar: AppBar(
        backgroundColor:
        Colorsmanger.darkblue,

        foregroundColor:
        Colorsmanger.White,

        title: Text(
          local.motorcycles,
        ),

        actions: [
          // ==================================================================
          // LANGUAGE
          // ==================================================================

          IconButton(
            tooltip: "Language",

            onPressed: () {
              context
                  .read<LocaleProvider>()
                  .toggleLocale();
            },

            icon: Text(
              context
                  .watch<LocaleProvider>()
                  .isArabic
                  ? "EN"
                  : "AR",

              style:
              const TextStyle(
                color:
                Colorsmanger.White,
                fontWeight:
                FontWeight.w800,
              ),
            ),
          ),

          // ==================================================================
          // LOGOUT
          // ==================================================================

          IconButton(
            tooltip: local.logout,

            onPressed: () async {
              await FirebaseServices
                  .logout();

              if (!context.mounted) {
                return;
              }

              Navigator.pushReplacementNamed(
                context,
                RoutesManager.Logins,
              );
            },

            icon:
            const Icon(
              Icons.logout,
            ),
          ),
        ],
      ),

      // ======================================================================
      // MOTORCYCLE STREAM
      // ======================================================================

      body: StreamBuilder<
          List<MotorcycleModel>>(
        stream:
        FirebaseServices
            .streamMotorcycles(),

        builder: (
            context,
            motorcyclesSnapshot,
            ) {
          // ==================================================================
          // TOTAL INCOME STREAM
          // ==================================================================

          return StreamBuilder<
              List<MotorcycleIncomeRecordModel>>(
            stream:
            FirebaseServices
                .streamIncomes(),

            builder: (
                context,
                totalIncomeSnapshot,
                ) {
              // ================================================================
              // REPRESENTATIVE STREAM
              // ================================================================

              return StreamBuilder<
                  List<RepresentativeModel>>(
                stream:
                FirebaseServices
                    .streamRepresentatives(),

                builder: (
                    context,
                    representativesSnapshot,
                    ) {
                  // ==========================================================
                  // LOADING
                  // ==========================================================

                  if (motorcyclesSnapshot
                      .connectionState ==
                      ConnectionState
                          .waiting ||
                      totalIncomeSnapshot
                          .connectionState ==
                          ConnectionState
                              .waiting ||
                      representativesSnapshot
                          .connectionState ==
                          ConnectionState
                              .waiting) {
                    return const Center(
                      child:
                      CircularProgressIndicator(),
                    );
                  }

                  // ==========================================================
                  // ERROR
                  // ==========================================================

                  if (motorcyclesSnapshot
                      .hasError ||
                      totalIncomeSnapshot
                          .hasError ||
                      representativesSnapshot
                          .hasError) {
                    return Center(
                      child: Text(
                        local
                            .could_not_load_motorcycles,
                      ),
                    );
                  }

                  // ==========================================================
                  // DATA
                  // ==========================================================

                  final motorcycles =
                      motorcyclesSnapshot
                          .data ??
                          [];

                  final totalIncomes =
                      totalIncomeSnapshot
                          .data ??
                          [];

                  final representatives =
                      representativesSnapshot
                          .data ??
                          [];

                  // ==========================================================
                  // UPDATE VIEW MODEL
                  // ==========================================================

                  WidgetsBinding.instance
                      .addPostFrameCallback(
                        (_) {
                      if (!mounted) {
                        return;
                      }

                      final viewModel =
                      context.read<
                          MotorcycleOwnerViewmodel>();

                      viewModel
                          .setMotorcycles(
                        motorcycles,
                      );

                      viewModel
                          .setTotalIncomes(
                        totalIncomes,
                      );

                      viewModel
                          .setRepresentatives(
                        representatives,
                      );
                    },
                  );

                  // ==========================================================
                  // VIEW
                  // ==========================================================

                  return Consumer<
                      MotorcycleOwnerViewmodel>(
                    builder: (
                        context,
                        viewModel,
                        child,
                        ) {
                      return _OwnerContent(
                        viewModel:
                        viewModel,
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================================
// OWNER CONTENT
// ============================================================================

class _OwnerContent
    extends StatelessWidget {
  const _OwnerContent({
    required this.viewModel,
  });

  final MotorcycleOwnerViewmodel
  viewModel;

  @override
  Widget build(
      BuildContext context,
      ) {
    final local =
    AppLocalizations.of(context)!;

    final ownerMotorcycles =
        viewModel.ownerMotorcycles;

    final displayMotorcycles =
        viewModel.displayMotorcycles;

    final ownerIncome =
        viewModel.ownerIncome;

    final incomePercentage =
        viewModel.ownerIncomePercentage;

    // Whole working-day count (any partial day rounds up).
    final ownerDays =
        viewModel.ownerWorkingDays;

    final roi =
        viewModel.ownerRoi;

    final rentedCount =
        viewModel.rentedCount;

    final availableCount =
        viewModel.availableCount;

    return Column(
      children: [
        // ====================================================================
        // FILTER
        // ====================================================================

        if (ownerMotorcycles
            .isNotEmpty)
          Padding(
            padding:
            const EdgeInsets.fromLTRB(
              16,
              12,
              16,
              4,
            ),

            child: Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 2,
              ),

              decoration:
              BoxDecoration(
                color:
                Colorsmanger.White,

                borderRadius:
                BorderRadius.circular(
                  12,
                ),
              ),

              child:
              DropdownButtonHideUnderline(
                child:
                DropdownButton<
                    String?>(
                  value: viewModel
                      .selectedMotorcycleIdFilter,

                  isExpanded: true,

                  hint: const Row(
                    children: [
                      Icon(
                        Icons.filter_list,
                        color:
                        Colorsmanger
                            .darkblue,
                      ),

                      SizedBox(
                        width: 8,
                      ),

                      Text(
                        "All My Motorcycles",
                      ),
                    ],
                  ),

                  items: [
                    const DropdownMenuItem<
                        String?>(
                      value: null,

                      child: Text(
                        "All My Motorcycles",
                      ),
                    ),

                    ...ownerMotorcycles
                        .map(
                          (
                          motorcycle,
                          ) {
                        return DropdownMenuItem<
                            String?>(
                          value:
                          motorcycle.id,

                          child: Text(
                            "${motorcycle.id} - "
                                "${motorcycle.name} "
                                "(${motorcycle.licenseNumber})",
                          ),
                        );
                      },
                    ),
                  ],

                  onChanged: (id) {
                    viewModel
                        .selectMotorcycle(
                      id,
                    );
                  },
                ),
              ),
            ),
          ),

        // ====================================================================
        // LIST
        // ====================================================================

        Expanded(
          child:
          ListView.separated(
            padding:
            const EdgeInsets.fromLTRB(
              16,
              12,
              16,
              90,
            ),

            itemCount:
            displayMotorcycles
                .isEmpty
                ? 2
                : displayMotorcycles
                .length +
                1,

            separatorBuilder:
                (
                context,
                index,
                ) {
              return const SizedBox(
                height: 10,
              );
            },

            itemBuilder:
                (
                context,
                index,
                ) {
              // ==============================================================
              // OWNER SUMMARY
              // ==============================================================

              if (index == 0) {
                return _OwnerMotorcyclesSummary(
                  totalCount:
                  viewModel
                      .totalMotorcycles,

                  rentedCount:
                  rentedCount,

                  availableCount:
                  availableCount,

                  ownerIncome:
                  ownerIncome,

                  incomePercentage:
                  incomePercentage,

                  ownerDays:
                  ownerDays,

                  roi:
                  roi,
                );
              }

              // ==============================================================
              // EMPTY
              // ==============================================================

              if (displayMotorcycles
                  .isEmpty) {
                return Card(
                  color:
                  Colorsmanger.White,

                  elevation: 1,

                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      12,
                    ),
                  ),

                  child: Padding(
                    padding:
                    const EdgeInsets.all(
                      16,
                    ),

                    child: Text(
                      local
                          .no_motorcycles,
                    ),
                  ),
                );
              }

              // ==============================================================
              // MOTORCYCLE
              // ==============================================================

              final motorcycle =
              displayMotorcycles[
              index - 1];

              // ==============================================================
              // REPRESENTATIVE
              // ==============================================================

              final representative =
              viewModel
                  .activeRepresentativeForMotorcycle(
                motorcycle,
              );

              // ==============================================================
              // TOTAL INCOME
              // ==============================================================

              final motorcycleIncome =
              viewModel
                  .incomeForMotorcycle(
                motorcycle.id,
              );

              // ==============================================================
              // PERCENTAGE
              // ==============================================================

              final motorcyclePercentage =
              viewModel
                  .incomePercentageForMotorcycle(
                motorcycle.id,
              );

              // ==============================================================
              // WORKING DAYS (whole days, partial day rounds up)
              // ==============================================================

              final motorcycleOwnerDays =
              viewModel
                  .workingDaysForMotorcycle(
                motorcycle.id,
              );

              // ==============================================================
              // ROI
              // ==============================================================

              final motorcycleRoi =
              viewModel
                  .roiForMotorcycle(
                motorcycle.id,
              );

              return _OwnerMotorcycleCard(
                motorcycle:
                motorcycle,

                representative:
                representative,

                income:
                motorcycleIncome,

                incomePercentage:
                motorcyclePercentage,

                ownerDays:
                motorcycleOwnerDays,

                roi:
                motorcycleRoi,
              );
            },
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// OWNER SUMMARY
// ============================================================================

class _OwnerMotorcyclesSummary
    extends StatelessWidget {
  const _OwnerMotorcyclesSummary({
    required this.totalCount,
    required this.rentedCount,
    required this.availableCount,
    required this.ownerIncome,
    required this.incomePercentage,
    required this.ownerDays,
    required this.roi,
  });

  final int totalCount;

  final int rentedCount;

  final int availableCount;

  final double ownerIncome;

  final double incomePercentage;

  // Whole working-day count.
  final int ownerDays;

  final double roi;

  @override
  Widget build(
      BuildContext context,
      ) {
    final local =
    AppLocalizations.of(context)!;

    return Card(
      color:
      Colorsmanger.White,

      elevation: 1,

      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(
          12,
        ),
      ),

      child: Padding(
        padding:
        const EdgeInsets.all(14),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment
              .start,

          children: [
            // =================================================================
            // TOTAL MOTORCYCLES
            // =================================================================

            InfoRow(
              icon:
              Icons.motorcycle,

              text:
              "${local.total_motorcycles}: "
                  "$totalCount",
            ),

            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // AVAILABLE
            // =================================================================

            InfoRow(
              icon:
              Icons.check_circle,

              text:
              "${local.available}: "
                  "$availableCount",
            ),

            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // RENTED
            // =================================================================

            InfoRow(
              icon:
              Icons.assignment_ind,

              text:
              "${local.rented}: "
                  "$rentedCount",
            ),

            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // TOTAL INCOME
            // =================================================================



            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // WORKING DAYS
            // =================================================================

            InfoRow(
              icon:
              Icons.calendar_today,

              text:  AppLocalizations.of(context)!.working_days+": ${ownerDays.ceil()}",

            ),

            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // ROI
            // =================================================================

            InfoRow(
              icon:
              Icons.percent,

              text:
              "${local.monthly_investment_return}: "
                  "${roi.toStringAsFixed(2)}%",
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// MOTORCYCLE CARD
// ============================================================================

class _OwnerMotorcycleCard
    extends StatelessWidget {
  const _OwnerMotorcycleCard({
    required this.motorcycle,
    required this.representative,
    required this.income,
    required this.incomePercentage,
    required this.ownerDays,
    required this.roi,
  });

  final MotorcycleModel motorcycle;

  final RepresentativeModel?
  representative;

  final double income;

  final double incomePercentage;

  // Whole working-day count.
  final int ownerDays;

  final double roi;

  @override
  Widget build(
      BuildContext context,
      ) {
    final local =
    AppLocalizations.of(context)!;

    // ========================================================================
    // RENEWAL DAY
    // ========================================================================

    final subscriptionRenewalDate =
    DateFormat(
      'EEEE',
      Localizations.localeOf(
        context,
      ).languageCode,
    ).format(
      motorcycle
          .subscriptionRenewalDate
          .toDate(),
    );

    return Card(
      color:
      Colorsmanger.White,

      elevation: 1,

      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(
          12,
        ),
      ),

      child: Padding(
        padding:
        const EdgeInsets.all(14),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment
              .start,

          children: [
            // =================================================================
            // HEADER
            // =================================================================

            Row(
              children: [
                Container(
                  height: 42,
                  width: 42,

                  decoration:
                  BoxDecoration(
                    color:
                    Colorsmanger
                        .lightgrey,

                    borderRadius:
                    BorderRadius.circular(
                      10,
                    ),
                  ),

                  child:
                  const Icon(
                    Icons.motorcycle,
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                    children: [
                      Text(
                        motorcycle.name,

                        style:
                        const TextStyle(
                          fontSize: 16,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),

                      Text(
                        motorcycle
                            .licenseNumber,

                        style:
                        const TextStyle(
                          color:
                          Colorsmanger
                              .Grey,
                        ),
                      ),
                    ],
                  ),
                ),

                StatusChip(
                  status:
                  representative ==
                      null
                      ? local
                      .available
                      : local.rented,
                ),
              ],
            ),

            const SizedBox(
              height: 12,
            ),

            // =================================================================
            // ID
            // =================================================================

            InfoRow(
              icon:
              Icons.tag,

              text:
              motorcycle.id,
            ),

            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // MODEL
            // =================================================================

            InfoRow(
              icon:
              Icons.description,

              text:
              motorcycle.model,
            ),

            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // COLOR
            // =================================================================

            InfoRow(
              icon:
              Icons.palette,

              text:
              motorcycle.color,
            ),

            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // RENEWAL
            // =================================================================

            InfoRow(
              icon:
              Icons.calendar_today,

              text:
              AppLocalizations.of(context)!.subscription_renewal_date,
            ),

            const SizedBox(
              height: 6,
            ),

            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // WORKING DAYS
            // =================================================================

            InfoRow(
              icon:
              Icons.calendar_today,

              text:
              AppLocalizations.of(context)!.working_days+" :${ownerDays.ceil()}",
            ),

            const SizedBox(
              height: 6,
            ),

            // =================================================================
            // ROI
            // =================================================================

            InfoRow(
              icon:
              Icons.percent,

              text:
              AppLocalizations.of(context)!.monthly_investment_return+"${roi.toStringAsFixed(2)}",

            ),

            // =================================================================
            // REPRESENTATIVE
            // =================================================================

            if (representative !=
                null) ...[
              const SizedBox(
                height: 6,
              ),

              InfoRow(
                icon:
                Icons.badge,

                text:
                "${local.representative}: "
                    "${representative!.name}",
              ),

              const SizedBox(
                height: 6,
              ),

              InfoRow(
                icon:
                Icons.phone,

                text:
                "${local.representative_phone}: "
                    "${representative!.phone}",
              ),
            ],
          ],
        ),
      ),
    );
  }
}