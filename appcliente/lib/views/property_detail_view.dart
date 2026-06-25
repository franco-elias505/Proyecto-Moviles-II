import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/lugar.dart';
import '../models/search_filters.dart';
import '../repositories/lugar_repository.dart';
import 'confirm_booking_view.dart';

class PropertyDetailView extends StatefulWidget {
  const PropertyDetailView({
    super.key,
    required this.lugar,
    required this.filters,
  });

  final Lugar lugar;
  final SearchFilters filters;

  @override
  State<PropertyDetailView> createState() => _PropertyDetailViewState();
}

class _PropertyDetailViewState extends State<PropertyDetailView> {
  final _lugarRepository = LugarRepository();
  late Lugar _lugar;
  late String _selectedImage;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _lugar = widget.lugar;
    _selectedImage = _lugar.primeraFoto;
    _fetchFullDetails();
  }

  Future<void> _fetchFullDetails() async {
    setState(() => _loading = true);
    try {
      final fullLugar = await _lugarRepository.getLugar(_lugar.id);
      if (mounted) {
        setState(() {
          _lugar = fullLugar;
          if (_selectedImage.isEmpty) {
            _selectedImage = _lugar.primeraFoto;
          }
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lugar = _lugar;
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F8),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(bottom: 132),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _RoundButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const Text(
                        'Detalle',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B1C1C),
                        ),
                      ),
                      const Row(
                        children: [
                          _RoundButton(icon: Icons.share_outlined),
                          SizedBox(width: 8),
                          _RoundButton(icon: Icons.favorite_border),
                        ],
                      ),
                    ],
                  ),
                ),
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: _NetworkImage(url: _selectedImage),
                ),
                const SizedBox(height: 12),
                if (lugar.fotos.isNotEmpty)
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemBuilder: (context, index) {
                        final foto = lugar.fotos[index];
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedImage = foto.url),
                          child: _Thumb(
                            url: foto.url,
                            selected: foto.url == _selectedImage,
                          ),
                        );
                      },
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemCount: lugar.fotos.length,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lugar.nombre,
                        style: const TextStyle(
                          fontSize: 34,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1B1C1C),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        lugar.ciudad,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF5D5F5F),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(color: Color(0xFFE5E2E1)),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFFF0EDED),
                            child: Icon(
                              Icons.person_outline,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Anfitrión: ${lugar.arrendatario.nombre}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1B1C1C),
                                  ),
                                ),
                                if (lugar.arrendatario.email.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    lugar.arrendatario.email,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF5D5F5F),
                                    ),
                                  ),
                                ],
                                if (lugar.arrendatario.telefono.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'Teléfono: ${lugar.arrendatario.telefono}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF5D5F5F),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Divider(color: Color(0xFFE5E2E1)),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _SpecChip(
                            icon: Icons.groups_outlined,
                            label: '${lugar.cantidadPersonas} huéspedes',
                          ),
                          _SpecChip(
                            icon: Icons.bed_outlined,
                            label: '${lugar.habitaciones} habitaciones',
                          ),
                          _SpecChip(
                            icon: Icons.king_bed_outlined,
                            label: '${lugar.camas} camas',
                          ),
                          _SpecChip(
                            icon: Icons.bathtub_outlined,
                            label: '${lugar.banos} baños',
                          ),
                          if (lugar.costoLimpieza > 0)
                            _SpecChip(
                              icon: Icons.cleaning_services_outlined,
                              label:
                                  'Limpieza: Bs ${lugar.costoLimpieza.toStringAsFixed(0)}',
                            ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'Descripcion',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B1C1C),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        lugar.descripcion,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.55,
                          color: Color(0xFF5C3F41),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _AmenityRow(
                        icon: Icons.wifi,
                        title: lugar.tieneWifi ? 'Tiene Wi-fi' : 'Sin Wi-fi',
                        subtitle: lugar.tieneWifi
                            ? 'Disponible para los huespedes'
                            : 'No incluido',
                      ),
                      const SizedBox(height: 16),
                      _AmenityRow(
                        icon: Icons.directions_car_outlined,
                        title: lugar.tieneParqueo
                            ? 'Tiene parqueo'
                            : 'Sin parqueo',
                        subtitle: lugar.tieneParqueo
                            ? 'Espacio para ${lugar.vehiculosParqueo} vehiculos'
                            : 'No incluido',
                      ),
                      const SizedBox(height: 28),
                      _LocationSection(lugar: lugar),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE5E2E1))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Bs ${lugar.precioNoche.toStringAsFixed(2)} / noche',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1B1C1C),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.filters.noches} noches',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context).primaryColor,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ConfirmBookingView(
                                lugar: lugar,
                                filters: widget.filters,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF385C),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Reservar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_loading)
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: LinearProgressIndicator(minHeight: 2),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE5E2E1)),
        ),
        child: Icon(icon, color: Theme.of(context).primaryColor, size: 20),
      ),
    );
  }
}

