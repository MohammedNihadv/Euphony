import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/media_sources_providers.dart';
import '../../design/tokens/brutal.dart';
import '../../design/tokens/tokens.dart';
import '../../design/widgets/brand_badge.dart';
import '../../domain/audio_sources.dart';
import '../../domain/song.dart';
import '../../l10n/l10n.dart';
import '../../playback/download_provider.dart';
import '../../playback/local_audio_service.dart';
import '../../playback/player_provider.dart';
import '../player/player_screen.dart';

class AudiobooksScreen extends ConsumerStatefulWidget {
  const AudiobooksScreen({super.key});

  @override
  ConsumerState<AudiobooksScreen> createState() => _AudiobooksScreenState();
}

class _AudiobooksScreenState extends ConsumerState<AudiobooksScreen> {
  final _searchController = TextEditingController();
  List<Audiobook> _catalog = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_loadFeatured());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFeatured() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(audiobookServiceProvider)
          .getFeaturedAudiobooks(limit: 24);
      if (!mounted) return;
      setState(() {
        _catalog = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(audiobookServiceProvider)
          .searchAudiobooks(query);
      if (!mounted) return;
      setState(() {
        _catalog = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _importLocalAudiobook() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: const [
        'm4b',
        'mp3',
        'm4a',
        'flac',
        'ogg',
        'opus',
        'wav',
        'aac',
      ],
    );
    if (result == null || !mounted) return;
    final paths = result.paths.whereType<String>().toList();
    if (paths.isEmpty) return;

    final firstPath = paths.first.replaceAll('\\', '/');
    final segments = firstPath.split('/').where((s) => s.isNotEmpty).toList();
    final suggestedTitle = segments.length >= 2
        ? segments[segments.length - 2]
        : 'Local Audiobook';

    final book = LocalAudioService.audiobookFromFiles(
      title: suggestedTitle,
      filePaths: paths,
    );
    await ref.read(savedAudiobooksProvider.notifier).addOrUpdate(book);
    if (mounted) {
      _openBookSheet(book);
    }
  }

  void _openBookSheet(Audiobook book) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AudiobookDetailSheet(book: book),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final savedBooks = ref.watch(savedAudiobooksProvider);
    final progressMap = ref.watch(playbackProgressProvider);
    final inProgress =
        progressMap.values
            .where((e) => !e.isCompleted && e.kind == SongKind.audiobook)
            .toList()
          ..sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));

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
          label: l10n.sourceAudiobooksTitle,
          icon: Icons.auto_stories_rounded,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: EuphonyGlassIconButton(
              icon: Icons.folder_open_rounded,
              tooltip: l10n.sourceAudiobooksImportLocal,
              onPressed: _importLocalAudiobook,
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
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF161626) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: _search,
                        decoration: InputDecoration(
                          hintText: l10n.sourceAudiobooksSearchHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    _loadFeatured();
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (inProgress.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        EuSpace.screenGutter,
                        EuSpace.lg,
                        EuSpace.screenGutter,
                        EuSpace.sm,
                      ),
                      child: Text(
                        l10n.sourceAudiobooksContinue,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 112,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: EuSpace.screenGutter,
                        ),
                        itemCount: inProgress.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, idx) {
                          final entry = inProgress[idx];
                          return SizedBox(
                            width: 260,
                            child: Material(
                              color: EuBrutal.accent.withValues(
                                alpha: isDark ? 0.16 : 0.10,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => ref
                                    .read(playerControllerProvider)
                                    .playSong(entry.toSong()),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        entry.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        entry.albumTitle ?? entry.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: LinearProgressIndicator(
                                              value: entry.progressFraction,
                                              minHeight: 4,
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                              color: EuBrutal.accent,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            formatPlaybackDuration(
                                              Duration(
                                                seconds: entry.positionSeconds,
                                              ),
                                            ),
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                if (savedBooks.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        EuSpace.screenGutter,
                        EuSpace.lg,
                        EuSpace.screenGutter,
                        EuSpace.sm,
                      ),
                      child: Text(
                        l10n.sourceAudiobooksMyBooks,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: EuSpace.screenGutter,
                    ),
                    sliver: SliverList.separated(
                      itemCount: savedBooks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final book = savedBooks[idx];
                        return _AudiobookTile(
                          book: book,
                          isSaved: true,
                          onTap: () => _openBookSheet(book),
                          onToggleSave: () => ref
                              .read(savedAudiobooksProvider.notifier)
                              .toggleSave(book),
                        );
                      },
                    ),
                  ),
                ],
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      EuSpace.screenGutter,
                      EuSpace.lg,
                      EuSpace.screenGutter,
                      EuSpace.sm,
                    ),
                    child: Text(
                      l10n.sourceAudiobooksPublicDomain,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                if (_loading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(color: EuBrutal.accent),
                    ),
                  )
                else if (_error != null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: FilledButton.icon(
                        onPressed: _loadFeatured,
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.actionRetry),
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
                      itemCount: _catalog.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final book = _catalog[idx];
                        final isSaved = savedBooks.any((b) => b.id == book.id);
                        return _AudiobookTile(
                          book: book,
                          isSaved: isSaved,
                          onTap: () => _openBookSheet(book),
                          onToggleSave: () => ref
                              .read(savedAudiobooksProvider.notifier)
                              .toggleSave(book),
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

class _AudiobookTile extends StatelessWidget {
  const _AudiobookTile({
    required this.book,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
  });

  final Audiobook book;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.white.withValues(alpha: 0.90),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : Colors.black.withValues(alpha: 0.08),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: book.artworkUrl.isNotEmpty
                      ? Image.network(
                          book.artworkUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _fallbackArt(),
                        )
                      : _fallbackArt(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (book.author.isNotEmpty) book.author,
                        if (book.totalTime.isNotEmpty) book.totalTime,
                        if (book.chapters.isNotEmpty)
                          '${book.chapters.length} chapters',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved ? EuBrutal.accent : null,
                ),
                onPressed: onToggleSave,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackArt() => Container(
    color: EuBrutal.accent.withValues(alpha: 0.16),
    child: const Icon(Icons.auto_stories_rounded, color: EuBrutal.accent),
  );
}

class _AudiobookDetailSheet extends ConsumerStatefulWidget {
  const _AudiobookDetailSheet({required this.book});

  final Audiobook book;

  @override
  ConsumerState<_AudiobookDetailSheet> createState() =>
      _AudiobookDetailSheetState();
}

class _AudiobookDetailSheetState extends ConsumerState<_AudiobookDetailSheet> {
  List<AudiobookChapter> _chapters = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadChapters());
  }

  Future<void> _loadChapters() async {
    if (widget.book.chapters.isNotEmpty) {
      _chapters = widget.book.chapters;
      _loading = false;
      return;
    }
    final resolved = await ref
        .read(audiobookServiceProvider)
        .fetchChapters(widget.book);
    if (!mounted) return;
    setState(() {
      _chapters = resolved;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final progressMap = ref.watch(playbackProgressProvider);
    final downloads = ref.watch(downloadedSongsProvider);
    final dlProgress = ref.watch(downloadProgressProvider);

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.85,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF12121D) : const Color(0xFFFBFBFF),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(EuSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (widget.book.author.isNotEmpty)
                        Text(
                          widget.book.author,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_chapters.isNotEmpty)
                  FilledButton.icon(
                    onPressed: () {
                      final queueSongs = _chapters
                          .map((c) => c.toSong())
                          .toList(growable: false);
                      ref.read(playerControllerProvider).playQueue(queueSongs);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(context.l10n.actionPlayAll),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: EuBrutal.accent),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(EuSpace.md),
                    itemCount: _chapters.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final ch = _chapters[idx];
                      final song = ch.toSong();
                      final resume = progressMap[song.id];
                      final isDl = downloads.any((d) => d.id == song.id);
                      final dlP = dlProgress[song.id];
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.black.withValues(alpha: 0.07),
                          ),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: EuBrutal.accent.withValues(
                            alpha: 0.14,
                          ),
                          child: Text(
                            '${ch.trackNumber}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: EuBrutal.accent,
                            ),
                          ),
                        ),
                        title: Text(
                          ch.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (ch.duration != null || resume != null)
                              Text(
                                [
                                  if (ch.duration != null)
                                    formatPlaybackDuration(ch.duration!),
                                  if (resume != null && !resume.isCompleted)
                                    'Resume ${formatPlaybackDuration(Duration(seconds: resume.positionSeconds))}',
                                ].join(' · '),
                              ),
                            if (resume != null &&
                                resume.progressFraction > 0 &&
                                !resume.isCompleted)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: LinearProgressIndicator(
                                  value: resume.progressFraction,
                                  minHeight: 3,
                                  color: EuBrutal.accent,
                                ),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!song.isLocalFile)
                              dlP != null
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : IconButton(
                                      icon: Icon(
                                        isDl
                                            ? Icons.check_circle_rounded
                                            : Icons
                                                  .download_for_offline_outlined,
                                        color: isDl ? Colors.green : null,
                                      ),
                                      onPressed: () {
                                        if (isDl) {
                                          ref
                                              .read(
                                                downloadedSongsProvider
                                                    .notifier,
                                              )
                                              .removeDownload(song.id);
                                        } else {
                                          ref
                                              .read(
                                                downloadedSongsProvider
                                                    .notifier,
                                              )
                                              .downloadSong(song);
                                        }
                                      },
                                    ),
                            const Icon(
                              Icons.play_arrow_rounded,
                              color: EuBrutal.accent,
                            ),
                          ],
                        ),
                        onTap: () {
                          final queueSongs = _chapters
                              .map((c) => c.toSong())
                              .toList(growable: false);
                          ref
                              .read(playerControllerProvider)
                              .playQueue(queueSongs, startIndex: idx);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
