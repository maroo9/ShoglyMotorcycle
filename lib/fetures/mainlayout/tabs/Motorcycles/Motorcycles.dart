import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../Core/ColorsManger/Colorsmanger.dart';
import '../../../../Core/Widgets/Custom_Elvated button.dart';
import '../../../../Core/routesMnager/RoutesManger.dart';
import '../../../../Models/MotorcycleModel.dart';
import '../../../../Models/PaymentModel.dart';
import '../../../../Models/representativeModel.dart';
import '../../../../Services/FirebaseServices.dart';
import '../../../../l10n/app_localizations.dart';
import '../representative/_RaisedEndFloatLocation.dart';
import 'MotorcycleCard.dart';
import 'MotorcycleInput.dart';
import 'MotorcyclesViewModel.dart';

class Motorcycles extends StatefulWidget {
  const Motorcycles({super.key});

  @override
  State<Motorcycles> createState() => _MotorcyclesState();
}

class _MotorcyclesState extends State<Motorcycles> {
  late final MotorcyclesViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = MotorcyclesViewModel();
    viewModel.addListener(_refreshUi);
  }

  @override
  void dispose() {
    viewModel.removeListener(_refreshUi);
    viewModel.dispose();
    super.dispose();
  }

  void _refreshUi() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colorsmanger.bg,
      appBar: AppBar(
        backgroundColor: Colorsmanger.darkblue,
        foregroundColor: Colorsmanger.White,
        title: Text(AppLocalizations.of(context)!.motorcycles),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colorsmanger.darkblue,
        foregroundColor: Colorsmanger.White,
        onPressed: () => _showMotorcycleSheet(),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: const RaisedEndFloatLocation(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Column(
              children: [
                TextField(
                  controller: viewModel.searchController,
                  onChanged: viewModel.updateSearch,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.search_motorcycle_hint,
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colorsmanger.White,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                StreamBuilder<List<MotorcycleModel>>(
                  stream: viewModel.motorcyclesStream,
                  builder: (context, mSnapshot) {
                    final allMotors = mSnapshot.data ?? [];
                    final validSelectedId = allMotors.any(
                      (m) => m.id == viewModel.selectedMotorcycleIdFilter,
                    )
                        ? viewModel.selectedMotorcycleIdFilter
                        : null;

                    return Container(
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
                              Text("All Motorcycles"),
                            ],
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text("All Motorcycles"),
                            ),
                            ...allMotors.map((m) {
                              return DropdownMenuItem<String?>(
                                value: m.id,
                                child: Text("${m.id} - ${m.name} (${m.licenseNumber})"),
                              );
                            }),
                          ],
                          onChanged: (id) => viewModel.selectMotorcycleIdFilter(id),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: StreamBuilder<List<PaymentModel>>(
              stream: viewModel.paymentsStream,
              builder: (context, paymentsSnapshot) {
                return StreamBuilder<List<RepresentativeModel>>(
                  stream: viewModel.representativesStream,
                  builder: (context, representativesSnapshot) {
                    return StreamBuilder<List<MotorcycleModel>>(
                      stream: viewModel.motorcyclesStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting ||
                            representativesSnapshot.connectionState ==
                                ConnectionState.waiting ||
                            paymentsSnapshot.connectionState ==
                                ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (snapshot.hasError ||
                            representativesSnapshot.hasError ||
                            paymentsSnapshot.hasError) {
                          return Center(
                            child: Text(
                              AppLocalizations.of(context)!
                                  .could_not_load_motorcycles,
                            ),
                          );
                        }

                        final motorcycles =
                            viewModel.filterMotorcycles(snapshot.data ?? []);
                        final representatives =
                            representativesSnapshot.data ?? [];
                        final payments = paymentsSnapshot.data ?? [];
                        final totalIncome =
                            viewModel.totalPaymentsIncome(payments);

                        if (motorcycles.isEmpty) {
                          return Center(
                            child: Text(
                              AppLocalizations.of(context)!.no_motorcycles,
                            ),
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                          itemBuilder: (context, index) {
                            final motorcycle = motorcycles[index];
                            final motorcycleIncome = viewModel.incomeForMotorcycle(
                              motorcycle,
                              payments,
                              representatives,
                            );
                            final motorcyclePercentage = viewModel.incomePercentage(
                              motorcycleIncome,
                              totalIncome,
                            );

                            return MotorcycleCard(
                              motorcycle: motorcycle,
                              representative:
                                  viewModel.activeRepresentativeForMotorcycle(
                                motorcycle,
                                representatives,
                              ),
                              income: motorcycleIncome,
                              incomePercentage: motorcyclePercentage,
                              onEdit: () => _showMotorcycleSheet(motorcycle),
                            );
                          },
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemCount: motorcycles.length,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    ElevatedButton(
      onPressed: () async {
        await FirebaseServices.logout();
        if (!mounted) return;
        Navigator.pushReplacementNamed(
          context,
          RoutesManager.Logins,
        );
      },
      child: Text(AppLocalizations.of(context)!.logout,
          style: GoogleFonts.dmSerifDisplay(fontSize: 10,
              fontWeight: FontWeight.w300,
              color: Colorsmanger.darkblue)
      ),
    );
  }


  void _showMotorcycleSheet([MotorcycleModel? motorcycle]) {
    viewModel.prepareForm(motorcycle, Localizations.localeOf(context).languageCode);
    final isEditing = motorcycle != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colorsmanger.White,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Form(
            key: viewModel.formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEditing
                              ? "Edit motorcycle"
                              : AppLocalizations.of(context)!.add_motorcycle,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  MotorcycleInput(
                    controller: viewModel.nameController,
                    label: AppLocalizations.of(context)!.motorcycle_name,
                    icon: Icons.motorcycle,
                    validator: viewModel.requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  MotorcycleInput(
                    controller: viewModel.modelController,
                    label: AppLocalizations.of(context)!.motorcycle_number,
                    icon: Icons.description,
                    validator: viewModel.requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  MotorcycleInput(
                    controller: viewModel.licenseController,
                    label: AppLocalizations.of(context)!.license_number,
                    icon: Icons.confirmation_number,
                    validator: viewModel.requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  MotorcycleInput(
                    controller: viewModel.colorController,
                    label: AppLocalizations.of(context)!.color,
                    icon: Icons.palette,
                    validator: viewModel.requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  MotorcycleInput(
                    controller: viewModel.ownerController,
                    label: AppLocalizations.of(context)!.owner_name,
                    icon: Icons.person,
                    validator: viewModel.requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  MotorcycleInput(
                    controller: viewModel.ownerPhoneController,
                    label: AppLocalizations.of(context)!.owner_phone,
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    validator: viewModel.requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  MotorcycleInput(
                    controller: viewModel.ownerNationalIdController,
                    label: AppLocalizations.of(context)!.national_id,
                    icon: Icons.badge,
                    keyboardType: TextInputType.number,
                    validator: viewModel.requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  MotorcycleInput(
                    controller: viewModel.subscriptionRenewalDateController,
                    label:
                        AppLocalizations.of(context)!.subscription_renewal_date,
                    icon: Icons.calendar_today,
                    readOnly: true,
                    onTap: _pickSubscriptionRenewalDate,
                    validator: viewModel.requiredValidator,
                  ),
                  const SizedBox(height: 18),
                  viewModel.isSaving
                      ? const Center(child: CircularProgressIndicator())
                      : CustomElevatedButton(
                          text: AppLocalizations.of(context)!.save_motorcycle,
                          onPress: _saveMotorcycle,
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickSubscriptionRenewalDate() async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedSubscriptionRenewalDate ?? now,
      firstDate: DateTime(now.year - 20),
      lastDate: DateTime(now.year + 20),
    );

    if (selectedDate != null) {
      viewModel.selectSubscriptionRenewalDate(
        selectedDate,
        Localizations.localeOf(context).languageCode,
      );
    }
  }

  Future<void> _saveMotorcycle() async {
    final isEditing = viewModel.editingMotorcycle != null;
    final isSaved = await viewModel.saveMotorcycle();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isSaved
              ? isEditing
                  ? "Motorcycle updated successfully"
                  : "Motorcycle added successfully"
              : "Failed to save motorcycle",
        ),
      ),
    );

    if (isSaved) {
      Navigator.pop(context);
    }
  }
}
