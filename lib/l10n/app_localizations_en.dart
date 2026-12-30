// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Euphony';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navExplore => 'Explore';

  @override
  String get navLibrary => 'Library';

  @override
  String get navSettings => 'Settings';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionClose => 'Close';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionTryAgain => 'Try Again';

  @override
  String get actionRename => 'Rename';

  @override
  String get actionRemove => 'Remove';

  @override
  String get actionRestore => 'Restore';

  @override
  String get actionMore => 'More';

  @override
  String get actionLess => 'Show less';

  @override
  String get actionShowMore => 'Show more';

  @override
  String get actionCollapse => 'Collapse';

  @override
  String get actionCollapseSidebar => 'Collapse sidebar';

  @override
  String get actionExpandSidebar => 'Expand sidebar';

  @override
  String get actionGoHome => 'Go Home';

  @override
  String get greetingMorning => 'Good Morning';

  @override
  String get greetingAfternoon => 'Good Afternoon';

  @override
  String get greetingEvening => 'Good Evening';

  @override
  String get greetingNight => 'Good Night';

  @override
  String homeCuratedBanner(String region) {
    return 'Curated for $region · Live releases';
  }

  @override
  String get homeLoadingSubtitle => 'Tuning your frequencies... Loading tracks';

  @override
  String get homeFailedLoad => 'Failed to load home feed';

  @override
  String get homeFilterAll => 'All';

  @override
  String get homeFilterMusic => 'Music';

  @override
  String get homeFilterPlaylists => 'Playlists';

  @override
  String get homeFilterNewReleases => 'New Releases';

  @override
  String get homeFeaturedChartsTitle => 'Featured & Charts';

  @override
  String get homeBadgeNew => 'NEW';

  @override
  String get homeBadgeLive => 'LIVE';

  @override
  String get homeBadgeTrending => 'TRENDING';

  @override
  String get homeTypeArtist => 'Artist';

  @override
  String get homeTypePlaylist => 'Playlist';

  @override
  String get homeTypeStation => 'Station';

  @override
  String get homeFeaturedBadgeTopChart => 'TOP CHART';

  @override
  String get homeFeaturedTitleGlobal => 'Global Billboard Hits';

  @override
  String get homeFeaturedDescGlobal =>
      'The 50 most-streamed tracks worldwide right now';

  @override
  String get homeFeaturedHintGlobal => 'Tap to explore charts';

  @override
  String get homeFeaturedBadgeLive => 'COMMUNITY & LIVE';

  @override
  String get homeFeaturedTitleAcoustic => 'Acoustic & Unplugged';

  @override
  String get homeFeaturedDescAcoustic =>
      'Pure studio acoustic, live sessions & warm vocals';

  @override
  String get homeFeaturedHintAcoustic => 'Tap to listen live';

  @override
  String get homeFeaturedBadgeDiscovery => 'DISCOVERY';

  @override
  String get homeFeaturedTitleIndie => 'Indie Breakthroughs';

  @override
  String get homeFeaturedDescIndie =>
      'Fresh releases, underground gems & rising talent';

  @override
  String get homeFeaturedHintIndie => 'Tap to discover';

  @override
  String get homeFeaturedBadgeImmersive => 'IMMERSIVE AUDIO';

  @override
  String get homeFeaturedTitleLoFi => 'Midnight 8D Lo-Fi';

  @override
  String get homeFeaturedDescLoFi =>
      '360° spatial audio, chill lo-fi beats & ambient drift';

  @override
  String get homeFeaturedHintLoFi => 'Tap to immerse';

  @override
  String get searchHint => 'Songs, albums, artists...';

  @override
  String get searchSourceStudioTitle => 'Studio Master';

  @override
  String get searchSourceStudioSub => 'Official & Hi-Fi';

  @override
  String get searchSourceCommunityTitle => 'Live & Acoustic';

  @override
  String get searchSourceCommunitySub => 'Covers & Rare Cuts';

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchBrowseCategories => 'Browse Categories';

  @override
  String searchDidYouMean(String query) {
    return 'Showing results for $query';
  }

  @override
  String get searchTopMatch => 'TOP MATCH';

  @override
  String get searchEmptyTitle => 'Find music';

  @override
  String get searchEmptySubtitle =>
      'Search for a track, album, artist, or playlist.';

  @override
  String get searchTypeSong => 'Song';

  @override
  String get searchTypeVideo => 'Video';

  @override
  String get searchTypeAlbum => 'Album';

  @override
  String get searchTypeArtist => 'Artist';

  @override
  String get searchTypePlaylist => 'Playlist';

  @override
  String get searchTypeStation => 'Station';

  @override
  String searchSubscriberCount(String count) {
    return '$count subscribers';
  }

  @override
  String searchSongCount(int count) {
    return '$count songs';
  }

  @override
  String get searchQuickSettings => 'Quick Settings';

  @override
  String get searchQuickSettingsSub => 'Theme & interface shortcuts';

  @override
  String get searchAllSettingsTitle => 'All Settings & Audio Engine';

  @override
  String get searchAllSettingsSub => 'Audio quality, region, crossfade & cache';

  @override
  String get libraryTabLiked => 'Liked';

  @override
  String get libraryTabDownloads => 'Downloads';

  @override
  String get libraryTabPlaylists => 'Playlists';

  @override
  String get libraryTabAlbums => 'Albums';

  @override
  String get libraryTabHistory => 'History';

  @override
  String get libraryLikedTitle => 'Liked Songs';

  @override
  String get libraryLikedEmptyTitle => 'No liked songs yet';

  @override
  String get libraryLikedEmptySub => 'Songs you heart will appear right here';

  @override
  String libraryTrackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String get libraryShufflePlay => 'SHUFFLE PLAY';

  @override
  String get libraryRenameHeading => 'RENAME';

  @override
  String get libraryCustomPlaylistDefault => 'Custom Playlist';

  @override
  String get libraryCreatePlaylist => 'Create Playlist';

  @override
  String get libraryCreatePlaylistSub => 'Build your personal music collection';

  @override
  String get libraryPlaylistsEmpty => 'No saved playlists yet';

  @override
  String get libraryNewPlaylistHeading => 'NEW PLAYLIST';

  @override
  String get libraryNewPlaylistSub =>
      'Create a custom collection for your moods';

  @override
  String get libraryNewPlaylistHint => 'e.g. Midnight Vibes, Workout Mix';

  @override
  String get libraryAlbumsEmpty => 'No saved albums yet';

  @override
  String get libraryHistoryEmpty => 'No search history yet';

  @override
  String get libraryDownloadsEmptyTitle => 'No Downloaded Songs Yet';

  @override
  String get libraryDownloadsEmptySub =>
      'Tap download on any track to listen 100% offline!';

  @override
  String libraryDownloadingCount(int count) {
    return 'DOWNLOADING ($count)';
  }

  @override
  String get libraryDownloadingSub =>
      'Saving tracks for instant offline listening';

  @override
  String librarySavedOfflineCount(int count) {
    return 'SAVED OFFLINE ($count)';
  }

  @override
  String get libraryRemoveDownload => 'Remove Download';

  @override
  String libraryTimeMinutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String libraryTimeHoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String libraryTimeDaysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get albumBadgeLibrary => 'LIB';

  @override
  String get albumSaveToLibrary => 'Save to library';

  @override
  String get albumRemoveFromLibrary => 'Remove from library';

  @override
  String get albumSavedToast => 'Saved to library';

  @override
  String get albumRemovedToast => 'Removed from library';

  @override
  String get albumPlayAll => 'Play All';

  @override
  String get albumShuffle => 'Shuffle';

  @override
  String albumTracksHeading(int count) {
    return 'Tracks ($count)';
  }

  @override
  String get albumEmptyPlaylist => 'No songs in this playlist yet';

  @override
  String get albumEmptyAlbum => 'No tracks found for this album';

  @override
  String get albumEmptyPlaylistHint =>
      'Tap \"Add to Playlist\" on any song to add tracks here.';

  @override
  String get albumEmptyAlbumHint =>
      'Check your internet connection or try searching for this album.';

  @override
  String get albumStatusPlaying => 'PLAYING';

  @override
  String get albumStatusPaused => 'PAUSED';

  @override
  String get albumRemoveFromPlaylist => 'Remove from playlist';

  @override
  String get artistFailedLoad => 'Failed to load artist';

  @override
  String get artistNotFound => 'Artist not found';

  @override
  String artistDiscographyEmpty(String section) {
    return 'No $section available';
  }

  @override
  String get songUnknownArtist => 'Unknown Artist';

  @override
  String get songOptionAddToPlaylist => 'Add to Playlist';

  @override
  String get songOptionPlayNext => 'Play Next';

  @override
  String get songOptionAddedPlayNext => 'Added to play next';

  @override
  String get songOptionAddToQueue => 'Add to Queue';

  @override
  String get songOptionAddedQueue => 'Added to queue';

  @override
  String get songOptionAddFavorites => 'Add to Favorites';

  @override
  String get songOptionRemoveFavorites => 'Remove from Favorites';

  @override
  String get songOptionDownload => 'Download Track';

  @override
  String songOptionDownloadingPct(int percent) {
    return 'Downloading $percent%...';
  }

  @override
  String get songOptionDownloadSub => 'Save track for offline listening';

  @override
  String get songOptionRemoveDownloadSub => 'Remove from offline storage';

  @override
  String songOptionGoToAlbum(String album) {
    return 'Go to Album \"$album\"';
  }

  @override
  String songOptionGoToArtist(String artist) {
    return 'Go to $artist';
  }

  @override
  String songOptionSearchArtist(String artist) {
    return 'Search \"$artist\"';
  }

  @override
  String get songAddToPlaylistHeading => 'ADD TO PLAYLIST';

  @override
  String get songCreateNewPlaylist => 'Create New Playlist';

  @override
  String get songNoPlaylists => 'No playlists created yet';

  @override
  String songAddedToPlaylistToast(String song, String playlist) {
    return 'Added \"$song\" to $playlist';
  }

  @override
  String get songPlaylistTitleLabel => 'Playlist Title';

  @override
  String songCreatedAndAddedToast(String playlist, String song) {
    return 'Created \"$playlist\" and added \"$song\"';
  }

  @override
  String get songCreateAndAddBtn => 'Create & Add';

  @override
  String get playerNowPlaying => 'Now Playing';

  @override
  String get playerNothingPlaying => 'Nothing playing';

  @override
  String get playerReadyToPlay => 'Ready to Play';

  @override
  String get playerSelectPrompt => 'Select a song or album';

  @override
  String get playerNoTrackPlaying => 'No Track Playing';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerPrevious => 'Previous';

  @override
  String get playerNext => 'Next';

  @override
  String get playerLike => 'Like';

  @override
  String get playerUnlike => 'Unlike';

  @override
  String get playerMute => 'Mute';

  @override
  String get playerUnmute => 'Unmute';

  @override
  String get playerStop => 'Stop';

  @override
  String get playerStopAndClose => 'Stop & Close';

  @override
  String get playerShuffleOn => 'Shuffle on';

  @override
  String get playerShuffleOff => 'Shuffle off';

  @override
  String get playerRepeatOff => 'Repeat off';

  @override
  String get playerRepeatQueue => 'Repeat queue';

  @override
  String get playerRepeatTrack => 'Repeat track';

  @override
  String get playerLyrics => 'Lyrics';

  @override
  String get playerQueue => 'Queue';

  @override
  String get playerSleepTimer => 'Sleep Timer';

  @override
  String get playerSleepTimerHeading => 'SLEEP TIMER';

  @override
  String get playerPlaybackSpeed => 'Playback Speed';

  @override
  String get playerPlaybackSpeedHeading => 'PLAYBACK SPEED';

  @override
  String get playerScrollToLyrics => 'Scroll to Lyrics & Info';

  @override
  String get playerLyricsAndDetails => 'Lyrics & Details';

  @override
  String get playerLiveLyrics => 'Live Lyrics';

  @override
  String get playerCopyLyrics => 'Copy lyrics';

  @override
  String get playerLyricsCopied => 'Lyrics copied to clipboard';

  @override
  String get playerFullSheet => 'Full Sheet';

  @override
  String get playerLyricsUnavailable => 'Lyrics Unavailable';

  @override
  String get playerLyricsNotAvailableTrack =>
      'Lyrics not available for this track';

  @override
  String get playerLyricsFailedLoad => 'Failed to load lyrics';

  @override
  String get playerLyricsSearching => 'Finding synchronized lyrics...';

  @override
  String playerLyricsNoSyncedFound(String title) {
    return 'No synced lyrics found in database for\n\"$title\"';
  }

  @override
  String get playerLyricsSearchOnline => 'Search Online';

  @override
  String get playerLyricsSyncedBadge => 'SYNCED';

  @override
  String get playerLyricsOriginalScript => 'Original Script';

  @override
  String get playerLyricsPhonetic => 'Phonetic Romanization (Romaji)';

  @override
  String get playerLyricsKaraokeView => 'Karaoke View';

  @override
  String get playerLyricsPlainText => 'Full Plain Text';

  @override
  String get playerLyricsSyncWithPlayback => 'Sync with playback';

  @override
  String get playerLyricsLineSynced => 'Line-synced';

  @override
  String get playerLyricsUnsynced => 'Unsynced';

  @override
  String get playerLyricsProvider => 'Provided by LRCLIB';

  @override
  String playerSeekingTo(String time) {
    return 'Seeking to $time';
  }

  @override
  String get playerArtistHeading => 'ARTIST';

  @override
  String get playerArtistProfile => 'Profile';

  @override
  String get playerTrackDetailsHeading => 'Track Details & Stats';

  @override
  String playerViewsCount(String count) {
    return '$count views';
  }

  @override
  String playerLikesCount(String count) {
    return '$count likes';
  }

  @override
  String get playerLoadingDescription => 'Loading track description...';

  @override
  String playerAlbumLine(String album) {
    return 'Album: $album';
  }

  @override
  String get playerNoExtraDescription =>
      'No additional description for this track.';

  @override
  String get playerQueueUpNext => 'Up Next Queue';

  @override
  String get playerQueueClear => 'Clear queue';

  @override
  String get playerQueueEmpty => 'The queue is empty';

  @override
  String get playerLiveIsland => 'LIVE ISLAND';

  @override
  String get playerIslandPaused => 'ISLAND · PAUSED';

  @override
  String get playerRestoreWindow => 'Restore window';

  @override
  String get playerCloseMiniPlayer => 'Close mini player';

  @override
  String get settingsHeroSubtitle => 'Settings & Engine';

  @override
  String get settingsSectionAppearance => 'Appearance & Interface';

  @override
  String get settingsThemeModeHeading => 'THEME MODE';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsAppLanguage => 'App Language';

  @override
  String get settingsLanguageSystem => 'System Default';

  @override
  String get settingsLanguageSelectHeading => 'SELECT APP LANGUAGE';

  @override
  String settingsLanguageUpdated(String language) {
    return 'App language updated to $language';
  }

  @override
  String get settingsDynamicIsland => 'Dynamic Island';

  @override
  String get settingsDynamicIslandSub => 'In-app capsule replaces mini-player';

  @override
  String get settingsAmoled => 'AMOLED Pure Black';

  @override
  String get settingsAmoledSub => 'True pitch-black theme for OLED screens';

  @override
  String get settingsSectionPlayback => 'Playback & Audio Engine';

  @override
  String get settingsDataSaver => 'Data Saver Mode';

  @override
  String get settingsDataSaverSub =>
      'Optimizes audio for 2G/3G mobile networks';

  @override
  String get settingsAudioQualityHeading => 'AUDIO STREAM QUALITY';

  @override
  String get settingsQualityHigh => 'High';

  @override
  String get settingsQualityHighSub => '256k AAC';

  @override
  String get settingsQualityStandard => 'Standard';

  @override
  String get settingsQualityStandardSub => '128k AAC';

  @override
  String get settingsQualityLow => 'Data Saver';

  @override
  String get settingsQualityLowSub => '64k Opus';

  @override
  String get settingsContentRegion => 'Content Region';

  @override
  String settingsContentRegionSub(String region) {
    return 'Feed curated for $region';
  }

  @override
  String get settingsSelectRegionHeading => 'SELECT CONTENT REGION';

  @override
  String settingsRegionUpdated(String region) {
    return 'Content region updated to $region';
  }

  @override
  String get settingsAutoplay => 'Autoplay';

  @override
  String get settingsAutoplaySub =>
      'Keep playing similar tracks when queue finishes';

  @override
  String get settingsSkipSilence => 'Skip Silence';

  @override
  String get settingsSkipSilenceSub =>
      'Automatically trim silent gaps at track start and end';

  @override
  String get settingsCrossfade => 'Track Crossfade';

  @override
  String get settingsCrossfadeHeading => 'TRACK CROSSFADE';

  @override
  String get settingsCrossfadeOff => 'Off — immediate cut between tracks';

  @override
  String settingsCrossfadeOnSub(int seconds) {
    return '${seconds}s seamless audio dissolve';
  }

  @override
  String get settingsCrossfadeOffLabel => 'Off';

  @override
  String get settingsDspPreset => 'Audio DSP Preset';

  @override
  String get settingsDspPresetHeading => 'AUDIO DSP PRESET';

  @override
  String settingsDspPresetSub(String speed, String pitch) {
    return 'Speed: ${speed}x · Pitch: ${pitch}x';
  }

  @override
  String get settingsSleepFade => 'Gentle Sleep Fade-Out';

  @override
  String get settingsSleepFadeSub =>
      'Gradually attenuates volume over the final 30 seconds before pausing';

  @override
  String get settingsSectionStorage => 'Storage & Diagnostics';

  @override
  String get settingsClearCache => 'Clear Cache';

  @override
  String get settingsClearCacheSub =>
      'Frees temporary memory & media cache without losing library';

  @override
  String get settingsClearBtn => 'CLEAR';

  @override
  String get settingsCacheClearedToast =>
      'Temporary memory and media cache cleared.';

  @override
  String get settingsExportBackup => 'Export Backup';

  @override
  String get settingsImportBackup => 'Import Backup';

  @override
  String get settingsBackupSavedToast => 'Backup saved successfully!';

  @override
  String get settingsBackupCancelledToast => 'Backup cancelled.';

  @override
  String get settingsRestoreBackup => 'Restore Backup';

  @override
  String get settingsRestoreBackupSub =>
      'Seamlessly restore your library and history';

  @override
  String get settingsNoAutoBackups => 'No backups automatically detected';

  @override
  String get settingsNoAutoBackupsSub =>
      'Checked Documents and Downloads folders.\nYou can browse any backup file manually below.';

  @override
  String get settingsBrowseBackupFile => 'Browse Other Backup File...';

  @override
  String get settingsExportLogs => 'Export Diagnostic Logs';

  @override
  String get settingsExportLogsSub => 'Save error log bundle to report issues';

  @override
  String get settingsLogsExportedToast => 'Logs exported! Ready to share.';

  @override
  String get settingsLogsCancelledToast => 'Log export cancelled.';

  @override
  String get settingsUpdatesTitle => 'Software Updates';

  @override
  String get settingsUpdatesAvailableTitle =>
      'A new release is ready to install';

  @override
  String get settingsUpdatesUpToDateSub =>
      'System patches & playback engine up to date';

  @override
  String get settingsUpdatesVerified => 'Latest build verified';

  @override
  String get settingsUpdatesChecking => 'Checking...';

  @override
  String get settingsUpdatesBtnUpdate => 'UPDATE';

  @override
  String get settingsUpdatesBtnCheck => 'CHECK';

  @override
  String settingsLatestVersionToast(String version) {
    return 'You are on the latest version (v$version).';
  }

  @override
  String get settingsAboutDesc =>
      'Music deserves better than interruptions.\n\nEuphony is an open-source, ad-free music streaming client built with Flutter.';

  @override
  String get settingsSupportHeading => 'SUPPORT EUPHONY';

  @override
  String get settingsFreeBannerTitle => 'Keep Music Free & Independent';

  @override
  String get settingsFreeBannerDesc =>
      'Euphony has zero ads, zero trackers, and zero subscriptions. Your contribution helps sustain development and servers.';

  @override
  String get updateBannerTag => 'NEW UPDATE READY';

  @override
  String get updateLater => 'Later';

  @override
  String get updateGetUpdate => 'Get Update';

  @override
  String get updateDownloadBrowser => 'Download in browser';

  @override
  String get updateDownloading => 'Downloading...';

  @override
  String get updateAllIntact =>
      'All playlists, favorites, downloads & settings remain intact.';

  @override
  String get errorReloadScreen => 'Reload Screen';

  @override
  String get errorCopyCode => 'Copy Error Code';

  @override
  String get errorReportCopied => 'Report Copied';

  @override
  String errorCopiedToast(String code) {
    return 'Copied error report ($code) to clipboard!';
  }

  @override
  String get sourceRadioTitle => 'Radio';

  @override
  String get sourceRadioSearchHint => 'Search live radio stations or genres...';

  @override
  String get sourceFilterTopStations => 'Top Voted';

  @override
  String get sourceFilterSaved => 'Saved';

  @override
  String get sourceRadioLoadError => 'Could not reach Radio Browser servers';

  @override
  String get sourceRadioNoSaved => 'Star stations to keep your favorites here';

  @override
  String get sourcePodcastsTitle => 'Podcasts';

  @override
  String get sourcePodcastsSearchHint =>
      'Search podcasts or paste RSS feed URL...';

  @override
  String get sourcePodcastsAddRss => 'Add RSS Feed';

  @override
  String get sourcePodcastsSubscribe => 'Subscribe';

  @override
  String get sourcePodcastsSubscribed => 'SUBSCRIBED';

  @override
  String get sourcePodcastsSubscribedBtn => 'Subscribed';

  @override
  String get sourcePodcastsDiscover => 'DISCOVER PODCASTS';

  @override
  String get sourcePodcastsFeedError => 'Could not parse podcast RSS feed';

  @override
  String get sourceAudiobooksTitle => 'Audiobooks';

  @override
  String get sourceAudiobooksSearchHint =>
      'Search LibriVox audiobooks by title or author...';

  @override
  String get sourceAudiobooksImportLocal => 'Import Local Audiobook';

  @override
  String get sourceAudiobooksContinue => 'CONTINUE LISTENING';

  @override
  String get sourceAudiobooksMyBooks => 'SAVED & LOCAL AUDIOBOOKS';

  @override
  String get sourceAudiobooksPublicDomain => 'PUBLIC DOMAIN AUDIOBOOKS';

  @override
  String get sourceLocalTitle => 'Local Files';

  @override
  String get sourceLocalPickFiles => 'Add Audio Files';

  @override
  String get sourceLocalScanFolder => 'Scan Folder';

  @override
  String get sourceLocalFilterHint => 'Filter local audio tracks...';

  @override
  String get sourceLocalEmptyTitle => 'No local audio files yet';

  @override
  String get sourceLocalEmptySub =>
      'Pick MP3, FLAC, M4A, M4B, OGG, or WAV files from your device to play offline.';

  @override
  String sourceLocalAddedCount(int count) {
    return 'Added $count local audio track(s)';
  }

  @override
  String get actionPlayAll => 'Play All';

  @override
  String get actionShuffle => 'Shuffle';

  @override
  String get searchNoResults => 'No results found';
}
