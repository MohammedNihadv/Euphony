import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/media_sources_providers.dart';
import '../../design/tokens/brutal.dart';
import '../../design/tokens/tokens.dart';
import '../../design/widgets/brand_badge.dart';
import '../../domain/audio_sources.dart';
import '../../l10n/l10n.dart';
import '../../playback/player_provider.dart';

class RadioScreen extends ConsumerStatefulWidget {
  const RadioScreen({super.key});

  @override
  ConsumerState<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends ConsumerState<RadioScreen> {
  final _searchController = TextEditingController();
  List<RadioStation> _stations = const [];
  List<String> _tags = const [
    'pop',
    'rock',
    'jazz',
    'lofi',
    'news',
    'classical',
    'electronic',
    'chillout',
  ];
  String _selectedFilter = 'top'; // 'top', 'saved', or tag:<name>
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_loadInitial());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final service = ref.read(radioBrowserServiceProvider);
    try {
      final results = await Future.wait<dynamic>([
        service.getTopStations(limit: 40),
        service.getPopularTags(limit: 14),
      ]);
      if (!mounted) return;
      final stations = results[0] as List<RadioStation>;
      final tags = results[1] as List<String>;
      setState(() {
        _stations = stations;
        if (tags.isNotEmpty) _tags = tags;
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

  Future<void> _runSearch(String query, {String? tag}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = ref.read(radioBrowserServiceProvider);
      final list = await service.searchStations(query, tag: tag, limit: 50);
      if (!mounted) return;
      setState(() {
        _stations = list;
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
    final favorites = ref.watch(favoriteRadioStationsProvider);
    final activeSong = ref.watch(activeSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);

    final displayed = _selectedFilter == 'saved' ? favorites : _stations;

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
          label: l10n.sourceRadioTitle,
          icon: Icons.radio_rounded,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: EuphonyGlassIconButton(
              icon: Icons.refresh_rounded,
              tooltip: l10n.actionRetry,
              onPressed: _loadInitial,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF161626)
                                : Colors.white,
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
                            onSubmitted: (q) {
                              setState(() => _selectedFilter = 'search');
                              _runSearch(q);
                            },
                            decoration: InputDecoration(
                              hintText: l10n.sourceRadioSearchHint,
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _selectedFilter = 'top');
                                        _loadInitial();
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
                        const SizedBox(height: EuSpace.md),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterChip(
                                label: l10n.sourceFilterTopStations,
                                selected: _selectedFilter == 'top',
                                onTap: () {
                                  setState(() => _selectedFilter = 'top');
                                  _loadInitial();
                                },
                              ),
                              const SizedBox(width: 8),
                              _FilterChip(
                                label:
                                    '${l10n.sourceFilterSaved} (${favorites.length})',
                                selected: _selectedFilter == 'saved',
                                onTap: () =>
                                    setState(() => _selectedFilter = 'saved'),
                              ),
                              for (final tag in _tags) ...[
                                const SizedBox(width: 8),
                                _FilterChip(
                                  label: '#$tag',
                                  selected: _selectedFilter == 'tag:$tag',
                                  onTap: () {
                                    setState(
                                      () => _selectedFilter = 'tag:$tag',
                                    );
                                    _runSearch(
                                      _searchController.text,
                                      tag: tag,
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: EuSpace.md),
                      ],
                    ),
                  ),
                ),
                if (_loading && _selectedFilter != 'saved')
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(color: EuBrutal.accent),
                    ),
                  )
                else if (_error != null && _selectedFilter != 'saved')
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            size: 48,
                            color: EuBrutal.alert,
                          ),
                          const SizedBox(height: EuSpace.sm),
                          Text(
                            l10n.sourceRadioLoadError,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: EuSpace.md),
                          FilledButton.icon(
                            onPressed: _loadInitial,
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(l10n.actionRetry),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (displayed.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        _selectedFilter == 'saved'
                            ? l10n.sourceRadioNoSaved
                            : l10n.searchNoResults,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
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
                      itemCount: displayed.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final station = displayed[index];
                        final song = station.toSong();
                        final isCurrent = activeSong?.id == song.id;
                        final isFav = favorites.any(
                          (f) => f.stationUuid == station.stationUuid,
                        );
                        return _StationTile(
                          station: station,
                          isCurrent: isCurrent,
                          isPlaying: isCurrent && isPlaying,
                          isFavorite: isFav,
                          onPlay: () {
                            unawaited(
                              ref
                                  .read(radioBrowserServiceProvider)
                                  .registerClick(station.stationUuid),
                            );
                            ref.read(playerControllerProvider).playSong(song);
                          },
                          onToggleFavorite: () => ref
                              .read(favoriteRadioStationsProvider.notifier)
                              .toggle(station),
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? EuBrutal.accent
              : (isDark
                    ? Colors.white.withValues(alpha: 0.07)
                    : Colors.black.withValues(alpha: 0.05)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : (isDark ? Colors.white70 : Colors.black87),
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}

class _StationTile extends StatelessWidget {
  const _StationTile({
    required this.station,
    required this.isCurrent,
    required this.isPlaying,
    required this.isFavorite,
    required this.onPlay,
    required this.onToggleFavorite,
  });

  final RadioStation station;
  final bool isCurrent;
  final bool isPlaying;
  final bool isFavorite;
  final VoidCallback onPlay;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isCurrent
          ? EuBrutal.accent.withValues(alpha: isDark ? 0.16 : 0.10)
          : (isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.white.withValues(alpha: 0.90)),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPlay,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCurrent
                  ? EuBrutal.accent
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.10)
                        : Colors.black.withValues(alpha: 0.08)),
              width: isCurrent ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: station.favicon.isNotEmpty
                      ? Image.network(
                          station.favicon,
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
                    Row(
                      children: [
                        if (isCurrent) ...[
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: EuBrutal.alert,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              isPlaying ? 'LIVE' : 'READY',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                        Expanded(
                          child: Text(
                            station.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      station.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                  color: isFavorite ? Colors.amber : null,
                ),
                onPressed: onToggleFavorite,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackArt() => Container(
    color: EuBrutal.accent.withValues(alpha: 0.16),
    child: const Icon(Icons.radio_rounded, color: EuBrutal.accent),
  );
}
