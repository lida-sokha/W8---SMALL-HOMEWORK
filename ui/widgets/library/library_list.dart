import 'package:flutter/material.dart';
import '../../../model/songs/song.dart';
import '../../screens/library/view_model/library_view_model.dart';
import '../song/song_tile.dart';

class LibraryList extends StatelessWidget {
  final LibraryViewModel mv;
  final AsyncValue<List<Song>> state;
  const LibraryList({super.key, required this.mv, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.isLoading) {
      return Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 10),
            Text("Error: ${state.error}"),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => mv.retry(),
              child: const Text("Try Again"),
            ),
          ],
        ),
      );
    }
    final songs = state.data ?? [];
    if (songs.isEmpty) {
      return const Center(child: Text("No songs found."));
    }
    return ListView.builder(
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
        return SongTile(
          song: song,
          isPlaying: mv.isSongPlaying(song),
          onTap: () => mv.start(song),
        );
      },
    );
  }
}
