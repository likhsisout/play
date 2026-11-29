import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/design_tokens.dart';
import '../blocs/library_bloc.dart';
import '../blocs/library_event.dart';
import '../widgets/player_panel.dart';
import 'home_page.dart';
import 'library_page.dart';
import 'search_page.dart';
import 'settings_page.dart';

/// Top-level Material 3 Expressive Main Scaffold with BitChord-inspired bottom navigation bar
/// and continuous floating frosted [PlayerPanel].
///
/// Features:
/// 1. 4 core destinations: Home (Listen Now), Library, Search, Settings
/// 2. Smooth [SharedAxisTransition] tab switching motion physics
/// 3. Seamless draggable miniplayer-to-full-player expansion
class MainScaffoldPage extends StatefulWidget {
  const MainScaffoldPage({super.key});

  @override
  State<MainScaffoldPage> createState() => _MainScaffoldPageState();
}

class _MainScaffoldPageState extends State<MainScaffoldPage>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late final AnimationController _playerPanelController;

  @override
  void initState() {
    super.initState();
    _playerPanelController = AnimationController(
      vsync: this,
      duration: DesignTokens.durationStandard,
    );
  }

  @override
  void dispose() {
    _playerPanelController.dispose();
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);

    if (index == 1) {
      context.read<LibraryBloc>().add(const FilterCategoryEvent('Tracks'));
    }
  }

  Widget _buildTabPage(int index) {
    switch (index) {
      case 0:
        return HomePage(
          onNavigateToLibrary: () => _onDestinationSelected(1),
        );
      case 1:
        return const LibraryPage(initialCategory: 'Tracks');
      case 2:
        return const SearchPage();
      case 3:
        return const SettingsPage();
      default:
        return HomePage(
          onNavigateToLibrary: () => _onDestinationSelected(1),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomBarHeight = 80.0 + MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Stack(
        children: [
          // Tab Content with Material 3 SharedAxis Transition
          Positioned.fill(
            child: PageTransitionSwitcher(
              duration: const Duration(milliseconds: 320),
              reverse: false,
              transitionBuilder: (child, primaryAnimation, secondaryAnimation) {
                return SharedAxisTransition(
                  animation: primaryAnimation,
                  secondaryAnimation: secondaryAnimation,
                  transitionType: SharedAxisTransitionType.horizontal,
                  child: child,
                );
              },
              child: KeyedSubtree(
                key: ValueKey<int>(_selectedIndex),
                child: _buildTabPage(_selectedIndex),
              ),
            ),
          ),

          // Expressive M3 Navigation Bar (animates down when player expands)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedBuilder(
              animation: _playerPanelController,
              builder: (context, child) {
                final t = _playerPanelController.value;
                return Transform.translate(
                  offset: Offset(0, t * 100),
                  child: Opacity(
                    opacity: (1.0 - t * 2.0).clamp(0.0, 1.0),
                    child: child,
                  ),
                );
              },
              child: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _onDestinationSelected,
                backgroundColor: colorScheme.surfaceContainer,
                elevation: 0,
                indicatorColor: colorScheme.secondaryContainer,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.play_circle_outline_rounded),
                    selectedIcon: Icon(Icons.play_circle_filled_rounded),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.library_music_outlined),
                    selectedIcon: Icon(Icons.library_music_rounded),
                    label: 'Library',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.search_rounded),
                    selectedIcon: Icon(Icons.search_rounded),
                    label: 'Search',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.tune_rounded),
                    selectedIcon: Icon(Icons.tune_rounded),
                    label: 'Settings',
                  ),
                ],
              ),
            ),
          ),

          // Continuous Draggable Floating Frosted Player Panel
          PlayerPanel(
            controller: _playerPanelController,
            bottomBarHeight: bottomBarHeight,
          ),
        ],
      ),
    );
  }
}
