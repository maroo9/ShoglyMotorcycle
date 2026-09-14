
import 'package:flutter/material.dart';
import 'package:shoghly/OwnerOnlyScreens/MainlayoutofOwner/Tabs/OwnerProfile/OwnerProfile.dart';
import 'package:shoghly/OwnerOnlyScreens/MainlayoutofOwner/Tabs/MotorCyclesOwner/MotorCyclesOwner.dart';

import '../../Core/ColorsManger/Colorsmanger.dart';
import '../../l10n/app_localizations.dart';

class Mainlayoutforowner extends StatefulWidget {
  const Mainlayoutforowner({super.key});

  @override
  State<Mainlayoutforowner> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<Mainlayoutforowner> {
  late final List<Widget> _tabs;

  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabs = const [
      Ownerprofile(),
      MotorCyclesOwner(),
    ];
  }

  void _onTap(int newIndex) {
    if (newIndex == selectedIndex) return;
    setState(() {
      selectedIndex = newIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: selectedIndex,
        children: _tabs,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  BottomNavigationBar _buildBottomNavigationBar() {
    final local = AppLocalizations.of(context)!;

    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: _onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colorsmanger.darkblue,
      unselectedItemColor: Colorsmanger.Grey,
      backgroundColor: Colorsmanger.White,
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.person),
          label: local.profile,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.motorcycle),
          label: local.motorcycles,
        ),
      ],
    );
  }
}

