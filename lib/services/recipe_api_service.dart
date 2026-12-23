import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../models/recipe.dart';

class RecipeApiService {
  static const Duration timeout = Duration(seconds: 15);

  String get _baseUrl {
    final projectId = Firebase.app().options.projectId;

    return 'https://firestore.googleapis.com/v1/'
        'projects/$projectId/databases/(default)/documents';
  }

  String _recipesUrl(String uid) =>
      '$_baseUrl/users/$uid/recipes';

  Future<Map<String, String>> _headers(String uid) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.uid != uid) {
      throw Exception('Pengguna belum login');
    }

    final token = await user.getIdToken();

    if (token == null) {
      throw Exception('Token autentikasi tidak tersedia');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _encodeValue(dynamic value) {
    if (value == null) {
      return {'nullValue': null};
    }

    if (value is String) {
      return {'stringValue': value};
    }

    if (value is int) {
      return {'integerValue': value.toString()};
    }

    if (value is double) {
      return {'doubleValue': value};
    }

    if (value is bool) {
      return {'booleanValue': value};
    }

    if (value is List) {
      return {
        'arrayValue': {
          'values': value.map(_encodeValue).toList(),
        },
      };
    }

    if (value is Map) {
      return {
        'mapValue': {
          'fields': _encodeFields(
            Map<String, dynamic>.from(value),
          ),
        },
      };
    }

    throw Exception('Tipe data tidak didukung');
  }

  Map<String, dynamic> _encodeFields(
    Map<String, dynamic> data,
  ) {
    return data.map(
      (key, value) => MapEntry(key, _encodeValue(value)),
    );
  }

  dynamic _decodeValue(Map<String, dynamic> value) {
    if (value.containsKey('stringValue')) {
      return value['stringValue'];
    }

    if (value.containsKey('integerValue')) {
      return int.parse(value['integerValue'].toString());
    }

    if (value.containsKey('doubleValue')) {
      return value['doubleValue'];
    }

    if (value.containsKey('booleanValue')) {
      return value['booleanValue'];
    }

    if (value.containsKey('arrayValue')) {
      final array = Map<String, dynamic>.from(
        value['arrayValue'] ?? {},
      );

      final values = array['values'] as List<dynamic>? ?? [];

      return values
          .map(
            (item) => _decodeValue(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    if (value.containsKey('mapValue')) {
      final map = Map<String, dynamic>.from(
        value['mapValue'],
      );

      return _decodeFields(
        Map<String, dynamic>.from(map['fields'] ?? {}),
      );
    }

    return null;
  }

  Map<String, dynamic> _decodeFields(
    Map<String, dynamic> fields,
  ) {
    return fields.map(
      (key, value) => MapEntry(
        key,
        _decodeValue(Map<String, dynamic>.from(value)),
      ),
    );
  }

  Recipe _parseRecipe(Map<String, dynamic> document) {
    final name = document['name'] as String;
    final id = name.split('/').last;

    final fields = Map<String, dynamic>.from(
      document['fields'] ?? {},
    );

    return Recipe.fromJson({
      ..._decodeFields(fields),
      'id': id,
    });
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        'Firestore HTTP ${response.statusCode}: '
        '${response.body}',
      );
    }
  }

  // GET: Ambil resep milik pengguna.
  Future<List<Recipe>> getRecipes(String uid) async {
    final headers = await _headers(uid);
    final recipes = <Recipe>[];
    String? pageToken;

    do {
      final uri = Uri.parse(_recipesUrl(uid)).replace(
        queryParameters: {
          'pageSize': '100',
          'pageToken': ?pageToken,
        },
      );

      final response = await http
          .get(uri, headers: headers)
          .timeout(timeout);

      _checkResponse(response);

      final data =
          jsonDecode(response.body) as Map<String, dynamic>;

      final documents = data['documents'] as List<dynamic>? ?? [];

      recipes.addAll(
        documents.map(
          (doc) => _parseRecipe(
            Map<String, dynamic>.from(doc),
          ),
        ),
      );

      pageToken = data['nextPageToken'] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);

    return recipes;
  }

  // POST: Tambahkan resep milik pengguna.
  Future<Recipe> createRecipe(
    String uid,
    Recipe recipe,
  ) async {
    final headers = await _headers(uid);

    final uri = Uri.parse(_recipesUrl(uid)).replace(
      queryParameters: {
        'documentId': recipe.id,
      },
    );

    final response = await http
        .post(
          uri,
          headers: headers,
          body: jsonEncode({
            'fields': _encodeFields(recipe.toJson()),
          }),
        )
        .timeout(timeout);

    _checkResponse(response);

    return _parseRecipe(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  // PATCH: Perbarui resep milik pengguna.
  Future<Recipe> updateRecipe(
    String uid,
    Recipe recipe,
  ) async {
    final headers = await _headers(uid);

    final uri = Uri.parse(
      '${_recipesUrl(uid)}/${Uri.encodeComponent(recipe.id)}',
    ).replace(
      queryParameters: {
        'currentDocument.exists': 'true',
      },
    );

    final response = await http
        .patch(
          uri,
          headers: headers,
          body: jsonEncode({
            'fields': _encodeFields(recipe.toJson()),
          }),
        )
        .timeout(timeout);

    _checkResponse(response);

    return _parseRecipe(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  // DELETE: Hapus resep milik pengguna.
  Future<void> deleteRecipe(
    String uid,
    String recipeId,
  ) async {
    final headers = await _headers(uid);

    final uri = Uri.parse(
      '${_recipesUrl(uid)}/${Uri.encodeComponent(recipeId)}',
    );

    final response = await http
        .delete(uri, headers: headers)
        .timeout(timeout);

    _checkResponse(response);
  }
}