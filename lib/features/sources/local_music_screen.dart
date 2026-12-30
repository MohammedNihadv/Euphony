import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/media_sources_providers.dart';
import '../../design/tokens/brutal.dart';
import '../../design/tokens/tokens.dart';
import '../../design/widgets/brand_badge.dart';
import '../../l10n/l10n.dart';
import '../../playback/player_provider.dart';

class LocalMusicScreen extends ConsumerStatefulWidget {
  const LocalMusicScreen({super.key});

  @override
  ConsumerState<LocalMusicScreen> createState() => _LocalMusicScreenState();
}

class _LocalMusicScreenState extends ConsumerState<LocalMusicScreen> {
  final _filterController = TextEditingController();
  bool _scanning = false;

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: const [
        'mp3',
        'm4a',
        'm4b',
        'flac',
        'ogg',
        'opus',
        'wav',
        'aac',
        'wma',
      ],
    );
    if (result == null || !mounted) return;
    final paths = result.paths.whereType<String>().toList();
    if (paths.isEmpty) return;

    final added = await ref
        .read(localTracksProvider.notifier)
        .addFilePaths(paths);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.sourceLocalAddedCount(added))),
      );
    }
  }

  Future<void> _scanFolder() async {
    final dirPath = await FilePicker.platform.getDirectoryPath();
    if (dirPath == null || dirPath.trim().isEmpty || !mounted) return;
    setState(() => _scanning = true);
    try {
      final added = await ref
          .read(localTracksProvider.notifier)
          .scanFolder(dirPath);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sourceLocalAddedCount(added))),
        );
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tracks = ref.watch(localTracksProvider);
    final activeSong = ref.watch(activeSongProvider);
    final query = _filterController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? tracks
        : tracks
              .where(
                (t) =>
                    t.title.toLowerCase().contains(query) ||
                    t.artistNames.toLowerCase().contains(query) ||
                    (t.albumTitle?.toLowerCase().contains(query) ?? false),
              )
              .toList(growable: false);

    final supportsDirectoryPicker =
        !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: EuphonyGlassIconButton(
              icon: Icons.arrow_back_rounded,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        title: EuphonyPageCapsule(
          label: l10n.sourceLocalTitle,
          icon: Icons.audio_file_rounded,
        ),
        actions: [
          if (tracks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: EuphonyGlassIconButton(
                icon: Icons.delete_sweep_outlined,
                tooltip: l10n.actionClear,
                onPressed: () =>
                    ref.read(localTracksProvider.notifier).clearAll(),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height:
                        MediaQuery.of(context).padding.top + 64 + EuSpace.sm,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: EuSpace.screenGutter,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _pickFiles,
                                icon: const Icon(Icons.add_rounded),
                                label: Text(l10n.sourceLocalPickFiles),
                              ),
                            ),
                            if (supportsDirectoryPicker) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _scanning ? null : _scanFolder,
                                  icon: _scanning
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.create_new_folder_outlined,
                                        ),
                                  label: Text(l10n.sourceLocalScanFolder),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (tracks.isNotEmpty) ...[
                          const SizedBox(height: EuSpace.md),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _filterController,
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    hintText: l10n.sourceLocalFilterHint,
                                    prefixIcon: const Icon(
                                      Icons.filter_list_rounded,
                                    ),
                                    isDense: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              IconButton.filledTonal(
                                onPressed: () => ref
                                    .read(playerControllerProvider)
                                    .playQueue(filtered),
                                icon: const Icon(Icons.play_arrow_rounded),
                                tooltip: l10n.actionPlayAll,
                              ),
                              const SizedBox(width: 6),
                              IconButton.filledTonal(
                                onPressed: () => ref
                                    .read(playerControllerProvider)
                                    .playQueue(filtered, shuffle: true),
                                icon: const Icon(Icons.shuffle_rounded),
                                tooltip: l10n.actionShuffle,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: EuSpace.md)),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(EuSpace.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.folder_copy_outlined,
                              size: 56,
                              color: EuBrutal.accent,
                            ),
                            const SizedBox(height: EuSpace.md),
                            Text(
                              l10n.sourceLocalEmptyTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: EuSpace.xs),
                            Text(
                              l10n.sourceLocalEmptySub,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      EuSpace.screenGutter,
                      0,
                      EuSpace.screenGutter,
                      180,
                    ),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final track = filtered[idx];
                        final isCurrent = activeSong?.id == track.id;
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isCurrent
                                  ? EuBrutal.accent
                                  : (isDark
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : Colors.black.withValues(alpha: 0.07)),
                            ),
                          ),
                          leading: CircleAvatar(
                            backgroundColor: EuBrutal.accent.withValues(
                              alpha: 0.14,
                            ),
                            child: Icon(
                              track.isSpokenWord
                                  ? Icons.auto_stories_rounded
                                  : Icons.music_note_rounded,
                              color: EuBrutal.accent,
                            ),
                          ),
                          title: Text(
                            track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            [
                              track.artistNames,
                              track.albumTitle ?? '',
                            ].where((p) => p.isNotEmpty).join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () => ref
                                .read(localTracksProvider.notifier)
                                .removeTrack(track.id),
                          ),
                          onTap: () => ref
                              .read(playerControllerProvider)
                              .playQueue(filtered, startIndex: idx),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
