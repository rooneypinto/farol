import '../../core/material.dart';
import '../../domain/user_preferences.dart';
import '../../l10n/farol_strings.dart';
import '../../services/speech_service.dart';
import '../../state/app_state.dart';

/// Voice and speed picker shared by Preferences and the article audio dock.
class VoiceSpeedControls extends StatelessWidget {
  const VoiceSpeedControls({super.key, required this.state});

  final FarolAppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.l10n;
    final preferences = state.preferences;
    final selectedVoiceKey =
        preferences.voiceName == null || preferences.voiceLocale == null
        ? ''
        : '${preferences.voiceName}|${preferences.voiceLocale}';
    final voiceValue =
        state.availableVoices.any((voice) => voice.key == selectedVoiceKey)
        ? selectedVoiceKey
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.t('speed_label'),
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in UserPreferences.speechRateOptions)
              _SpeedChip(
                label: s.formatSpeed(option),
                selected: (preferences.speechRate - option).abs() < 0.001,
                onToggle: () => state.setSpeechRate(option),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          s.t('voice_choose'),
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey('voice-$voiceValue-${state.availableVoices.length}'),
          initialValue: voiceValue,
          isExpanded: true,
          decoration: InputDecoration(
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
          ),
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(s.t('voice_auto'), overflow: TextOverflow.ellipsis),
            ),
            for (final voice in state.availableVoices)
              DropdownMenuItem(
                value: voice.key,
                child: Text(
                  _voiceLabel(voice),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            if (value == null) return;
            if (value.isEmpty) {
              state.setVoice(null);
            } else {
              for (final voice in state.availableVoices) {
                if (voice.key == value) {
                  state.setVoice(voice);
                  break;
                }
              }
            }
          },
        ),
        if (!state.isLoadingVoices && state.availableVoices.isEmpty) ...[
          const SizedBox(height: 8),
          Text(
            s.t('voice_none'),
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          s.t('voice_note'),
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

/// Opens the compact voice/speed picker from the article audio dock.
Future<void> showVoiceSpeedSheet(BuildContext context, FarolAppState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (sheetContext) => ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final s = context.l10n;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('voice_speed_title'),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(s.t('voice_subtitle'), style: theme.textTheme.bodySmall),
                const SizedBox(height: 16),
                VoiceSpeedControls(state: state),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(s.t('close')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

String _voiceLabel(SpeechVoice voice) {
  var quality = voice.quality.trim();
  if (quality.isEmpty || quality == 'default' || quality == 'unknown') {
    return '${voice.name} · ${voice.locale}';
  }
  quality = '${quality[0].toUpperCase()}${quality.substring(1)}';
  return '${voice.name} · ${voice.locale} · $quality';
}

class _SpeedChip extends StatelessWidget {
  const _SpeedChip({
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
