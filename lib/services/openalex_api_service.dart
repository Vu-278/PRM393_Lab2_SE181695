import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/work.dart';

class OpenAlexApiService {
  static const String _baseUrl = 'https://api.openalex.org/works';

  static Future<List<Work>> searchWorks(String keyword, {String apiKey = ''}) async {
    if (keyword.trim().isEmpty) return [];

    final queryParams = {
      'search': keyword.trim(),
      'per_page': '50',
    };

    if (apiKey.trim().isNotEmpty) {
      queryParams['api_key'] = apiKey.trim();
    }

    final uri = Uri.parse(_baseUrl).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null) {
          return results
              .map((jsonWork) => Work.fromJson(jsonWork as Map<String, dynamic>))
              .toList();
        }
        return [];
      } else {
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network or API error: $e');
    }
  }
}
