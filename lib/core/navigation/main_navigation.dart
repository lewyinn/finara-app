import 'dart:ui';
import 'package:flutter/material.dart';
import '../../features/tracking/presentation/dashboard_screen.dart';
import '../../features/simulation/presentation/simulation_screen.dart';
import '../../features/ai/presentation/ai_insights_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../theme/app_theme.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  int _previousIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    SimulationScreen(),
    AiInsightsScreen(),
    SettingsScreen(),
  ];

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isForward = _currentIndex > _previousIndex;

    return Scaffold(
      extendBody: true, // Content scrolls behind the floating capsule bar
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeInOutCubic,
        switchOutCurve: Curves.easeInOutCubic,
        transitionBuilder: (Widget child, Animation<double> animation) {
          final isIncoming = child.key == ValueKey<int>(_currentIndex);
          // Set slide offset directions based on index navigation flow
          final beginOffset = isForward
              ? (isIncoming ? const Offset(1.0, 0.0) : const Offset(-1.0, 0.0))
              : (isIncoming ? const Offset(-1.0, 0.0) : const Offset(1.0, 0.0));

          return SlideTransition(
            position: Tween<Offset>(
              begin: beginOffset,
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
        layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
          return Stack(
            children: <Widget>[
              ...previousChildren,
              if (currentChild != null) currentChild,
            ],
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.colorDeepBlue.withOpacity(0.55), // Blended deep navy glass
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: AppTheme.colorIceBlue.withOpacity(0.25), // Ice blue glow border
                      width: 1.2,
                    ),
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                    child: BottomNavigationBar(
                      currentIndex: _currentIndex,
                      onTap: _onTabTapped,
                      type: BottomNavigationBarType.fixed,
                      selectedItemColor: AppTheme.colorVibrantBlue,
                      unselectedItemColor: Colors.white38,
                      backgroundColor: Colors.transparent, // Required for BackdropFilter to show
                      elevation: 0,
                      iconSize: 22,
                      selectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                      unselectedLabelStyle: const TextStyle(fontSize: 10),
                      items: const [
                        BottomNavigationBarItem(
                          icon: Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Icon(Icons.home_outlined),
                          ),
                          activeIcon: Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Icon(Icons.home_rounded),
                          ),
                          label: 'Beranda',
                        ),
                        BottomNavigationBarItem(
                          icon: Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Icon(Icons.science_outlined),
                          ),
                          activeIcon: Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Icon(Icons.science),
                          ),
                          label: 'Simulasi',
                        ),
                        BottomNavigationBarItem(
                          icon: Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Icon(Icons.auto_awesome_outlined),
                          ),
                          activeIcon: Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Icon(Icons.auto_awesome),
                          ),
                          label: 'Insight AI',
                        ),
                        BottomNavigationBarItem(
                          icon: Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Icon(Icons.settings_outlined),
                          ),
                          activeIcon: Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Icon(Icons.settings),
                          ),
                          label: 'Pengaturan',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
