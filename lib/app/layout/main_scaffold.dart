import 'package:flutter/material.dart';

import '../../features/catalog/presentation/screens/discover_screen.dart';
import '../../features/history/presentation/screens/history_receipts_screen.dart';
import '../../features/profile/presentation/screens/profile_qr_codes_screen.dart';
import '../../shared/widgets/glow_bottom_nav.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  late int _currentIndex;

  static const List<Widget> _screens = [
    DiscoverScreen(showStandaloneNav: false),
    HistoryReceiptsScreen(showStandaloneNav: false),
    ProfileQrCodesScreen(showStandaloneNav: false),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant MainScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != oldWidget.initialIndex) {
      _currentIndex = widget.initialIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(index: _currentIndex, children: _screens),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: GlowBottomNav(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() => _currentIndex = index);
              },
            ),
          ),
        ],
      ),
    );
  }
}
