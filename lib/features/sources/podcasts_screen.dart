import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/media_sources_providers.dart';
import '../../design/tokens/brutal.dart';
import '../../design/tokens/tokens.dart';
import '../../design/widgets/brand_badge.dart';
import '../../domain/audio_sources.dart';
import '../../l10n/l10n.dart';
import '../../playback/download_provider.dart';
import '../../playback/player_provider.dart';
import '../player/player_screen.dart';

class PodcastsScreen extends ConsumerStatefulWidget {
  const PodcastsScreen({super.key});

  @override
  ConsumerState<PodcastsScreen> createState() => _PodcastsScreenState();
}

class _PodcastsScreenState extends ConsumerState<PodcastsScreen> {
  final _searchController = TextEditingController();
  List<PodcastShow> _discoverShows = const [];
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
      final list = await ref.read(podcastServiceProvider).getFeaturedPodcasts();
      if (!mounted) return;
      setState(() {
        _discoverShows = list;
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
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      await _loadFeatured();
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(podcastServiceProvider)
          .searchPodcasts(trimmed);
      if (!mounted) return;
      setState(() {
        _discoverShows = list;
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

  Future<void> _promptAddRssDialog() async {
    final l10n = context.l10n;
    final urlController = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.sourcePodcastsAddRss),
        content: TextField(
          controller: urlController,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            hintText: 'https://example.com/feed.xml',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, urlController.text.trim()),
            child: Text(l10n.sourcePodcastsSubscribe),
          ),
        ],
      ),
    );
    if (url == null || url.isEmpty || !mounted) return;
    try {
      final parsed = await ref.read(podcastServiceProvider).fetchFeed(url);
      if (!mounted) return;
      if (parsed.show == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.sourcePodcastsFeedError)));
        return;
      }
      await ref
          .read(subscribedPodcastsProvider.notifier)
          .subscribe(parsed.show!);
      if (mounted) {
        _openPodcastSheet(parsed.show!, initialEpisodes: parsed.episodes);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.sourcePodcastsFeedError)));
      }
    }
  }

  void _openPodcastSheet(
    PodcastShow show, {
    List<PodcastEpisode>? initialEpisodes,
  }) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _PodcastDetailSheet(show: show, initialEpisodes: initialEpisodes),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final subscribed = ref.watch(subscribedPodcastsProvider);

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
          label: l10n.sourcePodcastsTitle,
          icon: Icons.podcasts_rounded,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: EuphonyGlassIconButton(
              icon: Icons.rss_feed_rounded,
              tooltip: l10n.sourcePodcastsAddRss,
              onPressed: _promptAddRssDialog,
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
                          hintText: l10n.sourcePodcastsSearchHint,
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
                if (subscribed.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        EuSpace.screenGutter,
                        EuSpace.lg,
                        EuSpace.screenGutter,
                        EuSpace.sm,
                      ),
                      child: Text(
                        l10n.sourcePodcastsSubscribed,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 176,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: EuSpace.screenGutter,
                        ),
                        itemCount: subscribed.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, idx) {
                          final show = subscribed[idx];
                          return SizedBox(
                            width: 132,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _openPodcastSheet(show),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: AspectRatio(
                                      aspectRatio: 1,
                                      child: show.artworkUrl.isNotEmpty
                                          ? Image.network(
                                              show.artworkUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  _fallbackArt(),
                                            )
                                          : _fallbackArt(),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    show.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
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
                      l10n.sourcePodcastsDiscover,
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
                        onPressed: () => _search(_searchController.text),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.actionRetry),
                      ),
                    ),
                  )
                else if (_discoverShows.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text(l10n.searchNoResults)),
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
                      itemCount: _discoverShows.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final show = _discoverShows[idx];
                        final isSub = subscribed.any(
                          (s) => s.feedUrl == show.feedUrl,
                        );
                        return _PodcastShowTile(
                          show: show,
                          isSubscribed: isSub,
                          onTap: () => _openPodcastSheet(show),
                          onToggleSubscribe: () => ref
                              .read(subscribedPodcastsProvider.notifier)
                              .toggle(show),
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

  Widget _fallbackArt() => Container(
    color: EuBrutal.accent.withValues(alpha: 0.16),
    child: const Icon(Icons.podcasts_rounded, color: EuBrutal.accent, size: 36),
  );
}

class _PodcastShowTile extends StatelessWidget {
  const _PodcastShowTile({
    required this.show,
    required this.isSubscribed,
    required this.onTap,
    required this.onToggleSubscribe,
  });

