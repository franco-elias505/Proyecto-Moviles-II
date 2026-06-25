import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/lugar.dart';
import '../models/search_filters.dart';
import 'api_config.dart';

class LugarService {
  Future<List<Lugar>> search(SearchFilters filters) {
    return _postList('/lugares/search', filters.toSimpleJson());
  }

  Future<List<Lugar>> advancedSearch(SearchFilters filters) {
    return _postList('/lugares/advancedsearch', filters.toAdvancedJson());
  }

  Future<Lugar> getLugar(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/lugares/$id'),
      headers: const {'Accept': 'application/json'},
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Lugar.fromJson(_decodeLugar(response.body));
    }
    throw Exception(_extractErrorMessage(response.body));
  }

  Future<List<Lugar>> _postList(String path, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: const {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final list = _decodeList(response.body);
      return list.map(Lugar.fromJson).toList();
    }

    throw Exception(_extractErrorMessage(response.body));
  }

  dynamic _decodeLugar(String body) {
    final decoded = body.isEmpty ? null : jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      final data = decoded['data'] ?? decoded['lugar'] ?? decoded['lugarData'];
      if (data is List && data.isNotEmpty) {
        return data.first;
      }
      if (data is Map<String, dynamic>) {
        return data['lugar'] ?? data;
      }
      return decoded;
    }
    if (decoded is List && decoded.isNotEmpty) {
      return decoded.first;
    }
    return decoded;
  }

  List<dynamic> _decodeList(String body) {
    final decoded = body.isEmpty ? null : jsonDecode(body);
    if (decoded is List) {
      return decoded;
    }
    if (decoded is Map<String, dynamic>) {
      final data = decoded['data'] ?? decoded['lugares'] ?? decoded['results'];
      if (data is List) {
        return data;
      }
      if (data is Map<String, dynamic>) {
        return [data];
      }
    }
    return const [];
  }

  String _extractErrorMessage(String body) {
    if (body.isEmpty) return 'No se pudo completar la solicitud.';
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded.values.map((value) => value.toString()).join(' ');
      }
    } catch (_) {}
    return body;
  }
}
