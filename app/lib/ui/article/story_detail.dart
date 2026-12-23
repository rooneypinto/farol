import '../../core/labels.dart';
import '../../core/material.dart';
import '../../domain/models.dart';
import '../../state/app_state.dart';
import '../widgets/farol_widgets.dart';

/// Full reading view shared by the desktop two-pane layout and the mobile route.
class StoryDetail extends StatelessWidget {
  const StoryDetail({super.key, required this.story, required this.state});

  final Story story;
  final FarolAppState state;

  Future<void> _open(BuildContext context, String url) async {
    final ok = await state.openExternal(url);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir a ligação.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final report = story.verification;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Eyebrow(story.topics.first, color: scheme.primary),
                        for (final topic in story.topics.skip(1))
                          Eyebrow('· $topic'),
                        if (state.isDemoMode) const DemoPill(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      story.title,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 36,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      story.summary,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 17,
                        height: 1.6,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Divider(
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        SourceMark(source: story.source, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                story.source.name,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${story.source.domain} · '
                                '${Labels.relativeTime(story.publishedAt)}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TrustBadge(
                          risk: report.risk,
                          status: report.status,
                          isOpinion: story.isOpinion,
                        ),
                        Text(
                          '${Labels.readTime(story.readingMinutes)} · '
                          '${Labels.status(report.status)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _TrustPanel(story: story, state: state),
                    const SizedBox(height: 16),
                    _WhyCard(story: story, state: state),
                    const SizedBox(height: 22),
                    OutlinedButton.icon(
                      onPressed: () => _open(context, story.url),
                      icon: const Icon(Icons.open_in_new_rounded, size: 17),
                      label: const Text('Ler na fonte original'),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 15,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.isDemoMode
                                ? 'Conteúdo de demonstração. Fontes, histórias '
                                      'e fact-checks são fictícios e usam '
                                      'domínios .example reservados para '
                                      'documentação.'
                                : 'Título e resumo recolhidos automaticamente '
                                      'do feed público do editor. O artigo '
                                      'completo pertence ao editor; abra a '
                                      'fonte para ler.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _AudioDock(story: story, state: state),
      ],
    );
  }
}

class _TrustPanel extends StatelessWidget {
  const _TrustPanel({required this.story, required this.state});

  final Story story;
  final FarolAppState state;

  Future<void> _open(BuildContext context, String url) async {
    final ok = await state.openExternal(url);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir a ligação.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final report = story.verification;
    final palette = trustPalette(context, report.risk);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fact_check_outlined,
                size: 19,
                color: palette.foreground,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Confiança explicada',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                Labels.relativeTime(report.checkedAt),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            Labels.status(report.status),
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(report.summary, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          for (var i = 0; i < report.evidence.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(
                  color: scheme.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: palette.foreground,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.evidence[i].label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        report.evidence[i].detail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (report.factCheckUrl != null) ...[
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: () => _open(context, report.factCheckUrl!),
              icon: const Icon(Icons.verified_outlined, size: 17),
              label: const Text('Ver fact-check original'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Indicador automático e explicável. Não é um veredicto '
                    'de verdade nem substitui a leitura da fonte.',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WhyCard extends StatelessWidget {
  const _WhyCard({required this.story, required this.state});

  final Story story;
  final FarolAppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedTopics = state.preferences.topics;
    final matched = story.topics.where(selectedTopics.contains).toList();
    final message = selectedTopics.isEmpty
        ? 'Não tem temas restringidos: todas as histórias são elegíveis '
              'para o briefing de hoje.'
        : matched.isNotEmpty
        ? 'Corresponde aos temas que escolheu: ${matched.join(', ')}. '
              'O ranking dá prioridade a temas escolhidos, notícias '
              'recentes e factos corroborados por várias fontes.'
        : 'Este tema não está nos seus interesses. Ajuste os temas em '
              'Preferências para refinar o briefing.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome_outlined, size: 18, color: scheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Porque está a ver isto',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioDock extends StatelessWidget {
  const _AudioDock({required this.story, required this.state});

  final Story story;
  final FarolAppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final speaking = state.isSpeakingStory(story.id);
    final paused = state.speechPaused;
    final rate = state.preferences.speechRate
        .toStringAsFixed(1)
        .replaceAll('.', ',');

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: speaking
                      ? scheme.primary
                      : scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  speaking
                      ? (paused
                            ? Icons.pause_rounded
                            : Icons.graphic_eq_rounded)
                      : Icons.headphones_rounded,
                  size: 20,
                  color: speaking ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      speaking
                          ? (paused ? 'Leitura em pausa' : 'A ler em voz alta')
                          : 'Ouça este artigo',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Voz do dispositivo · ritmo $rate',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (speaking) ...[
                IconButton(
                  onPressed: () => state.toggleSpeechPause(),
                  tooltip: paused ? 'Retomar leitura' : 'Pausar leitura',
                  icon: Icon(
                    paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  ),
                ),
                IconButton(
                  onPressed: () => state.stopSpeech(),
                  tooltip: 'Parar leitura',
                  icon: const Icon(Icons.stop_rounded),
                ),
              ] else
                FilledButton.icon(
                  onPressed: () => state.speakStory(story),
                  icon: const Icon(Icons.volume_up_rounded, size: 18),
                  label: const Text('Ouvir'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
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

/// Mobile route that hosts [StoryDetail].
class ArticlePage extends StatelessWidget {
  const ArticlePage({super.key, required this.story, required this.state});

  final Story story;
  final FarolAppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              tooltip: 'Voltar',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            title: const BrandWordmark(size: 22),
            centerTitle: false,
          ),
          body: StoryDetail(story: story, state: state),
        );
      },
    );
  }
}
