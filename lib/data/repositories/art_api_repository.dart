import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/artwork_model.dart';

class ArtApiRepository {
  static const String _baseUrl = 'https://api.artic.edu/api/v1';

  Future<List<Artwork>> fetchArtworks({int limit = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/artworks?limit=$limit&fields=id,title,artist_display,description,image_id,date_display,medium_display'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final records = data['data'] as List;

        return records
            .where((json) => json['image_id'] != null) // Тільки з зображеннями
            .map((json) => Artwork.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load artworks');
      }
    } catch (e) {
      print('API Error: $e');
      return [];
    }
  }

  Future<List<Artwork>> searchArtworks(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/artworks/search?q=$query&limit=10&fields=id,title,artist_display,description,image_id,date_display,medium_display'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final records = data['data'] as List;

        return records
            .where((json) => json['image_id'] != null)
            .map((json) => Artwork.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to search artworks');
      }
    } catch (e) {
      print('API Error: $e');
      return [];
    }
  }
}