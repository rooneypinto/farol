import '../core/material.dart';
import '../l10n/farol_strings.dart';
import '../state/app_state.dart';
import 'briefing/briefing_page.dart';
import 'preferences/preferences_page.dart';
import 'widgets/farol_widgets.dart';
import 'widgets/weather_panel.dart';

/// Responsive shell: bottom navigation on phones/tablets, a slim editorial
/// sidebar on desktop widths.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});

  final FarolAppState state;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _select(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  void _openPreferences() => _select(1);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1080;
            final pages = IndexedStack(
              index: _index,
              children: [
                BriefingPage(
                  state: widget.state,
                  wide: wide,
                  onOpenPreferences: _openPreferences,
                ),
                PreferencesPage(state: widget.state, showBrand: !wide),
              ],
            );

            if (wide) {
              return Scaffold(
                body: Row(
                  children: [
                    _SideNav(
                      selectedIndex: _index,
                      onSelected: _select,
                      isDemoMode: widget.state.isDemoMode,
                      languageCode: widget.state.languageCode,
                      onSelectLanguage: widget.state.setLanguage,
                      state: widget.state,
                    ),
                    VerticalDivider(
                      width: 1,
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                    Expanded(child: pages),
                  ],
                ),
              );
            }

            return Scaffold(
              body: pages,
              bottomNavigationBar: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: _select,
                destinations: [
                  NavigationDestination(
                    icon: Icon(Icons.wb_sunny_outlined),
                    selectedIcon: Icon(Icons.wb_sunny_rounded),
                    label: context.l10n.t('nav_today'),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.tune_outlined),
                    selectedIcon: Icon(Icons.tune_rounded),
                    label: context.l10n.t('nav_preferences'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.selectedIndex,
    required this.onSelected,
    required this.isDemoMode,
    required this.languageCode,
    required this.onSelectLanguage,
    required this.state,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool isDemoMode;
  final String languageCode;
  final ValueChanged<String> onSelectLanguage;
  final FarolAppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: 236,
      color: scheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 28, 16, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: BrandWordmark(size: 30),
              ),
              const SizedBox(height: 34),
              _SideNavItem(
                icon: Icons.wb_sunny_outlined,
                label: context.l10n.t('nav_today'),
                selected: selectedIndex == 0,
                onTap: () => onSelected(0),
              ),
              const SizedBox(height: 6),
              _SideNavItem(
                icon: Icons.tune_rounded,
                label: context.l10n.t('nav_preferences'),
                selected: selectedIndex == 1,
                onTap: () => onSelected(1),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.weatherEnabled) ...[
                      WeatherSidebarCard(state: state),
                      const SizedBox(height: 14),
                    ],
                    LanguageMenuButton(
                      languageCode: languageCode,
                      onSelected: onSelectLanguage,
                    ),
                    const SizedBox(height: 14),
                    if (isDemoMode) ...[
                      const DemoPill(),
                      const SizedBox(height: 10),
                      Text(
                        context.l10n.t('side_demo'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                        ),
                      ),
                    ] else
                      Text(
                        context.l10n.t('side_live'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected
          ? scheme.primaryContainer.withValues(alpha: 0.6)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