  final PodcastShow show;
  final bool isSubscribed;
  final VoidCallback onTap;
  final VoidCallback onToggleSubscribe;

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
                  width: 56,
                  height: 56,
                  child: show.artworkUrl.isNotEmpty
                      ? Image.network(
                          show.artworkUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: EuBrutal.accent.withValues(alpha: 0.16),
                            child: const Icon(
                              Icons.podcasts_rounded,
                              color: EuBrutal.accent,
                            ),
                          ),
                        )
                      : Container(
                          color: EuBrutal.accent.withValues(alpha: 0.16),
                          child: const Icon(
                            Icons.podcasts_rounded,
                            color: EuBrutal.accent,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      show.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        show.author,
                        show.genre,
                      ].where((p) => p.isNotEmpty).join(' · '),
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
                  isSubscribed
                      ? Icons.check_circle_rounded
                      : Icons.add_circle_outline_rounded,
                  color: isSubscribed ? EuBrutal.accent : null,
                ),
                onPressed: onToggleSubscribe,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PodcastDetailSheet extends ConsumerStatefulWidget {
  const _PodcastDetailSheet({required this.show, this.initialEpisodes});

  final PodcastShow show;
  final List<PodcastEpisode>? initialEpisodes;

  @override
  ConsumerState<_PodcastDetailSheet> createState() =>
      _PodcastDetailSheetState();
}

class _PodcastDetailSheetState extends ConsumerState<_PodcastDetailSheet> {
  late PodcastShow _show;
  List<PodcastEpisode> _episodes = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _show = widget.show;
    if (widget.initialEpisodes != null) {
      _episodes = widget.initialEpisodes!;
      _loading = false;
    } else {
      unawaited(_loadEpisodes());
    }
  }

  Future<void> _loadEpisodes() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final parsed = await ref
          .read(podcastServiceProvider)
          .fetchFeed(_show.feedUrl, fallbackShow: _show);
      if (!mounted) return;
      setState(() {
        _show = parsed.show ?? _show;
        _episodes = parsed.episodes;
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final subscribed = ref.watch(subscribedPodcastsProvider);
    final isSub = subscribed.any((s) => s.feedUrl == _show.feedUrl);
    final progressMap = ref.watch(playbackProgressProvider);
    final downloads = ref.watch(downloadedSongsProvider);
    final downloadProgress = ref.watch(downloadProgressProvider);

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
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: _show.artworkUrl.isNotEmpty
                        ? Image.network(_show.artworkUrl, fit: BoxFit.cover)
                        : Container(
                            color: EuBrutal.accent.withValues(alpha: 0.16),
                            child: const Icon(
                              Icons.podcasts_rounded,
                              color: EuBrutal.accent,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _show.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (_show.author.isNotEmpty)
                        Text(
                          _show.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => ref
                      .read(subscribedPodcastsProvider.notifier)
                      .toggle(_show),
                  child: Text(
                    isSub
                        ? l10n.sourcePodcastsSubscribedBtn
                        : l10n.sourcePodcastsSubscribe,
                  ),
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
                : _error != null
                ? Center(
                    child: FilledButton.icon(
                      onPressed: _loadEpisodes,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.actionRetry),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(EuSpace.md),
                    itemCount: _episodes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final ep = _episodes[idx];
                      final song = ep.toSong();
                      final resume = progressMap[song.id];
                      final isDl = downloads.any((d) => d.id == song.id);
                      final dlProg = downloadProgress[song.id];

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.black.withValues(alpha: 0.07),
                          ),
                        ),
                        title: Text(
                          ep.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              [
                                if (ep.publishedAt != null)
                                  '${ep.publishedAt!.year}-${ep.publishedAt!.month.toString().padLeft(2, '0')}-${ep.publishedAt!.day.toString().padLeft(2, '0')}',
                                if (ep.duration != null)
                                  formatPlaybackDuration(ep.duration!),
                                if (resume != null && !resume.isCompleted)
                                  'Resume ${formatPlaybackDuration(Duration(seconds: resume.positionSeconds))}',
                              ].join(' · '),
                              style: theme.textTheme.bodySmall,
                            ),
                            if (resume != null &&
                                resume.progressFraction > 0 &&
                                !resume.isCompleted) ...[
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: resume.progressFraction,
                                minHeight: 3,
                                borderRadius: BorderRadius.circular(2),
                                color: EuBrutal.accent,
                              ),
                            ],
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (dlProg != null)
                              const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            else
                              IconButton(
                                icon: Icon(
                                  isDl
                                      ? Icons.check_circle_rounded
                                      : Icons.download_for_offline_outlined,
                                  color: isDl ? Colors.green : null,
                                ),
                                onPressed: () {
                                  if (isDl) {
                                    ref
                                        .read(downloadedSongsProvider.notifier)
                                        .removeDownload(song.id);
                                  } else {
                                    ref
                                        .read(downloadedSongsProvider.notifier)
                                        .downloadSong(song);
                                  }
                                },
                              ),
                            IconButton(
                              icon: const Icon(
                                Icons.play_circle_filled_rounded,
                                color: EuBrutal.accent,
                                size: 32,
                              ),
                              onPressed: () {
                                final queueSongs = _episodes
                                    .map((e) => e.toSong())
                                    .toList(growable: false);
                                ref
                                    .read(playerControllerProvider)
                                    .playQueue(queueSongs, startIndex: idx);
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
