import '../../core/material.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../../l10n/farol_strings.dart';
import '../../state/app_state.dart';
import '../article/story_detail.dart';
import '../widgets/farol_widgets.dart';

/// Today's briefing. Uses a two-pane layout on large screens and a single
/// scrolling feed that pushes a reading route on phones.
class BriefingPage extends StatefulWidget {
  const BriefingPage({
    super.key,
    required this.state,
    required this.wide,
    required this.onOpenPreferences,
  });

  final FarolAppState state;
  final bool wide;
  final VoidCallback onOpenPreferences;

  @override
  State<BriefingPage> createState() => _BriefingPageState();
}

class _BriefingPageState extends State<BriefingPage> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        if (state.isLoading || state.isSwitchingLanguage) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.errorMessage != null && state.allStories.isEmpty) {
          return _ErrorView(state: state);
        }
        final stories = state.stories;
        if (!widget.wide) {
          return _BriefingFeed(
            state: state,
            stories: stories,
            showBrand: true,
            selectedId: null,
            onSelect: (story) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ArticlePage(story: story, state: state),
                ),
              );
            },
            onOpenPreferences: widget.onOpenPreferences,
          );
        }

        Story? selected;
        for (final story in stories) {
          if (story.id == _selectedId) {
            selected = story;
            break;
          }
        }
        selected ??= stories.isNotEmpty ? stories.first : null;

        final scheme = Theme.of(context).colorScheme;
        return Row(
          children: [
            SizedBox(
              width: 440,
              child: _BriefingFeed(
                state: state,
                stories: stories,
                showBrand: false,
                selectedId: selected?.id,
                onSelect: (story) => setState(() => _selectedId = story.id),
                onOpenPreferences: widget.onOpenPreferences,
              ),
            ),
            VerticalDivider(
              width: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
            Expanded(
              child: ColoredBox(
                color: scheme.surface,
                child: selected == null
                    ? const _BlankDetail()
                    : StoryDetail(
                        key: ValueKey(selected.id),
                        story: selected,
                        state: state,
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BriefingFeed extends StatelessWidget {
  const _BriefingFeed({
    required this.state,
    required this.stories,
    required this.showBrand,
    required this.selectedId,
    required this.onSelect,
    required this.onOpenPreferences,
  });

  final FarolAppState state;
  final List<Story> stories;
  final bool showBrand;
  final String? selectedId;
  final ValueChanged<Story> onSelect;
  final VoidCallback onOpenPreferences;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final s = context.l10n;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showBrand) ...[
                  Row(
                    children: [
                      const BrandWordmark(size: 32),
                      const Spacer(),
                      LanguageMenuButton(
                        languageCode: state.languageCode,
                        onSelected: state.setLanguage,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                Eyebrow(s.longDate(now), color: scheme.primary),
                const SizedBox(height: 10),
                Text(
                  '${s.greeting(now)}.',
                  style: theme.textTheme.displayMedium?.copyWith(fontSize: 38),
                ),
                const SizedBox(height: 6),
                Text(
                  s.t('briefing_subtitle'),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 22),
                _BriefingHero(state: state),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Text(
                      s.t('featured'),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 21,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      s.t(
                        stories.length == 1 ? 'stories_one' : 'stories_many',
                        {'count': '${stories.length}'},
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (stories.isEmpty)
                  _EmptyFeed(onOpenPreferences: onOpenPreferences)
                else
                  for (final story in stories)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _StoryCard(
                        story: story,
                        selected: story.id == selectedId,
                        onTap: () => onSelect(story),
                      ),
                    ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.t(state.isDemoMode ? 'demo_footer' : 'live_footer'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const FarolFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BriefingHero extends StatelessWidget {
  const _BriefingHero({required this.state});

  final FarolAppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stories = state.stories;
    final minutes = state.totalReadingMinutes;
    final reading = state.isReadingBriefing;
    final paused = state.speechPaused;
    final s = context.l10n;
    final beaconButtonStyle = FilledButton.styleFrom(
      backgroundColor: FarolColors.beaconSoft,
      foregroundColor: const Color(0xFF2A1A05),
      disabledBackgroundColor: FarolColors.beaconSoft.withValues(alpha: 0.35),
      disabledForegroundColor: const Color(0xFF2A1A05),
    );

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF0B3E3A), Color(0xFF0F655D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D5C55).withValues(alpha: 0.22),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: FarolColors.beaconSoft.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.light_mode_rounded,
                  size: 16,
                  color: FarolColors.beaconSoft,
                ),
              ),
              const SizedBox(width: 9),
              Eyebrow(s.t('hero_eyebrow'), color: FarolColors.beaconSoft),
              const Spacer(),
              if (state.isDemoMode) const DemoPill(onDark: true),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            stories.isEmpty
                ? s.t('hero_empty_title')
                : s.t(
                    stories.length == 1
                        ? 'hero_summary_one'
                        : 'hero_summary_many',
                    {'count': '${stories.length}', 'minutes': '$minutes'},
                  ),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: const Color(0xFFFFF7EA),
              height: 1.15,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            s.t(state.isDemoMode ? 'hero_demo_tagline' : 'hero_live_tagline'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFFB9D4CF),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          if (reading)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: state.toggleSpeechPause,
                  icon: Icon(
                    paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                    size: 18,
                  ),
                  label: Text(paused ? s.t('resume') : s.t('pause')),
                  style: beaconButtonStyle,
                ),
                OutlinedButton.icon(
                  onPressed: state.stopSpeech,
                  icon: const Icon(Icons.stop_rounded, size: 18),
                  label: Text(s.t('stop')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFFF7EA),
                    side: const BorderSide(color: Color(0x66FFF7EA)),
                  ),
                ),
              ],
            )
          else
            FilledButton.icon(
              onPressed: stories.isEmpty ? null : () => state.readBriefing(),
              icon: const Icon(Icons.volume_up_rounded, size: 18),
              label: Text(s.t('listen_briefing')),
              style: beaconButtonStyle,
            ),
        ],
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.story,
    required this.selected,
    required this.onTap,
  });

  final Story story;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final background = selected
        ? scheme.primaryContainer.withValues(alpha: dark ? 0.55 : 0.5)
        : (dark ? scheme.surfaceContainerLow : scheme.surfaceContainerLowest);
    final border = selected
        ? scheme.primary.withValues(alpha: 0.55)
        : scheme.outlineVariant.withValues(alpha: 0.45);
    final s = context.l10n;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SourceMark(source: story.source, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.sourceLabel(story.source),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TrustBadge(
                    risk: story.verification.risk,
                    status: story.verification.status,
                    isOpinion: story.isOpinion,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                story.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: 21,
                  height: 1.18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                story.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${s.topicLabel(story.topics.first)} · '
                      '${s.relativeTime(story.publishedAt)} · '
                      '${story.readingMinutes} min',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed({required this.onOpenPreferences});

  final VoidCallback onOpenPreferences;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(Icons.tune_rounded, size: 28, color: scheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            s.t('empty_title'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            s.t('empty_body'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onOpenPreferences,
            child: Text(s.t('adjust_preferences')),
          ),
        ],
      ),
    );
  }
}

class _BlankDetail extends StatelessWidget {
  const _BlankDetail();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = context.l10n;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.chrome_reader_mode_outlined,
            size: 34,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(s.t('blank_title'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(s.t('blank_body'), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.state});

  final FarolAppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 34,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              s.t('error_title'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              state.errorMessage ?? '',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: state.retry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(s.t('retry')),
            ),
          ],
        ),
      ),
    );
  }
}
