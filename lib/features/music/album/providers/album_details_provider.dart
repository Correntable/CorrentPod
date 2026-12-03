import 'package:classipod/core/models/music_metadata.dart';
import 'package:classipod/core/providers/filtered_audio_files_provider.dart';
import 'package:classipod/core/utils/album_order.dart';
import 'package:classipod/core/utils/name_order.dart';
import 'package:classipod/features/music/album/models/album_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final albumDetailsProvider = Provider<List<AlbumModel>>((ref) {
  final metadataList =
      ref.watch(filteredAudioFilesProvider).value ?? <MusicMetadata>[];
  return buildAlbumDetails(metadataList);
});

/// Albums in the order used by Cover Flow, see [sortAlbumsForCoverFlow].
final coverFlowAlbumsProvider = Provider<List<AlbumModel>>((ref) {
  return sortAlbumsForCoverFlow(ref.watch(albumDetailsProvider));
});

final songAlbumArtworkProvider = Provider.autoDispose
    .family<String?, MusicMetadata?>((ref, song) {
      if (song == null) return null;
      if (!song.isSubsonic || song.remoteAlbumId == null) {
        return song.thumbnailPath;
      }
      final albums = ref.watch(albumDetailsProvider);
      for (final album in albums) {
        final first = album.albumSongs.firstOrNull;
        if (first?.serverId == song.serverId &&
            first?.remoteAlbumId == song.remoteAlbumId) {
          return album.albumArtPath ?? song.thumbnailPath;
        }
      }
      return song.thumbnailPath;
    });

List<AlbumModel> buildAlbumDetails(Iterable<MusicMetadata> metadataList) {
  final albumsByIdentity = <String, List<MusicMetadata>>{};

  for (final metadata in metadataList) {
    final albumIdentity = albumIdentityOf(metadata);
    albumsByIdentity.putIfAbsent(albumIdentity, () => []).add(metadata);
  }

  final albumDetails = albumsByIdentity.values.map((albumSongs) {
    final albumArtists = <String>{};
    for (final song in albumSongs) {
      albumArtists.addAll(song.albumArtistList);
    }

    final albumArtPath = albumSongs
        .map((song) => song.thumbnailPath)
        .whereType<String>()
        .firstOrNull;

    return AlbumModel(
      albumName: albumSongs.first.getAlbumName,
      albumArtPath: albumArtPath,
      albumArtistName: albumArtists.join('; '),
      albumSongs: albumSongs,
    );
  }).toList();

  // Sort by album name, using artist names to break ties.
  albumDetails.sort((a, b) {
    final albumComparison = compareNames(a.albumName, b.albumName);
    if (albumComparison != 0) return albumComparison;
    return compareNames(a.albumArtistName, b.albumArtistName);
  });

  // Sort the songs in each album by disc number, then track number.
  for (final album in albumDetails) {
    album.albumSongs.sort(compareAlbumTracks);
  }

  return albumDetails;
}

/// Sorts albums for Cover Flow:
///
/// 1. By album artist, in the same order as the "Artists" list
///    (see `artistNamesProvider`).
/// 2. Within the same artist, albums with a known year come first, in
///    chronological order. Albums without a year follow, alphabetically.
/// 3. Albums from the same year are sorted alphabetically.
List<AlbumModel> sortAlbumsForCoverFlow(Iterable<AlbumModel> albums) {
  final entries = albums.map(_CoverFlowSortEntry.new).toList()
    ..sort(_compareCoverFlowEntries);
  return entries.map((entry) => entry.album).toList();
}

class _CoverFlowSortEntry {
  _CoverFlowSortEntry(this.album)
    : artistNames = _albumArtistNames(album),
      year = _albumYear(album);

  final AlbumModel album;

  /// Album artists, ordered like the "Artists" list.
  final List<String> artistNames;

  /// Earliest known year of the album, null when unavailable.
  final int? year;
}

List<String> _albumArtistNames(AlbumModel album) {
  final names = <String>{};
  for (final song in album.albumSongs) {
    names.addAll(song.albumArtistList);
  }
  if (names.isEmpty) names.add(album.albumArtistName);
  return names.toList()..sort(_compareArtistNames);
}

int? _albumYear(AlbumModel album) {
  int? earliest;
  for (final song in album.albumSongs) {
    final year = song.year;
    if (year == null || year <= 0) continue;
    if (earliest == null || year < earliest) earliest = year;
  }
  return earliest;
}

int _compareArtistNames(String a, String b) {
  final comparison = compareNames(a, b);
  return comparison != 0 ? comparison : a.compareTo(b);
}

int _compareArtistLists(List<String> a, List<String> b) {
  final shared = a.length < b.length ? a.length : b.length;
  for (var i = 0; i < shared; i++) {
    final comparison = _compareArtistNames(a[i], b[i]);
    if (comparison != 0) return comparison;
  }
  return a.length.compareTo(b.length);
}

int _compareCoverFlowEntries(_CoverFlowSortEntry a, _CoverFlowSortEntry b) {
  final artistComparison = _compareArtistLists(a.artistNames, b.artistNames);
  if (artistComparison != 0) return artistComparison;

  final aYear = a.year;
  final bYear = b.year;
  if (aYear != null && bYear != null) {
    final yearComparison = aYear.compareTo(bYear);
    if (yearComparison != 0) return yearComparison;
  } else if (aYear != null) {
    return -1;
  } else if (bYear != null) {
    return 1;
  }

  final nameComparison = compareNames(a.album.albumName, b.album.albumName);
  if (nameComparison != 0) return nameComparison;
  final rawNameComparison = a.album.albumName.compareTo(b.album.albumName);
  if (rawNameComparison != 0) return rawNameComparison;

  return _albumKey(a.album).compareTo(_albumKey(b.album));
}

String _albumKey(AlbumModel album) =>
    album.albumSongs.firstOrNull?.identity ?? '';
