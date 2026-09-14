import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../Core/ColorsManger/Colorsmanger.dart';
import '../../../../../Core/Widgets/InfoTile.dart';
import '../../../../../Core/routesMnager/RoutesManger.dart';
import '../../../../../Models/MotorcycleModel.dart';
import '../../../../../Models/OwnerModel.dart';
import '../../../../../Models/UserModel (Operation Manager).dart';
import '../../../../../Providers/LocaleProvider.dart';
import '../../../../../Services/FirebaseServices.dart';
import '../../../../../l10n/app_localizations.dart';

class Ownerprofile extends StatefulWidget {
  const Ownerprofile({super.key, this.owner});

  final OwnerModel? owner;

  @override
  State<Ownerprofile> createState() => _OwnerprofileState();
}

class _OwnerprofileState extends State<Ownerprofile> {
  UserModel? currentUser;
  bool isLoadingUser = false;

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

    setState(() => isLoadingUser = true);
    currentUser = await FirebaseServices.getUserById(firebaseUser.uid);
    if (mounted) {
      setState(() => isLoadingUser = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context)!;
    final owner = widget.owner;
    final user = currentUser;

    if (owner == null && user == null && isLoadingUser) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final ownerName = owner?.name ?? user?.name ?? local.owner;
    final ownerPhone = owner?.phone ?? user?.phone ?? "";
    final ownerNationalId = owner?.OwnerNationalId ?? "";
    final joinedDate = owner != null
        ? DateFormat(
      'yyyy-MM-dd',
      Localizations.localeOf(context).languageCode,
    ).format(owner.DateofJoin.toDate())
        : user != null
        ? DateFormat(
      'yyyy-MM-dd',
      Localizations.localeOf(context).languageCode,
    ).format(user.createdAt.toDate())
        : "";

    return Scaffold(
      backgroundColor: Colorsmanger.bg,
      appBar: AppBar(
        backgroundColor: Colorsmanger.darkblue,
        foregroundColor: Colorsmanger.White,
        title: Text(local.profile),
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
        builder: (context, snapshot) {
          final motorcycles = _ownerMotorcycles(snapshot.data ?? []);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: Colorsmanger.darkblue,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colorsmanger.Whiteblue,
                            child: Text(
                              ownerName.isEmpty
                                  ? "O"
                                  : ownerName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colorsmanger.darkblue,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ownerName,
                              style: const TextStyle(
                                color: Colorsmanger.White,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _ProfileInfoRow(
                        icon: Icons.phone,
                        text: "${local.phone}: $ownerPhone",
                      ),
                      const SizedBox(height: 8),
                      _ProfileInfoRow(
                        icon: Icons.badge,
                        text: "${local.national_id}: $ownerNationalId",
                      ),
                      const SizedBox(height: 8),
                      _ProfileInfoRow(
                        icon: Icons.event,
                        text: "${local.joined_date}: $joinedDate",
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: Colorsmanger.White,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: InfoRow(
                    icon: Icons.motorcycle,
                    text: "${local.total_motorcycles}: ${motorcycles.length}",
                  ),
                ),
              ),
            ],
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
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colorsmanger.Whiteblue),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colorsmanger.White),
          ),
        ),
      ],
    );
  }
}
