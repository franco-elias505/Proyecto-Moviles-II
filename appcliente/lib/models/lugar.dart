class Arrendatario {
  const Arrendatario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.telefono,
  });

  final int id;
  final String nombre;
  final String email;
  final String telefono;

  factory Arrendatario.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return Arrendatario(
        id: _asInt(json['id'] ?? json['arrendatario_id']),
        nombre:
            (json['nombrecompleto'] ??
                    json['nombreCompleto'] ??
                    json['nombre_completo'] ??
                    json['nombre'] ??
                    'Anfitrión')
                .toString(),
        email: (json['email'] ?? json['correo'] ?? '').toString(),
        telefono: (json['telefono'] ?? json['celular'] ?? json['phone'] ?? '')
            .toString(),
      );
    }
    return const Arrendatario(
      id: 0,
      nombre: 'Anfitrión no disponible',
      email: '',
      telefono: '',
    );
  }
}

class Foto {
  const Foto({required this.id, required this.url});

  final int id;
  final String url;

  factory Foto.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return Foto(
        id: _asInt(json['id']),
        url:
            (json['url'] ??
                    json['foto'] ??
                    json['path'] ??
                    json['imagen'] ??
                    '')
                .toString(),
      );
    }
    return Foto(id: 0, url: json?.toString() ?? '');
  }
}

class Lugar {
  const Lugar({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.ciudad,
    required this.precioNoche,
    required this.costoLimpieza,
    required this.cantidadPersonas,
    required this.camas,
    required this.banos,
    required this.habitaciones,
    required this.tieneWifi,
    required this.tieneParqueo,
    required this.vehiculosParqueo,
    required this.arrendatario,
    required this.fotos,
    this.latitud,
    this.longitud,
  });

  final int id;
  final String nombre;
  final String descripcion;
  final String ciudad;
  final double precioNoche;
  final double costoLimpieza;
  final int cantidadPersonas;
  final int camas;
  final int banos;
  final int habitaciones;
  final bool tieneWifi;
  final bool tieneParqueo;
  final int vehiculosParqueo;
  final Arrendatario arrendatario;
  final List<Foto> fotos;
  final double? latitud;
  final double? longitud;

  String get primeraFoto => fotos.isNotEmpty ? fotos.first.url : '';

  factory Lugar.fromJson(dynamic json) {
    final map = json is Map<String, dynamic> ? json : <String, dynamic>{};
    final fotosJson =
        map['fotos'] ?? map['foto'] ?? map['imagenes'] ?? const [];
    return Lugar(
      id: _asInt(map['id']),
      nombre: (map['nombre'] ?? map['titulo'] ?? 'Lugar sin nombre').toString(),
      descripcion: (map['descripcion'] ?? '').toString(),
      ciudad: (map['ciudad'] ?? map['ubicacion'] ?? '').toString(),
      precioNoche: _asDouble(
        map['precioNoche'] ?? map['precio_noche'] ?? map['precio'],
      ),
      costoLimpieza: _asDouble(
        map['costoLimpieza'] ?? map['costo_limpieza'] ?? map['limpieza'] ?? 0,
      ),
      cantidadPersonas: _asInt(
        map['cantPersonas'] ??
            map['cantidadPersonas'] ??
            map['cantidad_personas'] ??
            map['personas'] ??
            map['capacidad'],
      ),
      camas: _asInt(
        map['cantCamas'] ??
            map['camas'] ??
            map['cantidadCamas'] ??
            map['cantidad_camas'],
      ),
      banos: _asInt(
        map['cantBanios'] ??
            map['cantBanos'] ??
            map['banos'] ??
            map['banios'] ??
            map['cantidadBanos'] ??
            map['cantidad_banos'],
      ),
      habitaciones: _asInt(
        map['cantHabitaciones'] ??
            map['habitaciones'] ??
            map['cantidadHabitaciones'] ??
            map['cantidad_habitaciones'],
      ),
      tieneWifi: _asBool(map['wifi'] ?? map['tieneWifi'] ?? map['tiene_wifi']),
      tieneParqueo: _asBool(
        map['parqueo'] ??
            map['tieneParqueo'] ??
            map['tiene_parqueo'] ??
            ((_asInt(map['cantVehiculosParqueo']) > 0) ? 1 : 0),
      ),
      vehiculosParqueo: _asInt(
        map['cantVehiculosParqueo'] ??
            map['vehiculosParqueo'] ??
            map['vehiculos_parqueo'] ??
            map['cantidadVehiculos'] ??
            map['cantidad_vehiculos'],
      ),
      arrendatario: Arrendatario.fromJson(
        map['arrendatario'] ?? map['anfitrion'],
      ),
      fotos: fotosJson is List
          ? fotosJson
                .map(Foto.fromJson)
                .where((foto) => foto.url.isNotEmpty)
                .toList()
          : const [],
      latitud: _nullableDouble(map['latitud'] ?? map['latitude'] ?? map['lat']),
      longitud: _nullableDouble(
        map['longitud'] ?? map['longitude'] ?? map['lng'] ?? map['lon'],
      ),
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse((value?.toString() ?? '').replaceAll(',', '.')) ?? 0;
}

double? _nullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().replaceAll(',', '.'));
}

bool _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value?.toString().toLowerCase().trim();
  return text == 'true' || text == '1' || text == 'si';
}
