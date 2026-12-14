import 'package:flutter/material.dart';
import '../models/song_model.dart';
import '../services/itunes_api.dart';
import 'music_player_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController =
  TextEditingController();

  List<Song> searchResults = [];
  bool isLoading = false;
  bool hasSearched = false;
  String? errorMessage;

  Future<void> searchSongs(String query) async {
    if (query.trim().isEmpty || isLoading) return;

    setState(() {
      isLoading = true;
      hasSearched = true;
      errorMessage = null;
    });

    try {
      final songs = await ItunesApi.fetchSongs(query.trim());

      if (!mounted) return;

      setState(() {
        searchResults = songs;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        searchResults = [];
        errorMessage = 'Gagal mencari lagu. Coba lagi.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: searchSongs,
              decoration: InputDecoration(
                hintText: 'Cari lagu atau penyanyi...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () {
                    searchSongs(searchController.text);
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : errorMessage != null
                  ? Center(
                child: Text(errorMessage!),
              )
                  : searchResults.isEmpty
                  ? Center(
                child: Text(
                  hasSearched
                      ? 'Lagu tidak ditemukan'
                      : 'Cari lagu favorit kamu',
                ),
              )
                  : ListView.builder(
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final song = searchResults[index];

                  return ListTile(
                    leading: ClipRRect(
                      borderRadius:
                      BorderRadius.circular(8),
                      child: Image.network(
                        song.artworkUrl100,
                        width: 55,
                        height: 55,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) {
                          return const Icon(
                            Icons.music_note,
                            size: 45,
                          );
                        },
                      ),
                    ),
                    title: Text(
                      song.trackName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(song.artistName),
                    trailing: const Icon(
                      Icons.play_circle_outline,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              MusicPlayerPage(
                                song: song,
                                playlist: searchResults,
                                index: index,
                              ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