class _NetworkImage extends StatelessWidget {
  const _NetworkImage({required this.url});

  final String url;

  String _sanitizeUrl(String path) {
    if (path.isEmpty) return '';
    var sanitized = path.trim();
    if (!sanitized.startsWith('http://') && !sanitized.startsWith('https://')) {
      if (sanitized.startsWith('/')) {
        sanitized = 'http://67.205.172.167$sanitized';
      } else {
        sanitized = 'http://$sanitized';
      }
    }
    return sanitized;
  }

  @override
  Widget build(BuildContext context) {
    final sanitizedUrl = _sanitizeUrl(url);
    final primaryColor = Theme.of(context).primaryColor;
    if (sanitizedUrl.isEmpty) {
      return Container(
        color: const Color(0xFFF0EDED),
        child: Icon(Icons.home_outlined, size: 54, color: primaryColor),
      );
    }
    return Image.network(
      sanitizedUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFFF0EDED),
        child: Icon(Icons.home_outlined, size: 54, color: primaryColor),
      ),
    );
  }
}

class _LocationSection extends StatelessWidget {
  const _LocationSection({required this.lugar});

  final Lugar lugar;

  @override
  Widget build(BuildContext context) {
    final latitud = lugar.latitud;
    final longitud = lugar.longitud;
    final hasCoordinates = latitud != null && longitud != null;
    final position = hasCoordinates ? LatLng(latitud, longitud) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ubicacion',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1B1C1C),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 190,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: hasCoordinates
                      ? GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: position!,
                            zoom: 14,
                          ),
                          markers: {
                            Marker(
                              markerId: MarkerId(lugar.id.toString()),
                              position: position,
                              infoWindow: InfoWindow(
                                title: lugar.nombre,
                                snippet: lugar.ciudad,
                              ),
                            ),
                          },
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          mapToolbarEnabled: false,
                          scrollGesturesEnabled: false,
                          rotateGesturesEnabled: false,
                          tiltGesturesEnabled: false,
                        )
                      : Container(
                          color: const Color(0xFFE8E3E1),
                          child: const Center(
                            child: Text(
                              'Coordenadas no disponibles',
                              style: TextStyle(color: Color(0xFF5D5F5F)),
                            ),
                          ),
                        ),
                ),
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 16,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.location_on_outlined,
              color: Theme.of(context).primaryColor,
              size: 24,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hasCoordinates
                    ? '${lugar.ciudad} - ${latitud.toStringAsFixed(4)}, ${longitud.toStringAsFixed(4)}'
                    : lugar.ciudad.isEmpty
                    ? 'Ciudad no disponible'
                    : lugar.ciudad,
                style: const TextStyle(fontSize: 15, color: Color(0xFF5D5F5F)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.url, this.selected = false});

  final String url;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected
              ? Theme.of(context).primaryColor
              : const Color(0xFFE5E2E1),
          width: selected ? 2 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: _NetworkImage(url: url),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E2E1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Theme.of(context).primaryColor, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1B1C1C),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmenityRow extends StatelessWidget {
  const _AmenityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF5C3F41), size: 26),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1B1C1C),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: Color(0xFF5D5F5F)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
