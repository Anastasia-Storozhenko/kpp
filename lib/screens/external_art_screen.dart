import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/art_api_repository.dart';
import '../models/artwork_model.dart';

class ExternalArtScreen extends StatefulWidget {
  const ExternalArtScreen({Key? key}) : super(key: key);

  @override
  State<ExternalArtScreen> createState() => _ExternalArtScreenState();
}

class _ExternalArtScreenState extends State<ExternalArtScreen> {
  late Future<List<Artwork>> _artworksFuture;
  final ArtApiRepository _repository = ArtApiRepository();

  @override
  void initState() {
    super.initState();
    _artworksFuture = _repository.fetchArtworks(limit: 20);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('External Art Gallery')),
      body: FutureBuilder<List<Artwork>>(
        future: _artworksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final artworks = snapshot.data ?? [];

          return ListView.builder(
            itemCount: artworks.length,
            itemBuilder: (context, index) {
              final artwork = artworks[index];
              return ListTile(
                leading: artwork.imageUrl != null
                    ? Image.network(
                  artwork.imageUrl!,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const SizedBox(
                      width: 50,
                      height: 50,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.broken_image);
                  },
                )
                    : const Icon(Icons.image, size: 50),
                title: Text(
                  artwork.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  artwork.artist ?? 'Unknown',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: artwork.date != null
                    ? Text(artwork.date!, style: const TextStyle(fontSize: 12))
                    : null,
                onTap: () {
                  _showArtworkDetails(artwork);
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showArtworkDetails(Artwork artwork) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          artwork.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (artwork.imageUrl != null)
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[200],
                  ),
                  child: Image.network(
                    artwork.imageUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image, size: 50, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Image not available'),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
              if (artwork.artist != null && artwork.artist!.isNotEmpty)
                _buildDetailRow('Artist:', artwork.artist!),
              if (artwork.date != null && artwork.date!.isNotEmpty)
                _buildDetailRow('Date:', artwork.date!),
              if (artwork.description != null && artwork.description!.isNotEmpty)
                _buildDetailRow('Description:', artwork.description!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}