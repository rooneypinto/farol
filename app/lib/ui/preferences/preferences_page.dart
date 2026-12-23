import '../../core/material.dart';
import '../../l10n/farol_strings.dart';
import '../../state/app_state.dart';
import '../widgets/farol_widgets.dart';

class PreferencesPage extends StatelessWidget {
  const PreferencesPage({
    super.key,
    required this.state,
    required this.showBrand,
  });

  final FarolAppState state;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final preferences = state.preferences;
        final topics = state.allTopics;
        final sources = state.sources;
        final s = context.l10n;

        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showBrand) ...[
                      const BrandWordmark(size: 32),
                      const SizedBox(height: 24),
                    ],
                    Eyebrow(s.t('pref_eyebrow'), color: scheme.primary),
                    const SizedBox(height: 10),
                    Text(
                      s.t('pref_title'),
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontSize: 38,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.t('pref_subtitle'),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _PreferenceCard(
                      title: s.t('language_title'),
                      subtitle: s.t('language_subtitle'),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final code in FarolStrings.supportedCodes)
                            _TopicChip(
                              label: FarolStrings.languageNames[code] ?? code,
                              selected: state.languageCode == code,
                              onToggle: () => state.setLanguage(code),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _PreferenceCard(
                      title: s.t('topics_title'),
                      subtitle: s.t('topics_subtitle'),
                      child: topics.isEmpty
                          ? Text(
                              s.t('topics_empty'),
                              style: theme.textTheme.bodySmall,
                            )
                          : Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final topic in topics)
                                  _TopicChip(
                                    label: s.topicLabel(topic),
                                    selected: preferences.topics.contains(
                                      topic,
                                    ),
                                    onToggle: () => state.toggleTopic(topic),
                                  ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 14),
                    _PreferenceCard(
                      title: s.t('sources_title'),
                      subtitle: s.t('sources_subtitle'),
                      child: sources.isEmpty
                          ? Text(
                              s.t('sources_empty'),
                              style: theme.textTheme.bodySmall,
                            )
                          : Column(
                              children: [
                                for (var i = 0; i < sources.length; i++) ...[
                                  if (i > 0)
                                    Divider(
                                      color: scheme.outlineVariant.withValues(
                                        alpha: 0.45,
                                      ),
                                    ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        SourceMark(source: sources[i]),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                sources[i].name,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${sources[i].domain} · '
                                                '${sources[i].reputation == null ? s.t('reputation_unrated') : s.t('reputation_score', {'score': '${sources[i].reputation}'})}',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(fontSize: 11.5),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Semantics(
                                          label: s.t('include_source', {
                                            'name': sources[i].name,
                                          }),
                                          child: Switch.adaptive(
                                            value: !preferences.mutedSourceIds
                                                .contains(sources[i].id),
                                            onChanged: (_) => state
                                                .toggleSource(sources[i].id),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                    ),
                    const SizedBox(height: 14),
                    _PreferenceCard(
                      title: s.t('voice_title'),
                      subtitle: s.t('voice_subtitle'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SegmentedButton<double>(
                            showSelectedIcon: false,
                            expandedInsets: EdgeInsets.zero,
                            segments: [
                              ButtonSegment(
                                value: 0.4,
                                label: Text(s.t('voice_slow')),
                              ),
                              ButtonSegment(
                                value: 0.5,
                                label: Text(s.t('voice_normal')),
                              ),
                              ButtonSegment(
                                value: 0.6,
                                label: Text(s.t('voice_fast')),
                              ),
                            ],
                            selected: {_nearestRate(preferences.speechRate)},
                            onSelectionChanged: (values) =>
                                state.setSpeechRate(values.first),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.t('voice_note'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _PreferenceCard(
                      title: s.t('appearance_title'),
                      subtitle: s.t('appearance_subtitle'),
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        expandedInsets: EdgeInsets.zero,
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(s.t('theme_light')),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(s.t('theme_dark')),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(s.t('theme_system')),
                          ),
                        ],
                        selected: {preferences.themeMode},
                        onSelectionChanged: (values) =>
                            state.setThemeMode(values.first),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            size: 20,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.t('privacy_title'),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: 14.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.t('privacy_body'),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

double _nearestRate(double rate) {
  const allowed = [0.4, 0.5, 0.6];
  var best = allowed.first;
  var bestDelta = (rate - best).abs();
  for (final option in allowed.skip(1)) {
    final delta = (rate - option).abs();
    if (delta < bestDelta) {
      best = option;
      bestDelta = delta;
    }
  }
  return best;
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.label,
    required this.selected,
    required this.onToggle,
  });

  final String label;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onToggle(),
      showCheckmark: false,
      selectedColor: scheme.primaryContainer,
      backgroundColor: scheme.surfaceContainerLow,
      side: BorderSide(
        color: selected
            ? scheme.primary.withValues(alpha: 0.45)
            : scheme.outlineVariant.withValues(alpha: 0.65),
      ),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      visualDensity: VisualDensity.comfortable,
    );
  }
}

class _PreferenceCard extends StatelessWidget {
  const _PreferenceCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark
            ? scheme.surfaceContainerLow
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(subtitle, style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
