import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'Euphony'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get actionTryAgain;

  /// No description provided for @actionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionRename;

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @actionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get actionRestore;

  /// No description provided for @actionMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get actionMore;

  /// No description provided for @actionLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get actionLess;

  /// No description provided for @actionShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get actionShowMore;

  /// No description provided for @actionCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get actionCollapse;

  /// No description provided for @actionCollapseSidebar.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get actionCollapseSidebar;

  /// No description provided for @actionExpandSidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get actionExpandSidebar;

  /// No description provided for @actionGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go Home'**
  String get actionGoHome;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get greetingEvening;

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good Night'**
  String get greetingNight;

  /// No description provided for @homeCuratedBanner.
  ///
  /// In en, this message translates to:
  /// **'Curated for {region} · Live releases'**
  String homeCuratedBanner(String region);

  /// No description provided for @homeLoadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tuning your frequencies... Loading tracks'**
  String get homeLoadingSubtitle;

  /// No description provided for @homeFailedLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load home feed'**
  String get homeFailedLoad;

  /// No description provided for @homeFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeFilterAll;

  /// No description provided for @homeFilterMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get homeFilterMusic;

  /// No description provided for @homeFilterPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get homeFilterPlaylists;

  /// No description provided for @homeFilterNewReleases.
  ///
  /// In en, this message translates to:
  /// **'New Releases'**
  String get homeFilterNewReleases;

  /// No description provided for @homeFeaturedChartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Featured & Charts'**
  String get homeFeaturedChartsTitle;

  /// No description provided for @homeBadgeNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get homeBadgeNew;

  /// No description provided for @homeBadgeLive.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get homeBadgeLive;

  /// No description provided for @homeBadgeTrending.
  ///
  /// In en, this message translates to:
  /// **'TRENDING'**
  String get homeBadgeTrending;

  /// No description provided for @homeTypeArtist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get homeTypeArtist;

  /// No description provided for @homeTypePlaylist.
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get homeTypePlaylist;

  /// No description provided for @homeTypeStation.
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get homeTypeStation;

  /// No description provided for @homeFeaturedBadgeTopChart.
  ///
  /// In en, this message translates to:
  /// **'TOP CHART'**
  String get homeFeaturedBadgeTopChart;

  /// No description provided for @homeFeaturedTitleGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global Billboard Hits'**
  String get homeFeaturedTitleGlobal;

  /// No description provided for @homeFeaturedDescGlobal.
  ///
  /// In en, this message translates to:
  /// **'The 50 most-streamed tracks worldwide right now'**
  String get homeFeaturedDescGlobal;

  /// No description provided for @homeFeaturedHintGlobal.
  ///
  /// In en, this message translates to:
  /// **'Tap to explore charts'**
  String get homeFeaturedHintGlobal;

  /// No description provided for @homeFeaturedBadgeLive.
  ///
  /// In en, this message translates to:
  /// **'COMMUNITY & LIVE'**
  String get homeFeaturedBadgeLive;

  /// No description provided for @homeFeaturedTitleAcoustic.
  ///
  /// In en, this message translates to:
  /// **'Acoustic & Unplugged'**
  String get homeFeaturedTitleAcoustic;

  /// No description provided for @homeFeaturedDescAcoustic.
  ///
  /// In en, this message translates to:
  /// **'Pure studio acoustic, live sessions & warm vocals'**
  String get homeFeaturedDescAcoustic;

  /// No description provided for @homeFeaturedHintAcoustic.
  ///
  /// In en, this message translates to:
  /// **'Tap to listen live'**
  String get homeFeaturedHintAcoustic;

  /// No description provided for @homeFeaturedBadgeDiscovery.
  ///
  /// In en, this message translates to:
  /// **'DISCOVERY'**
  String get homeFeaturedBadgeDiscovery;

  /// No description provided for @homeFeaturedTitleIndie.
  ///
  /// In en, this message translates to:
  /// **'Indie Breakthroughs'**
  String get homeFeaturedTitleIndie;

  /// No description provided for @homeFeaturedDescIndie.
  ///
  /// In en, this message translates to:
  /// **'Fresh releases, underground gems & rising talent'**
  String get homeFeaturedDescIndie;

  /// No description provided for @homeFeaturedHintIndie.
  ///
  /// In en, this message translates to:
  /// **'Tap to discover'**
  String get homeFeaturedHintIndie;

  /// No description provided for @homeFeaturedBadgeImmersive.
  ///
  /// In en, this message translates to:
  /// **'IMMERSIVE AUDIO'**
  String get homeFeaturedBadgeImmersive;

  /// No description provided for @homeFeaturedTitleLoFi.
  ///
  /// In en, this message translates to:
  /// **'Midnight 8D Lo-Fi'**
  String get homeFeaturedTitleLoFi;

  /// No description provided for @homeFeaturedDescLoFi.
  ///
  /// In en, this message translates to:
  /// **'360° spatial audio, chill lo-fi beats & ambient drift'**
  String get homeFeaturedDescLoFi;

  /// No description provided for @homeFeaturedHintLoFi.
  ///
  /// In en, this message translates to:
  /// **'Tap to immerse'**
  String get homeFeaturedHintLoFi;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Songs, albums, artists...'**
  String get searchHint;

  /// No description provided for @searchSourceStudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Studio Master'**
  String get searchSourceStudioTitle;

  /// No description provided for @searchSourceStudioSub.
  ///
  /// In en, this message translates to:
  /// **'Official & Hi-Fi'**
  String get searchSourceStudioSub;

  /// No description provided for @searchSourceCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'Live & Acoustic'**
  String get searchSourceCommunityTitle;

  /// No description provided for @searchSourceCommunitySub.
  ///
  /// In en, this message translates to:
  /// **'Covers & Rare Cuts'**
  String get searchSourceCommunitySub;

  /// No description provided for @searchRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecentTitle;

  /// No description provided for @searchBrowseCategories.
  ///
  /// In en, this message translates to:
  /// **'Browse Categories'**
  String get searchBrowseCategories;

  /// No description provided for @searchDidYouMean.
  ///
  /// In en, this message translates to:
  /// **'Showing results for {query}'**
  String searchDidYouMean(String query);

  /// No description provided for @searchTopMatch.
  ///
  /// In en, this message translates to:
  /// **'TOP MATCH'**
  String get searchTopMatch;

  /// No description provided for @searchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Find music'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search for a track, album, artist, or playlist.'**
  String get searchEmptySubtitle;

  /// No description provided for @searchTypeSong.
  ///
  /// In en, this message translates to:
  /// **'Song'**
  String get searchTypeSong;

  /// No description provided for @searchTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get searchTypeVideo;

  /// No description provided for @searchTypeAlbum.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get searchTypeAlbum;

  /// No description provided for @searchTypeArtist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get searchTypeArtist;

  /// No description provided for @searchTypePlaylist.
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get searchTypePlaylist;

  /// No description provided for @searchTypeStation.
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get searchTypeStation;

  /// No description provided for @searchSubscriberCount.
  ///
  /// In en, this message translates to:
  /// **'{count} subscribers'**
  String searchSubscriberCount(String count);

  /// No description provided for @searchSongCount.
  ///
  /// In en, this message translates to:
  /// **'{count} songs'**
  String searchSongCount(int count);

  /// No description provided for @searchQuickSettings.
  ///
  /// In en, this message translates to:
  /// **'Quick Settings'**
  String get searchQuickSettings;

  /// No description provided for @searchQuickSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Theme & interface shortcuts'**
  String get searchQuickSettingsSub;

  /// No description provided for @searchAllSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'All Settings & Audio Engine'**
  String get searchAllSettingsTitle;

  /// No description provided for @searchAllSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Audio quality, region, crossfade & cache'**
  String get searchAllSettingsSub;

  /// No description provided for @libraryTabLiked.
  ///
  /// In en, this message translates to:
  /// **'Liked'**
  String get libraryTabLiked;

  /// No description provided for @libraryTabDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get libraryTabDownloads;

  /// No description provided for @libraryTabPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get libraryTabPlaylists;

  /// No description provided for @libraryTabAlbums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get libraryTabAlbums;

  /// No description provided for @libraryTabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get libraryTabHistory;

  /// No description provided for @libraryLikedTitle.
  ///
  /// In en, this message translates to:
  /// **'Liked Songs'**
  String get libraryLikedTitle;

  /// No description provided for @libraryLikedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No liked songs yet'**
  String get libraryLikedEmptyTitle;

  /// No description provided for @libraryLikedEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Songs you heart will appear right here'**
  String get libraryLikedEmptySub;

  /// No description provided for @libraryTrackCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 track} other{{count} tracks}}'**
  String libraryTrackCount(int count);

  /// No description provided for @libraryShufflePlay.
  ///
  /// In en, this message translates to:
  /// **'SHUFFLE PLAY'**
  String get libraryShufflePlay;

  /// No description provided for @libraryRenameHeading.
  ///
  /// In en, this message translates to:
  /// **'RENAME'**
  String get libraryRenameHeading;

  /// No description provided for @libraryCustomPlaylistDefault.
  ///
  /// In en, this message translates to:
  /// **'Custom Playlist'**
  String get libraryCustomPlaylistDefault;

  /// No description provided for @libraryCreatePlaylist.
  ///
  /// In en, this message translates to:
  /// **'Create Playlist'**
  String get libraryCreatePlaylist;

  /// No description provided for @libraryCreatePlaylistSub.
  ///
  /// In en, this message translates to:
  /// **'Build your personal music collection'**
  String get libraryCreatePlaylistSub;

  /// No description provided for @libraryPlaylistsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved playlists yet'**
  String get libraryPlaylistsEmpty;

  /// No description provided for @libraryNewPlaylistHeading.
  ///
  /// In en, this message translates to:
  /// **'NEW PLAYLIST'**
  String get libraryNewPlaylistHeading;

  /// No description provided for @libraryNewPlaylistSub.
  ///
  /// In en, this message translates to:
  /// **'Create a custom collection for your moods'**
  String get libraryNewPlaylistSub;

  /// No description provided for @libraryNewPlaylistHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Midnight Vibes, Workout Mix'**
  String get libraryNewPlaylistHint;

  /// No description provided for @libraryAlbumsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved albums yet'**
  String get libraryAlbumsEmpty;

  /// No description provided for @libraryHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No search history yet'**
  String get libraryHistoryEmpty;

  /// No description provided for @libraryDownloadsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Downloaded Songs Yet'**
  String get libraryDownloadsEmptyTitle;

  /// No description provided for @libraryDownloadsEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Tap download on any track to listen 100% offline!'**
  String get libraryDownloadsEmptySub;

  /// No description provided for @libraryDownloadingCount.
  ///
  /// In en, this message translates to:
  /// **'DOWNLOADING ({count})'**
  String libraryDownloadingCount(int count);

  /// No description provided for @libraryDownloadingSub.
  ///
  /// In en, this message translates to:
  /// **'Saving tracks for instant offline listening'**
  String get libraryDownloadingSub;

  /// No description provided for @librarySavedOfflineCount.
  ///
  /// In en, this message translates to:
  /// **'SAVED OFFLINE ({count})'**
  String librarySavedOfflineCount(int count);

  /// No description provided for @libraryRemoveDownload.
  ///
  /// In en, this message translates to:
  /// **'Remove Download'**
  String get libraryRemoveDownload;

  /// No description provided for @libraryTimeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String libraryTimeMinutesAgo(int count);

  /// No description provided for @libraryTimeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String libraryTimeHoursAgo(int count);

  /// No description provided for @libraryTimeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String libraryTimeDaysAgo(int count);

  /// No description provided for @albumBadgeLibrary.
  ///
  /// In en, this message translates to:
  /// **'LIB'**
  String get albumBadgeLibrary;

  /// No description provided for @albumSaveToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save to library'**
  String get albumSaveToLibrary;

  /// No description provided for @albumRemoveFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Remove from library'**
  String get albumRemoveFromLibrary;

  /// No description provided for @albumSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved to library'**
  String get albumSavedToast;

  /// No description provided for @albumRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Removed from library'**
  String get albumRemovedToast;

  /// No description provided for @albumPlayAll.
  ///
  /// In en, this message translates to:
  /// **'Play All'**
  String get albumPlayAll;

  /// No description provided for @albumShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get albumShuffle;

  /// No description provided for @albumTracksHeading.
  ///
  /// In en, this message translates to:
  /// **'Tracks ({count})'**
  String albumTracksHeading(int count);

  /// No description provided for @albumEmptyPlaylist.
  ///
  /// In en, this message translates to:
  /// **'No songs in this playlist yet'**
  String get albumEmptyPlaylist;

  /// No description provided for @albumEmptyAlbum.
  ///
  /// In en, this message translates to:
  /// **'No tracks found for this album'**
  String get albumEmptyAlbum;

  /// No description provided for @albumEmptyPlaylistHint.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add to Playlist\" on any song to add tracks here.'**
  String get albumEmptyPlaylistHint;

  /// No description provided for @albumEmptyAlbumHint.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection or try searching for this album.'**
  String get albumEmptyAlbumHint;

  /// No description provided for @albumStatusPlaying.
  ///
  /// In en, this message translates to:
  /// **'PLAYING'**
  String get albumStatusPlaying;

  /// No description provided for @albumStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get albumStatusPaused;

  /// No description provided for @albumRemoveFromPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Remove from playlist'**
  String get albumRemoveFromPlaylist;

  /// No description provided for @artistFailedLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load artist'**
  String get artistFailedLoad;

  /// No description provided for @artistNotFound.
  ///
  /// In en, this message translates to:
  /// **'Artist not found'**
  String get artistNotFound;

  /// No description provided for @artistDiscographyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No {section} available'**
  String artistDiscographyEmpty(String section);

  /// No description provided for @songUnknownArtist.
  ///
  /// In en, this message translates to:
  /// **'Unknown Artist'**
  String get songUnknownArtist;

  /// No description provided for @songOptionAddToPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Add to Playlist'**
  String get songOptionAddToPlaylist;

  /// No description provided for @songOptionPlayNext.
  ///
  /// In en, this message translates to:
  /// **'Play Next'**
  String get songOptionPlayNext;

  /// No description provided for @songOptionAddedPlayNext.
  ///
  /// In en, this message translates to:
  /// **'Added to play next'**
  String get songOptionAddedPlayNext;

  /// No description provided for @songOptionAddToQueue.
  ///
  /// In en, this message translates to:
  /// **'Add to Queue'**
  String get songOptionAddToQueue;

  /// No description provided for @songOptionAddedQueue.
  ///
  /// In en, this message translates to:
  /// **'Added to queue'**
  String get songOptionAddedQueue;

  /// No description provided for @songOptionAddFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to Favorites'**
  String get songOptionAddFavorites;

  /// No description provided for @songOptionRemoveFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from Favorites'**
  String get songOptionRemoveFavorites;

  /// No description provided for @songOptionDownload.
  ///
  /// In en, this message translates to:
  /// **'Download Track'**
  String get songOptionDownload;

  /// No description provided for @songOptionDownloadingPct.
  ///
  /// In en, this message translates to:
  /// **'Downloading {percent}%...'**
  String songOptionDownloadingPct(int percent);

  /// No description provided for @songOptionDownloadSub.
  ///
  /// In en, this message translates to:
  /// **'Save track for offline listening'**
  String get songOptionDownloadSub;

  /// No description provided for @songOptionRemoveDownloadSub.
  ///
  /// In en, this message translates to:
  /// **'Remove from offline storage'**
  String get songOptionRemoveDownloadSub;

  /// No description provided for @songOptionGoToAlbum.
  ///
  /// In en, this message translates to:
  /// **'Go to Album \"{album}\"'**
  String songOptionGoToAlbum(String album);

  /// No description provided for @songOptionGoToArtist.
  ///
  /// In en, this message translates to:
  /// **'Go to {artist}'**
  String songOptionGoToArtist(String artist);

  /// No description provided for @songOptionSearchArtist.
  ///
  /// In en, this message translates to:
  /// **'Search \"{artist}\"'**
  String songOptionSearchArtist(String artist);

  /// No description provided for @songAddToPlaylistHeading.
  ///
  /// In en, this message translates to:
  /// **'ADD TO PLAYLIST'**
  String get songAddToPlaylistHeading;

  /// No description provided for @songCreateNewPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Create New Playlist'**
  String get songCreateNewPlaylist;

  /// No description provided for @songNoPlaylists.
  ///
  /// In en, this message translates to:
  /// **'No playlists created yet'**
  String get songNoPlaylists;

  /// No description provided for @songAddedToPlaylistToast.
  ///
  /// In en, this message translates to:
  /// **'Added \"{song}\" to {playlist}'**
  String songAddedToPlaylistToast(String song, String playlist);

  /// No description provided for @songPlaylistTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Playlist Title'**
  String get songPlaylistTitleLabel;

  /// No description provided for @songCreatedAndAddedToast.
  ///
  /// In en, this message translates to:
  /// **'Created \"{playlist}\" and added \"{song}\"'**
  String songCreatedAndAddedToast(String playlist, String song);

  /// No description provided for @songCreateAndAddBtn.
  ///
  /// In en, this message translates to:
  /// **'Create & Add'**
  String get songCreateAndAddBtn;

  /// No description provided for @playerNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get playerNowPlaying;

  /// No description provided for @playerNothingPlaying.
  ///
  /// In en, this message translates to:
  /// **'Nothing playing'**
  String get playerNothingPlaying;

  /// No description provided for @playerReadyToPlay.
  ///
  /// In en, this message translates to:
  /// **'Ready to Play'**
  String get playerReadyToPlay;

  /// No description provided for @playerSelectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a song or album'**
  String get playerSelectPrompt;

  /// No description provided for @playerNoTrackPlaying.
  ///
  /// In en, this message translates to:
  /// **'No Track Playing'**
  String get playerNoTrackPlaying;

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get playerPrevious;

  /// No description provided for @playerNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get playerNext;

  /// No description provided for @playerLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get playerLike;

  /// No description provided for @playerUnlike.
  ///
  /// In en, this message translates to:
  /// **'Unlike'**
  String get playerUnlike;

  /// No description provided for @playerMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get playerMute;

  /// No description provided for @playerUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get playerUnmute;

  /// No description provided for @playerStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get playerStop;

  /// No description provided for @playerStopAndClose.
  ///
  /// In en, this message translates to:
  /// **'Stop & Close'**
  String get playerStopAndClose;

  /// No description provided for @playerShuffleOn.
  ///
  /// In en, this message translates to:
  /// **'Shuffle on'**
  String get playerShuffleOn;

  /// No description provided for @playerShuffleOff.
  ///
  /// In en, this message translates to:
  /// **'Shuffle off'**
  String get playerShuffleOff;

  /// No description provided for @playerRepeatOff.
  ///
  /// In en, this message translates to:
  /// **'Repeat off'**
  String get playerRepeatOff;

  /// No description provided for @playerRepeatQueue.
  ///
  /// In en, this message translates to:
  /// **'Repeat queue'**
  String get playerRepeatQueue;

  /// No description provided for @playerRepeatTrack.
  ///
  /// In en, this message translates to:
  /// **'Repeat track'**
  String get playerRepeatTrack;

  /// No description provided for @playerLyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get playerLyrics;

  /// No description provided for @playerQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get playerQueue;

  /// No description provided for @playerSleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep Timer'**
  String get playerSleepTimer;

  /// No description provided for @playerSleepTimerHeading.
  ///
  /// In en, this message translates to:
  /// **'SLEEP TIMER'**
  String get playerSleepTimerHeading;

  /// No description provided for @playerPlaybackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback Speed'**
  String get playerPlaybackSpeed;

  /// No description provided for @playerPlaybackSpeedHeading.
  ///
  /// In en, this message translates to:
  /// **'PLAYBACK SPEED'**
  String get playerPlaybackSpeedHeading;

  /// No description provided for @playerScrollToLyrics.
  ///
  /// In en, this message translates to:
  /// **'Scroll to Lyrics & Info'**
  String get playerScrollToLyrics;

  /// No description provided for @playerLyricsAndDetails.
  ///
  /// In en, this message translates to:
  /// **'Lyrics & Details'**
  String get playerLyricsAndDetails;

  /// No description provided for @playerLiveLyrics.
  ///
  /// In en, this message translates to:
  /// **'Live Lyrics'**
  String get playerLiveLyrics;

  /// No description provided for @playerCopyLyrics.
  ///
  /// In en, this message translates to:
  /// **'Copy lyrics'**
  String get playerCopyLyrics;

  /// No description provided for @playerLyricsCopied.
  ///
  /// In en, this message translates to:
  /// **'Lyrics copied to clipboard'**
  String get playerLyricsCopied;

  /// No description provided for @playerFullSheet.
  ///
  /// In en, this message translates to:
  /// **'Full Sheet'**
  String get playerFullSheet;

  /// No description provided for @playerLyricsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Lyrics Unavailable'**
  String get playerLyricsUnavailable;

  /// No description provided for @playerLyricsNotAvailableTrack.
  ///
  /// In en, this message translates to:
  /// **'Lyrics not available for this track'**
  String get playerLyricsNotAvailableTrack;

  /// No description provided for @playerLyricsFailedLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load lyrics'**
  String get playerLyricsFailedLoad;

  /// No description provided for @playerLyricsSearching.
  ///
  /// In en, this message translates to:
  /// **'Finding synchronized lyrics...'**
  String get playerLyricsSearching;

  /// No description provided for @playerLyricsNoSyncedFound.
  ///
  /// In en, this message translates to:
  /// **'No synced lyrics found in database for\n\"{title}\"'**
  String playerLyricsNoSyncedFound(String title);

  /// No description provided for @playerLyricsSearchOnline.
  ///
  /// In en, this message translates to:
  /// **'Search Online'**
  String get playerLyricsSearchOnline;

  /// No description provided for @playerLyricsSyncedBadge.
  ///
  /// In en, this message translates to:
  /// **'SYNCED'**
  String get playerLyricsSyncedBadge;

  /// No description provided for @playerLyricsOriginalScript.
  ///
  /// In en, this message translates to:
  /// **'Original Script'**
  String get playerLyricsOriginalScript;

  /// No description provided for @playerLyricsPhonetic.
  ///
  /// In en, this message translates to:
  /// **'Phonetic Romanization (Romaji)'**
  String get playerLyricsPhonetic;

  /// No description provided for @playerLyricsKaraokeView.
  ///
  /// In en, this message translates to:
  /// **'Karaoke View'**
  String get playerLyricsKaraokeView;

  /// No description provided for @playerLyricsPlainText.
  ///
  /// In en, this message translates to:
  /// **'Full Plain Text'**
  String get playerLyricsPlainText;

  /// No description provided for @playerLyricsSyncWithPlayback.
  ///
  /// In en, this message translates to:
  /// **'Sync with playback'**
  String get playerLyricsSyncWithPlayback;

  /// No description provided for @playerLyricsLineSynced.
  ///
  /// In en, this message translates to:
  /// **'Line-synced'**
  String get playerLyricsLineSynced;

  /// No description provided for @playerLyricsUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Unsynced'**
  String get playerLyricsUnsynced;

  /// No description provided for @playerLyricsProvider.
  ///
  /// In en, this message translates to:
  /// **'Provided by LRCLIB'**
  String get playerLyricsProvider;

  /// No description provided for @playerSeekingTo.
  ///
  /// In en, this message translates to:
  /// **'Seeking to {time}'**
  String playerSeekingTo(String time);

  /// No description provided for @playerArtistHeading.
  ///
  /// In en, this message translates to:
  /// **'ARTIST'**
  String get playerArtistHeading;

  /// No description provided for @playerArtistProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get playerArtistProfile;

  /// No description provided for @playerTrackDetailsHeading.
  ///
  /// In en, this message translates to:
  /// **'Track Details & Stats'**
  String get playerTrackDetailsHeading;

  /// No description provided for @playerViewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} views'**
  String playerViewsCount(String count);

  /// No description provided for @playerLikesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} likes'**
  String playerLikesCount(String count);

  /// No description provided for @playerLoadingDescription.
  ///
  /// In en, this message translates to:
  /// **'Loading track description...'**
  String get playerLoadingDescription;

  /// No description provided for @playerAlbumLine.
  ///
  /// In en, this message translates to:
  /// **'Album: {album}'**
  String playerAlbumLine(String album);

  /// No description provided for @playerNoExtraDescription.
  ///
  /// In en, this message translates to:
  /// **'No additional description for this track.'**
  String get playerNoExtraDescription;

  /// No description provided for @playerQueueUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up Next Queue'**
  String get playerQueueUpNext;

  /// No description provided for @playerQueueClear.
  ///
  /// In en, this message translates to:
  /// **'Clear queue'**
  String get playerQueueClear;

  /// No description provided for @playerQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'The queue is empty'**
  String get playerQueueEmpty;

  /// No description provided for @playerLiveIsland.
  ///
  /// In en, this message translates to:
  /// **'LIVE ISLAND'**
  String get playerLiveIsland;

  /// No description provided for @playerIslandPaused.
  ///
  /// In en, this message translates to:
  /// **'ISLAND · PAUSED'**
  String get playerIslandPaused;

  /// No description provided for @playerRestoreWindow.
  ///
  /// In en, this message translates to:
  /// **'Restore window'**
  String get playerRestoreWindow;

  /// No description provided for @playerCloseMiniPlayer.
  ///
  /// In en, this message translates to:
  /// **'Close mini player'**
  String get playerCloseMiniPlayer;

  /// No description provided for @settingsHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Settings & Engine'**
  String get settingsHeroSubtitle;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Interface'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsThemeModeHeading.
  ///
  /// In en, this message translates to:
  /// **'THEME MODE'**
  String get settingsThemeModeHeading;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsAppLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageSelectHeading.
  ///
  /// In en, this message translates to:
  /// **'SELECT APP LANGUAGE'**
  String get settingsLanguageSelectHeading;

  /// No description provided for @settingsLanguageUpdated.
  ///
  /// In en, this message translates to:
  /// **'App language updated to {language}'**
  String settingsLanguageUpdated(String language);

  /// No description provided for @settingsDynamicIsland.
  ///
  /// In en, this message translates to:
  /// **'Dynamic Island'**
  String get settingsDynamicIsland;

  /// No description provided for @settingsDynamicIslandSub.
  ///
  /// In en, this message translates to:
  /// **'In-app capsule replaces mini-player'**
  String get settingsDynamicIslandSub;

  /// No description provided for @settingsAmoled.
  ///
  /// In en, this message translates to:
  /// **'AMOLED Pure Black'**
  String get settingsAmoled;

  /// No description provided for @settingsAmoledSub.
  ///
  /// In en, this message translates to:
  /// **'True pitch-black theme for OLED screens'**
  String get settingsAmoledSub;

  /// No description provided for @settingsSectionPlayback.
  ///
  /// In en, this message translates to:
  /// **'Playback & Audio Engine'**
  String get settingsSectionPlayback;

  /// No description provided for @settingsDataSaver.
  ///
  /// In en, this message translates to:
  /// **'Data Saver Mode'**
  String get settingsDataSaver;

  /// No description provided for @settingsDataSaverSub.
  ///
  /// In en, this message translates to:
  /// **'Optimizes audio for 2G/3G mobile networks'**
  String get settingsDataSaverSub;

  /// No description provided for @settingsAudioQualityHeading.
  ///
  /// In en, this message translates to:
  /// **'AUDIO STREAM QUALITY'**
  String get settingsAudioQualityHeading;

  /// No description provided for @settingsQualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get settingsQualityHigh;

  /// No description provided for @settingsQualityHighSub.
  ///
  /// In en, this message translates to:
  /// **'256k AAC'**
  String get settingsQualityHighSub;

  /// No description provided for @settingsQualityStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get settingsQualityStandard;

  /// No description provided for @settingsQualityStandardSub.
  ///
  /// In en, this message translates to:
  /// **'128k AAC'**
  String get settingsQualityStandardSub;

  /// No description provided for @settingsQualityLow.
  ///
  /// In en, this message translates to:
  /// **'Data Saver'**
  String get settingsQualityLow;

  /// No description provided for @settingsQualityLowSub.
  ///
  /// In en, this message translates to:
  /// **'64k Opus'**
  String get settingsQualityLowSub;

  /// No description provided for @settingsContentRegion.
  ///
  /// In en, this message translates to:
  /// **'Content Region'**
  String get settingsContentRegion;

  /// No description provided for @settingsContentRegionSub.
  ///
  /// In en, this message translates to:
  /// **'Feed curated for {region}'**
  String settingsContentRegionSub(String region);

  /// No description provided for @settingsSelectRegionHeading.
  ///
  /// In en, this message translates to:
  /// **'SELECT CONTENT REGION'**
  String get settingsSelectRegionHeading;

  /// No description provided for @settingsRegionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Content region updated to {region}'**
  String settingsRegionUpdated(String region);

  /// No description provided for @settingsAutoplay.
  ///
  /// In en, this message translates to:
  /// **'Autoplay'**
  String get settingsAutoplay;

  /// No description provided for @settingsAutoplaySub.
  ///
  /// In en, this message translates to:
  /// **'Keep playing similar tracks when queue finishes'**
  String get settingsAutoplaySub;

  /// No description provided for @settingsSkipSilence.
  ///
  /// In en, this message translates to:
  /// **'Skip Silence'**
  String get settingsSkipSilence;

  /// No description provided for @settingsSkipSilenceSub.
  ///
  /// In en, this message translates to:
  /// **'Automatically trim silent gaps at track start and end'**
  String get settingsSkipSilenceSub;

  /// No description provided for @settingsCrossfade.
  ///
  /// In en, this message translates to:
  /// **'Track Crossfade'**
  String get settingsCrossfade;

  /// No description provided for @settingsCrossfadeHeading.
  ///
  /// In en, this message translates to:
  /// **'TRACK CROSSFADE'**
  String get settingsCrossfadeHeading;

  /// No description provided for @settingsCrossfadeOff.
  ///
  /// In en, this message translates to:
  /// **'Off — immediate cut between tracks'**
  String get settingsCrossfadeOff;

  /// No description provided for @settingsCrossfadeOnSub.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s seamless audio dissolve'**
  String settingsCrossfadeOnSub(int seconds);

  /// No description provided for @settingsCrossfadeOffLabel.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsCrossfadeOffLabel;

  /// No description provided for @settingsDspPreset.
  ///
  /// In en, this message translates to:
  /// **'Audio DSP Preset'**
  String get settingsDspPreset;

  /// No description provided for @settingsDspPresetHeading.
  ///
  /// In en, this message translates to:
  /// **'AUDIO DSP PRESET'**
  String get settingsDspPresetHeading;

  /// No description provided for @settingsDspPresetSub.
  ///
  /// In en, this message translates to:
  /// **'Speed: {speed}x · Pitch: {pitch}x'**
  String settingsDspPresetSub(String speed, String pitch);

  /// No description provided for @settingsSleepFade.
  ///
  /// In en, this message translates to:
  /// **'Gentle Sleep Fade-Out'**
  String get settingsSleepFade;

  /// No description provided for @settingsSleepFadeSub.
  ///
  /// In en, this message translates to:
  /// **'Gradually attenuates volume over the final 30 seconds before pausing'**
  String get settingsSleepFadeSub;

  /// No description provided for @settingsSectionStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage & Diagnostics'**
  String get settingsSectionStorage;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get settingsClearCache;

  /// No description provided for @settingsClearCacheSub.
  ///
  /// In en, this message translates to:
  /// **'Frees temporary memory & media cache without losing library'**
  String get settingsClearCacheSub;

  /// No description provided for @settingsClearBtn.
  ///
  /// In en, this message translates to:
  /// **'CLEAR'**
  String get settingsClearBtn;

  /// No description provided for @settingsCacheClearedToast.
  ///
  /// In en, this message translates to:
  /// **'Temporary memory and media cache cleared.'**
  String get settingsCacheClearedToast;

  /// No description provided for @settingsExportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get settingsExportBackup;

  /// No description provided for @settingsImportBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get settingsImportBackup;

  /// No description provided for @settingsBackupSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Backup saved successfully!'**
  String get settingsBackupSavedToast;

  /// No description provided for @settingsBackupCancelledToast.
  ///
  /// In en, this message translates to:
  /// **'Backup cancelled.'**
  String get settingsBackupCancelledToast;

  /// No description provided for @settingsRestoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get settingsRestoreBackup;

  /// No description provided for @settingsRestoreBackupSub.
  ///
  /// In en, this message translates to:
  /// **'Seamlessly restore your library and history'**
  String get settingsRestoreBackupSub;

  /// No description provided for @settingsNoAutoBackups.
  ///
  /// In en, this message translates to:
  /// **'No backups automatically detected'**
  String get settingsNoAutoBackups;

  /// No description provided for @settingsNoAutoBackupsSub.
  ///
  /// In en, this message translates to:
  /// **'Checked Documents and Downloads folders.\nYou can browse any backup file manually below.'**
  String get settingsNoAutoBackupsSub;

  /// No description provided for @settingsBrowseBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Browse Other Backup File...'**
  String get settingsBrowseBackupFile;

  /// No description provided for @settingsExportLogs.
  ///
  /// In en, this message translates to:
  /// **'Export Diagnostic Logs'**
  String get settingsExportLogs;

  /// No description provided for @settingsExportLogsSub.
  ///
  /// In en, this message translates to:
  /// **'Save error log bundle to report issues'**
  String get settingsExportLogsSub;

  /// No description provided for @settingsLogsExportedToast.
  ///
  /// In en, this message translates to:
  /// **'Logs exported! Ready to share.'**
  String get settingsLogsExportedToast;

  /// No description provided for @settingsLogsCancelledToast.
  ///
  /// In en, this message translates to:
  /// **'Log export cancelled.'**
  String get settingsLogsCancelledToast;

  /// No description provided for @settingsUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Software Updates'**
  String get settingsUpdatesTitle;

  /// No description provided for @settingsUpdatesAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'A new release is ready to install'**
  String get settingsUpdatesAvailableTitle;

  /// No description provided for @settingsUpdatesUpToDateSub.
  ///
  /// In en, this message translates to:
  /// **'System patches & playback engine up to date'**
  String get settingsUpdatesUpToDateSub;

  /// No description provided for @settingsUpdatesVerified.
  ///
  /// In en, this message translates to:
  /// **'Latest build verified'**
  String get settingsUpdatesVerified;

  /// No description provided for @settingsUpdatesChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get settingsUpdatesChecking;

  /// No description provided for @settingsUpdatesBtnUpdate.
  ///
  /// In en, this message translates to:
  /// **'UPDATE'**
  String get settingsUpdatesBtnUpdate;

  /// No description provided for @settingsUpdatesBtnCheck.
  ///
  /// In en, this message translates to:
  /// **'CHECK'**
  String get settingsUpdatesBtnCheck;

  /// No description provided for @settingsLatestVersionToast.
  ///
  /// In en, this message translates to:
  /// **'You are on the latest version (v{version}).'**
  String settingsLatestVersionToast(String version);

  /// No description provided for @settingsAboutDesc.
  ///
  /// In en, this message translates to:
  /// **'Music deserves better than interruptions.\n\nEuphony is an open-source, ad-free music streaming client built with Flutter.'**
  String get settingsAboutDesc;

  /// No description provided for @settingsSupportHeading.
  ///
  /// In en, this message translates to:
  /// **'SUPPORT EUPHONY'**
  String get settingsSupportHeading;

  /// No description provided for @settingsFreeBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep Music Free & Independent'**
  String get settingsFreeBannerTitle;

  /// No description provided for @settingsFreeBannerDesc.
  ///
  /// In en, this message translates to:
  /// **'Euphony has zero ads, zero trackers, and zero subscriptions. Your contribution helps sustain development and servers.'**
  String get settingsFreeBannerDesc;

  /// No description provided for @updateBannerTag.
  ///
  /// In en, this message translates to:
  /// **'NEW UPDATE READY'**
  String get updateBannerTag;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateGetUpdate.
  ///
  /// In en, this message translates to:
  /// **'Get Update'**
  String get updateGetUpdate;

  /// No description provided for @updateDownloadBrowser.
  ///
  /// In en, this message translates to:
  /// **'Download in browser'**
  String get updateDownloadBrowser;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get updateDownloading;

  /// No description provided for @updateAllIntact.
  ///
  /// In en, this message translates to:
  /// **'All playlists, favorites, downloads & settings remain intact.'**
  String get updateAllIntact;

  /// No description provided for @errorReloadScreen.
  ///
  /// In en, this message translates to:
  /// **'Reload Screen'**
  String get errorReloadScreen;

  /// No description provided for @errorCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Error Code'**
  String get errorCopyCode;

  /// No description provided for @errorReportCopied.
  ///
  /// In en, this message translates to:
  /// **'Report Copied'**
  String get errorReportCopied;

  /// No description provided for @errorCopiedToast.
  ///
  /// In en, this message translates to:
  /// **'Copied error report ({code}) to clipboard!'**
  String errorCopiedToast(String code);

  /// No description provided for @sourceRadioTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get sourceRadioTitle;

  /// No description provided for @sourceRadioSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search live radio stations or genres...'**
  String get sourceRadioSearchHint;

  /// No description provided for @sourceFilterTopStations.
  ///
  /// In en, this message translates to:
  /// **'Top Voted'**
  String get sourceFilterTopStations;

  /// No description provided for @sourceFilterSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get sourceFilterSaved;

  /// No description provided for @sourceRadioLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach Radio Browser servers'**
  String get sourceRadioLoadError;

  /// No description provided for @sourceRadioNoSaved.
  ///
  /// In en, this message translates to:
  /// **'Star stations to keep your favorites here'**
  String get sourceRadioNoSaved;

  /// No description provided for @sourcePodcastsTitle.
  ///
  /// In en, this message translates to:
  /// **'Podcasts'**
  String get sourcePodcastsTitle;

  /// No description provided for @sourcePodcastsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search podcasts or paste RSS feed URL...'**
  String get sourcePodcastsSearchHint;

  /// No description provided for @sourcePodcastsAddRss.
  ///
  /// In en, this message translates to:
  /// **'Add RSS Feed'**
  String get sourcePodcastsAddRss;

  /// No description provided for @sourcePodcastsSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get sourcePodcastsSubscribe;

  /// No description provided for @sourcePodcastsSubscribed.
  ///
  /// In en, this message translates to:
  /// **'SUBSCRIBED'**
  String get sourcePodcastsSubscribed;

  /// No description provided for @sourcePodcastsSubscribedBtn.
  ///
  /// In en, this message translates to:
  /// **'Subscribed'**
  String get sourcePodcastsSubscribedBtn;

  /// No description provided for @sourcePodcastsDiscover.
  ///
  /// In en, this message translates to:
  /// **'DISCOVER PODCASTS'**
  String get sourcePodcastsDiscover;

  /// No description provided for @sourcePodcastsFeedError.
  ///
  /// In en, this message translates to:
  /// **'Could not parse podcast RSS feed'**
  String get sourcePodcastsFeedError;

  /// No description provided for @sourceAudiobooksTitle.
  ///
  /// In en, this message translates to:
  /// **'Audiobooks'**
  String get sourceAudiobooksTitle;

  /// No description provided for @sourceAudiobooksSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search LibriVox audiobooks by title or author...'**
  String get sourceAudiobooksSearchHint;

  /// No description provided for @sourceAudiobooksImportLocal.
  ///
  /// In en, this message translates to:
  /// **'Import Local Audiobook'**
  String get sourceAudiobooksImportLocal;

  /// No description provided for @sourceAudiobooksContinue.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE LISTENING'**
  String get sourceAudiobooksContinue;

  /// No description provided for @sourceAudiobooksMyBooks.
  ///
  /// In en, this message translates to:
  /// **'SAVED & LOCAL AUDIOBOOKS'**
  String get sourceAudiobooksMyBooks;

  /// No description provided for @sourceAudiobooksPublicDomain.
  ///
  /// In en, this message translates to:
  /// **'PUBLIC DOMAIN AUDIOBOOKS'**
  String get sourceAudiobooksPublicDomain;

  /// No description provided for @sourceLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Files'**
  String get sourceLocalTitle;

  /// No description provided for @sourceLocalPickFiles.
  ///
  /// In en, this message translates to:
  /// **'Add Audio Files'**
  String get sourceLocalPickFiles;

  /// No description provided for @sourceLocalScanFolder.
  ///
  /// In en, this message translates to:
  /// **'Scan Folder'**
  String get sourceLocalScanFolder;

  /// No description provided for @sourceLocalFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filter local audio tracks...'**
  String get sourceLocalFilterHint;

  /// No description provided for @sourceLocalEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No local audio files yet'**
  String get sourceLocalEmptyTitle;

  /// No description provided for @sourceLocalEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Pick MP3, FLAC, M4A, M4B, OGG, or WAV files from your device to play offline.'**
  String get sourceLocalEmptySub;

  /// No description provided for @sourceLocalAddedCount.
  ///
  /// In en, this message translates to:
  /// **'Added {count} local audio track(s)'**
  String sourceLocalAddedCount(int count);

  /// No description provided for @actionPlayAll.
  ///
  /// In en, this message translates to:
  /// **'Play All'**
  String get actionPlayAll;

  /// No description provided for @actionShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get actionShuffle;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchNoResults;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
