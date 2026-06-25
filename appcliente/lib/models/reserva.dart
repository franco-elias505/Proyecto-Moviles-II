import 'lugar.dart';

class Reserva {
  const Reserva({
    required this.id,
    required this.fechaInicio,
    required this.fechaFin,
    required this.precioTotal,
    required this.lugar,
  });

  final int id;
  final String fechaInicio;
  final String fechaFin;
  final String precioTotal;
  final List<Lugar> lugar;

  factory Reserva.fromJson(Map<String, dynamic> json) {
    final lugarJson = json['lugar'];
    final lugares = lugarJson is List
        ? lugarJson.map(Lugar.fromJson).toList()
        : lugarJson is Map<String, dynamic>
            ? [Lugar.fromJson(lugarJson)]
            : <Lugar>[];

    return Reserva(
      id: _asInt(json['id']),
      fechaInicio: (json['fechaInicio'] ?? json['fecha_inicio'] ?? '').toString(),
      fechaFin: (json['fechaFin'] ?? json['fecha_fin'] ?? '').toString(),
      precioTotal: (json['precioTotal'] ?? json['precio_total'] ?? '0').toString(),
      lugar: lugares,
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
