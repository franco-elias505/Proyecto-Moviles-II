import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_user.dart';
import '../models/auth_credentials.dart';
import 'api_config.dart';

class AuthService {
  Future<AppUser> signIn(LoginCredentials credentials) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/cliente/login'),
      headers: const {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': credentials.email,
        'password': credentials.password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.body.isEmpty) {
        return AppUser(
          id: 1,
          email: credentials.email,
          fullName: credentials.email,
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return AppUser.fromJson(decoded);
      }
      if (decoded is List &&
          decoded.isNotEmpty &&
          decoded.first is Map<String, dynamic>) {
        return AppUser.fromJson(decoded.first as Map<String, dynamic>);
      }
      return AppUser(
        id: 1,
        email: credentials.email,
        fullName: credentials.email,
      );
    }

    throw Exception(_extractErrorMessage(response.body));
  }

  Future<void> register(RegisterCredentials credentials) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/cliente/registro'),
      headers: const {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'nombrecompleto': credentials.fullName,
        'email': credentials.email,
        'password': credentials.password,
        'telefono': credentials.phone,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return;
    }

    throw Exception(_extractErrorMessage(response.body));
  }

  String _extractErrorMessage(String body) {
    if (body.isEmpty) {
      return 'No se pudo completar el registro.';
    }

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final messages = <String>[];
        for (final value in decoded.values) {
          if (value is List) {
            messages.addAll(value.map((item) => item.toString()));
          } else {
            messages.add(value.toString());
          }
        }
        if (messages.isNotEmpty) {
          return messages.join(' ');
        }
      }
    } catch (_) {
      // Se usa el cuerpo crudo si la API no devuelve JSON.
    }

    return body;
  }
}
