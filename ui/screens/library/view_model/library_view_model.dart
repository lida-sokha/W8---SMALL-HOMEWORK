import 'package:flutter/material.dart';
import '../../../../data/repositories/songs/song_repository.dart';
import '../../../states/player_state.dart';
import '../../../../model/songs/song.dart';

class AsyncValue<T> {
  final T? data;
  final Object? error;
  final bool isLoading;

  AsyncValue.loading() : data = null, error = null, isLoading = true;
  AsyncValue.data(this.data) : error = null, isLoading = false;
  AsyncValue.error(this.error) : data = null, isLoading = false;
}

class LibraryViewModel extends ChangeNotifier {
  final SongRepository songRepository;
  final PlayerState playerState;
  List<Song>? _songs;

  AsyncValue<List<Song>> songsState = AsyncValue.loading();
  LibraryViewModel({required this.songRepository, required this.playerState}) {
    playerState.addListener(notifyListeners);

    // init
    _init();
  }

  List<Song> get songs => _songs == null ? [] : _songs!;

  @override
  void dispose() {
    playerState.removeListener(notifyListeners);
    super.dispose();
  }

  Future<void> _init() async {
    // 1 - Fetch songs
    songsState = AsyncValue.loading();
    notifyListeners();
    try {
      final fetchedSongs = await songRepository.fetchSongs();
      songsState = AsyncValue.data(fetchedSongs);
    } catch (e) {
      songsState = AsyncValue.error(e);
    }
    // 2 - notify listeners
    notifyListeners();
  }

  bool isSongPlaying(Song song) => playerState.currentSong == song;

  void start(Song song) => playerState.start(song);
  void stop(Song song) => playerState.stop();
  void retry(){
    _init();
  }
}
