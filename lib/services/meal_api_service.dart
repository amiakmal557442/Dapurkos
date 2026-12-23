
import 'dart:convert';

import 'package:http/http.dart' as http;

class MealApiService {
  static const String _baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  final http.Client _client;

  MealApiService({http.Client? client})
      : _client = client ?? http.Client();

  Future<List<Map<String, dynamic>>> searchMeals(
    String keyword,
  ) async {
    final uri = Uri.parse(
      '$_baseUrl/search.php',
    ).replace(
      queryParameters: {'s': keyword},
    );

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mengambil data resep (${response.statusCode})',
        );
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      final meals = data['meals'];

      if (meals == null) {
        return [];
      }

      return List<Map<String, dynamic>>.from(
        meals.map(
          (meal) => Map<String, dynamic>.from(meal),
        ),
      );
    } on http.ClientException {
      throw Exception('Tidak dapat terhubung ke server.');
    } on FormatException {
      throw Exception('Format data dari server tidak valid.');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<Map<String, dynamic>?> getMealDetail(
    String mealId,
  ) async {
    final uri = Uri.parse(
      '$_baseUrl/lookup.php',
    ).replace(
      queryParameters: {'i': mealId},
    );

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mengambil detail resep (${response.statusCode})',
        );
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      final meals = data['meals'];

      if (meals == null || meals.isEmpty) {
        return null;
      }

      return Map<String, dynamic>.from(meals.first);
    } on http.ClientException {
      throw Exception('Tidak dapat terhubung ke server.');
    } on FormatException {
      throw Exception('Format data dari server tidak valid.');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
