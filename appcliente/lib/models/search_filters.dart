class SearchFilters {
  const SearchFilters({
    required this.ciudad,
    required this.fechaLlegada,
    required this.fechaSalida,
    required this.huespedes,
    this.nombre,
    this.descripcion,
    this.precioMin,
    this.precioMax,
    this.camas,
    this.banos,
    this.habitaciones,
    this.wifi,
    this.parqueo,
    this.vehiculosParqueo,
  });

  final String ciudad;
  final DateTime? fechaLlegada;
  final DateTime? fechaSalida;
  final int huespedes;
  final String? nombre;
  final String? descripcion;
  final double? precioMin;
  final double? precioMax;
  final int? camas;
  final int? banos;
  final int? habitaciones;
  final bool? wifi;
  final bool? parqueo;
  final int? vehiculosParqueo;

  Map<String, dynamic> toSimpleJson() {
    return {
      'search': ciudad,
    }..removeWhere((_, value) => value == null || value == '');
  }

  Map<String, dynamic> toAdvancedJson() {
    return {
      'ciudad': ciudad,
      'descripcion': descripcion,
      'cantPersonas': huespedes,
      'cantCamas': camas,
      'cantBanios': banos,
      'cantHabitaciones': habitaciones,
      'tieneWifi': wifi == null ? null : (wifi! ? 1 : 0),
      'cantVehiculosParqueo': vehiculosParqueo,
      'precioNoche': precioMax,
    }..removeWhere((_, value) => value == null || value == '');
  }

  int get noches {
    if (fechaLlegada == null || fechaSalida == null) return 1;
    final days = fechaSalida!.difference(fechaLlegada!).inDays;
    return days <= 0 ? 1 : days;
  }
}

String? _formatDate(DateTime? value) {
  if (value == null) return null;
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}
