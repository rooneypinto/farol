import '../../core/material.dart';
import '../../core/theme.dart';
import '../../domain/models.dart';
import '../../l10n/farol_strings.dart';

/// Wordmark: editorial serif with a beacon dot.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.size = 28, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = onDark ? const Color(0xFFFFF7EA) : scheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'farol',
          style: TextStyle(
            fontFamily: 'Newsreader',
            fontSize: size,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            height: 1,
            color: color,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: size * 0.07, bottom: size * 0.08),
          child: Container(
            width: size * 0.22,
            height: size * 0.22,
            decoration: const BoxDecoration(
              color: FarolColors.beacon,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class DemoPill extends StatelessWidget {
  const DemoPill({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.12)
            : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: 0.18)
              : scheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Text(
        'DEMO',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
          color: onDark ? const Color(0xFFEADFCF) : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class SourceMark extends StatelessWidget {
  const SourceMark({super.key, required this.source, this.size = 36});

  final NewsSource source;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = source.name.trim().isEmpty
        ? '?'
        : source.name.trim().substring(0, 1).toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: size * 0.5,
          fontWeight: FontWeight.w700,
          height: 1,
          color: scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class TrustPalette {
  const TrustPalette({required this.foreground, required this.background});

  final Color foreground;
  final Color background;
}

TrustPalette trustPalette(BuildContext context, RiskLevel risk) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  switch (risk) {
    case RiskLevel.low:
      return dark
          ? const TrustPalette(
              foreground: Color(0xFF9AE0C2),
              background: Color(0xFF16352B),
            )
          : const TrustPalette(
              foreground: Color(0xFF1C6E52),
              background: Color(0xFFE3F2EB),
            );
    case RiskLevel.uncertain:
      return dark
          ? const TrustPalette(
              foreground: Color(0xFFF3C98A),
              background: Color(0xFF3B2D15),
            )
          : const TrustPalette(
              foreground: Color(0xFF8A5A12),
              background: Color(0xFFFBEFD9),
            );
    case RiskLevel.high:
      return dark
          ? const TrustPalette(
              foreground: Color(0xFFFFB7AC),
              background: Color(0xFF4A211D),
            )
          : const TrustPalette(
              foreground: Color(0xFFA43728),
              background: Color(0xFFF9E3DE),
            );
    case RiskLevel.unassessed:
      return dark
          ? const TrustPalette(
              foreground: Color(0xFFB7C4CC),
              background: Color(0xFF24323A),
            )
          : const TrustPalette(
              foreground: Color(0xFF52616B),
              background: Color(0xFFE8EDF0),
            );
  }
}

class TrustBadge extends StatelessWidget {
  const TrustBadge({
    super.key,
    required this.risk,
    this.status,
    this.isOpinion = false,
  });

  final RiskLevel risk;
  final FactCheckStatus? status;
  final bool isOpinion;

  @override
  Widget build(BuildContext context) {
    final palette = trustPalette(context, risk);
    final label = isOpinion || status == FactCheckStatus.opinion
        ? context.l10n.t('opinion')
        : context.l10n.riskLabel(risk);
    final IconData icon = isOpinion || status == FactCheckStatus.opinion
        ? Icons.forum_outlined
        : switch (risk) {
            RiskLevel.low => Icons.verified_rounded,
            RiskLevel.uncertain => Icons.help_outline_rounded,
            RiskLevel.high => Icons.report_gmailerrorred_rounded,
            RiskLevel.unassessed => Icons.horizontal_rule_rounded,
          };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: palette.foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: palette.foreground,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small uppercase section label used throughout the editorial layout.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
        color: color ?? scheme.onSurfaceVariant,
        height: 1.2,
      ),
    );
  }
}

/// A compact language menu for the home header and desktop sidebar.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({
    super.key,
    required this.languageCode,
    required this.onSelected,
  });

  final String languageCode;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = FarolStrings.languageNames[languageCode] ?? languageCode;
    return PopupMenuButton<String>(
      tooltip: context.l10n.t('language_title'),
      initialValue: languageCode,
      onSelected: onSelected,
      position: PopupMenuPosition.under,
      itemBuilder: (context) => [
        for (final code in FarolStrings.supportedCodes)
          PopupMenuItem<String>(
            value: code,
            height: 42,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: code == languageCode
                      ? Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: scheme.primary,
                        )
                      : null,
                ),
                Text(
                  FarolStrings.languageNames[code] ?? code,
                  style: TextStyle(
                    fontWeight: code == languageCode
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.language_rounded,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              name,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.expand_more_rounded,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared app footer with licence, local-first reminder and AI attribution.
class FarolFooter extends StatelessWidget {
  const FarolFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Text(
        context.l10n.t('app_footer'),
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 10.5,
          height: 1.5,
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}
