import 'package:euphony/data/local/media_sources_store.dart';
import 'package:euphony/data/remote/audiobook_service.dart';
import 'package:euphony/data/remote/podcast_service.dart';
import 'package:euphony/data/remote/radio_browser_service.dart';
import 'package:euphony/domain/artist_ref.dart';
import 'package:euphony/domain/song.dart';
import 'package:euphony/playback/local_audio_service.dart';
import 'package:euphony/playback/player_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('RadioBrowserService', () {
    test(
      'parses valid stations, deduplicates stream URLs, and maps to Song',
      () {
        final raw = [
          {
            'stationuuid': 'abc-123',
            'name': 'Lofi Hip Hop Radio',
            'url_resolved': 'https://stream.example.com/lofi.mp3',
            'url': 'https://stream.example.com/fallback.mp3',
            'favicon': 'https://stream.example.com/icon.png',
            'country': 'Germany',
            'countrycode': 'DE',
            'language': 'english',
            'tags': 'lofi, chill, beats',
            'codec': 'MP3',
            'bitrate': 128,
            'votes': 450,
            'homepage': 'https://example.com',
          },
          {
            'stationuuid': 'dup-1',
            'name': 'Duplicate Stream',
            'url_resolved': 'https://stream.example.com/lofi.mp3',
          },
          {
            'stationuuid': 'bad-scheme',
            'name': 'Bad Scheme',
            'url': 'ftp://stream.example.com/invalid.mp3',
          },
        ];

        final stations = RadioBrowserService.parseStationsJson(raw);
        expect(stations, hasLength(1));

        final st = stations.first;
        expect(st.stationUuid, 'abc-123');
        expect(st.tags, ['lofi', 'chill', 'beats']);

        final song = st.toSong();
        expect(song.kind, SongKind.radio);
        expect(song.isLive, isTrue);
        expect(song.streamUrl, 'https://stream.example.com/lofi.mp3');
        expect(song.id.contains(':'), isFalse);
        expect(resolveDirectStream(song)?.direct, isTrue);
      },
    );
  });

  group('PodcastService', () {
    test('parses RSS 2.0 podcast feed including duration and pubDate', () {
      const rssXml = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:itunes="http://www.itunes.com/dtds/podcast-1.0.dtd">
  <channel>
    <title>Open Tech Weekly</title>
    <itunes:author>Jane Doe</itunes:author>
    <description>&lt;p&gt;Weekly software show.&lt;/p&gt;</description>
    <itunes:image href="https://cdn.example.com/cover.jpg"/>
    <itunes:category text="Technology"/>
    <item>
      <guid>ep-42</guid>
      <title>Flutter Desktop Architecture</title>
      <pubDate>Tue, 14 Oct 2025 08:30:00 +0000</pubDate>
      <itunes:duration>01:12:05</itunes:duration>
      <enclosure url="https://cdn.example.com/ep42.mp3" type="audio/mpeg" length="12345"/>
    </item>
    <item>
      <guid>ep-41</guid>
      <title>Audio Pipelines</title>
      <itunes:duration>45:30</itunes:duration>
      <enclosure url="https://cdn.example.com/ep41.m4a" type="audio/mp4"/>
    </item>
  </channel>
</rss>''';

      final parsed = PodcastService.parseRssXml(
        rssXml,
        feedUrl: 'https://example.com/feed.xml',
      );
      expect(parsed.show, isNotNull);
      expect(parsed.show!.title, 'Open Tech Weekly');
      expect(parsed.show!.author, 'Jane Doe');
      expect(parsed.show!.description, 'Weekly software show.');
      expect(parsed.episodes, hasLength(2));

      final ep1 = parsed.episodes.first;
      expect(ep1.duration, const Duration(hours: 1, minutes: 12, seconds: 5));
      expect(ep1.publishedAt, DateTime.utc(2025, 10, 14, 8, 30));

      final song = ep1.toSong();
      expect(song.kind, SongKind.episode);
      expect(song.isSpokenWord, isTrue);
      expect(song.streamUrl, 'https://cdn.example.com/ep42.mp3');
      expect(song.id.contains(':'), isFalse);

      expect(
        parsed.episodes[1].duration,
        const Duration(minutes: 45, seconds: 30),
      );
    });

    test('parses iTunes podcast search response', () {
      final response = {
        'results': [
          {
            'collectionId': 12345,
            'collectionName': 'FLOSS Weekly',
            'artistName': 'TWiT',
            'feedUrl': 'https://feeds.twit.tv/floss.xml',
            'artworkUrl600': 'https://cdn.example.com/floss.jpg',
            'primaryGenreName': 'Technology',
          },
          {'collectionId': 999, 'collectionName': 'No Feed Show'},
        ],
      };

      final shows = PodcastService.parseItunesSearchResponse(response);
      expect(shows, hasLength(1));
      expect(shows.first.title, 'FLOSS Weekly');
      expect(shows.first.feedUrl, 'https://feeds.twit.tv/floss.xml');
    });
  });

  group('AudiobookService', () {
    test(
      'parses LibriVox books and extended chapters with Archive cover art',
      () {
        final response = {
          'books': [
            {
              'id': '99',
              'title': 'The Time Machine',
              'description': '<p>Classic sci-fi novella.</p>',
              'url_rss': 'https://librivox.org/rss/99',
              'url_iarchive':
                  'http://www.archive.org/details/time_machine_librivox',
              'totaltime': '03:15:00',
              'language': 'English',
              'authors': [
                {'first_name': 'H. G.', 'last_name': 'Wells'},
              ],
              'sections': [
                {
                  'id': '101',
                  'section_number': '1',
                  'title': 'Chapter I',
                  'listen_url':
                      'https://archive.org/download/time_machine/ch01.mp3',
                  'playtime': '920',
                },
              ],
            },
          ],
        };

        final books = AudiobookService.parseLibriVoxResponse(response);
        expect(books, hasLength(1));
        final book = books.first;
        expect(book.title, 'The Time Machine');
        expect(book.author, 'H. G. Wells');
        expect(
          book.artworkUrl,
          'https://archive.org/services/img/time_machine_librivox',
        );
        expect(book.chapters, hasLength(1));

        final chapterSong = book.chapters.first.toSong();
        expect(chapterSong.kind, SongKind.audiobook);
        expect(chapterSong.isSpokenWord, isTrue);
        expect(chapterSong.duration, const Duration(seconds: 920));
      },
    );
  });

  group('LocalAudioService', () {
    test('classifies m4b as audiobook and sorts chapters naturally', () {
      final service = LocalAudioService();
      final songs = service.songsFromFilePaths([
        '/audio/Chapter 10.mp3',
        '/audio/02 - Chapter Two.mp3',
        '/books/Dune.m4b',
      ]);

      expect(songs, hasLength(3));
      // Sorted naturally: 02 - Chapter Two, Chapter 10, Dune.m4b
      expect(songs[0].title, 'Chapter Two');
      expect(songs[1].title, 'Chapter 10');
      expect(songs[2].kind, SongKind.audiobook);
      expect(songs[2].isLocalFile, isTrue);
      expect(songs[2].streamUrl, startsWith('file://'));
    });

    test('parses Artist - Title filenames', () {
      final parsed = LocalAudioService.parseArtistAndTitle(
        '03. Boards of Canada - Roygbiv',
      );
      expect(parsed.artist, 'Boards of Canada');
      expect(parsed.title, 'Roygbiv');
    });
  });

  group('MediaSourcesStore & Player helpers', () {
    test(
      'persists spoken-word resume positions and clears on completion',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final store = MediaSourcesStore(prefs);

        const episode = Song(
          id: 'podcast_1_ep1',
          title: 'Episode 1',
          artists: [ArtistRef(name: 'Host')],
          kind: SongKind.episode,
          duration: Duration(minutes: 30),
          streamUrl: 'https://example.com/ep1.mp3',
        );

        // Too short (< 5s resume threshold)
        await store.saveProgress(
          song: episode,
          position: const Duration(seconds: 2),
          totalDuration: const Duration(minutes: 30),
        );
        expect(store.readResumePosition(episode.id), isNull);

        // Meaningful position saved cleanly
        await store.saveProgress(
          song: episode,
          position: const Duration(minutes: 12),
          totalDuration: const Duration(minutes: 30),
        );
        expect(
          store.readResumePosition(episode.id),
          const Duration(minutes: 12),
        );

        // Near completion (>= 97%) clears resume entry
        await store.saveProgress(
          song: episode,
          position: const Duration(minutes: 29, seconds: 52),
          totalDuration: const Duration(minutes: 30),
        );
        expect(store.readResumePosition(episode.id), isNull);
      },
    );

    test('Song JSON round-trip preserves kind, streamUrl, and isLive', () {
      const original = Song(
        id: 'radio_xyz',
        title: 'Synthwave FM',
        artists: [ArtistRef(name: 'Germany · 192kbps')],
        kind: SongKind.radio,
        streamUrl: 'https://radio.example.com/live',
        isLive: true,
      );

      final restored = Song.fromJson(original.toJson());
      expect(restored, isNotNull);
      expect(restored!.kind, SongKind.radio);
      expect(restored.streamUrl, 'https://radio.example.com/live');
      expect(restored.isLive, isTrue);
    });

    test('isPrematureCompletion returns false for direct streams', () {
      expect(
        isPrematureCompletion(
          position: const Duration(seconds: 20),
          duration: const Duration(minutes: 5),
          isDirect: true,
        ),
        isFalse,
      );
    });
  });
}
