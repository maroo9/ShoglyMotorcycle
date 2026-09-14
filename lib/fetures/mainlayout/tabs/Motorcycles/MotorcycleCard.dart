import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../Core/ColorsManger/Colorsmanger.dart';
import '../../../../Core/Widgets/InfoTile.dart';
import '../../../../Core/Widgets/StatusChip.dart';
import '../../../../Models/MotorcycleModel.dart';
import '../../../../Models/representativeModel.dart';
import '../../../../l10n/app_localizations.dart';

class MotorcycleCard extends StatelessWidget {
  const MotorcycleCard({
    super.key,
    required this.motorcycle,
    this.representative,
    this.income,
    this.incomePercentage,
    required this.onEdit,
  });

  final MotorcycleModel motorcycle;
  final RepresentativeModel? representative;
  final double? income;
  final double? incomePercentage;
  final VoidCallback onEdit;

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
                IconButton(
                  tooltip: "Edit motorcycle",
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit),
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
              icon: Icons.person,
              text: "${local.owner_name}: ${motorcycle.ownerId}",
            ),
            const SizedBox(height: 6),
            InfoRow(
              icon: Icons.calendar_today,
              text: "${local.subscription_renewal_date}: $subscriptionRenewalDate",
            ),
            if (motorcycle.ownerPhone.isNotEmpty) ...[
              const SizedBox(height: 6),
              InfoRow(
                icon: Icons.phone,
                text: "${local.owner_phone}: ${motorcycle.ownerPhone}",
              ),
            ],
            if (motorcycle.ownerNationalId.isNotEmpty) ...[
              const SizedBox(height: 6),
              InfoRow(
                icon: Icons.badge,
                text: "${local.national_id}: ${motorcycle.ownerNationalId}",
              ),
            ],
            if (income != null) ...[
              const SizedBox(height: 6),
              InfoRow(
                icon: Icons.payments,
                text: "${local.owner_income}: ${income!.toStringAsFixed(2)}",
              ),
            ],
            if (incomePercentage != null) ...[
              const SizedBox(height: 6),
              InfoRow(
                icon: Icons.percent,
                text:
                    "${local.income_percentage}: ${incomePercentage!.toStringAsFixed(1)}%",
              ),
            ],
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
