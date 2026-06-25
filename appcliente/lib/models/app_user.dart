class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
  });

  final int id;
  final String email;
  final String fullName;
  final String? phone;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final data = _unwrap(json);
    return AppUser(
      id: _asInt(
        data['id'] ??
            data['cliente_id'] ??
            data['id_cliente'] ??
            data['idCliente'],
      ),
      email: (data['email'] ?? data['correo'] ?? '').toString(),
      fullName:
          (data['nombrecompleto'] ??
                  data['nombreCompleto'] ??
                  data['nombre_completo'] ??
                  data['nombre'] ??
                  '')
              .toString(),
      phone: (data['telefono'] ?? data['phone'])?.toString(),
    );
  }

  static Map<String, dynamic> _unwrap(Map<String, dynamic> json) {
    for (final key in const ['cliente', 'user', 'usuario', 'data']) {
      final value = json[key];
      if (value is Map<String, dynamic>) {
        return value;
      }
    }
    return json;
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 1;
  }
}
