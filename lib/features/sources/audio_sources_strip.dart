import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design/tokens/brutal.dart';
import '../../design/tokens/tokens.dart';
import '../../l10n/l10n.dart';

/// Compact horizontal shelf launching Euphony's multi-source audio hubs:
/// Radio Browser, Podcasts, Audiobooks, and Local Audio Files.
class AudioSourcesStrip extends StatelessWidget {
  const AudioSourcesStrip({super.key, this.padding});

  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = [
      (
        label: l10n.sourceRadioTitle,
        icon: Icons.radio_rounded,
        color: const Color(0xFFEC4899),
        route: '/radio',
      ),
      (
        label: l10n.sourcePodcastsTitle,
        icon: Icons.podcasts_rounded,
        color: EuBrutal.accent,
        route: '/podcasts',
      ),
      (
        label: l10n.sourceAudiobooksTitle,
        icon: Icons.auto_stories_rounded,
        color: const Color(0xFFF59E0B),
        route: '/audiobooks',
      ),
      (
        label: l10n.sourceLocalTitle,
        icon: Icons.audio_file_rounded,
        color: const Color(0xFF10B981),
        route: '/local',
      ),
    ];

    return Padding(
      padding:
          padding ??
          const EdgeInsets.fromLTRB(
            EuSpace.screenGutter,
            EuSpace.md,
            EuSpace.screenGutter,
            EuSpace.xs,
          ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              _SourcePill(
                label: entries[i].label,
                icon: entries[i].icon,
                accentColor: entries[i].color,
                onTap: () => context.push(entries[i].route),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SourcePill extends StatelessWidget {
  const _SourcePill({
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: accentColor.withValues(alpha: isDark ? 0.45 : 0.35),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: context.eu.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
