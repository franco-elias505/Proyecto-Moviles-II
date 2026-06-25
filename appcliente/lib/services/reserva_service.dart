import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/reserva.dart';
import 'api_config.dart';

class ReservaService {
  Future<List<Reserva>> reservasPorCliente(int clienteId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/reservas/cliente/$clienteId'),
      headers: const {'Accept': 'application/json'},
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = response.body.isEmpty ? [] : jsonDecode(response.body);
      final list = decoded is List
          ? decoded
          : decoded is Map && decoded['data'] is List
          ? decoded['data'] as List
          : const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(Reserva.fromJson)
          .toList();
    }

    throw Exception(_extractErrorMessage(response.body));
  }

  Future<void> crearReserva({
    required int clienteId,
    required int lugarId,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required double precioTotal,
    required double precioLimpieza,
    required double precioNoches,
    required double precioServicio,
  }) async {
    final body = {
      'cliente_id': clienteId,
      'idCliente': clienteId,
      'clienteId': clienteId,
      'lugar_id': lugarId,
      'idLugar': lugarId,
      'lugarId': lugarId,
      'fechaInicio': _formatDate(fechaInicio),
      'fechaFin': _formatDate(fechaFin),
      'precioTotal': precioTotal.toStringAsFixed(2),
      'precioLimpieza': precioLimpieza.toStringAsFixed(2),
      'precioNoches': precioNoches.toStringAsFixed(2),
      'precioServicio': precioServicio.toStringAsFixed(2),
    };

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/reservas'),
      headers: const {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) return;

    throw Exception(_extractErrorMessage(response.body));
  }

  String _formatDate(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  String _extractErrorMessage(String body) {
    if (body.isEmpty) return 'No se pudo guardar la reserva.';
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded.values.map((value) => value.toString()).join(' ');
      }
    } catch (_) {}
    return body;
  }
}
