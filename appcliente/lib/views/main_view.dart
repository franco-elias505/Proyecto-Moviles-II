import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/lugar.dart';
import '../models/reserva.dart';
import '../models/search_filters.dart';
import '../repositories/lugar_repository.dart';
import '../repositories/reserva_repository.dart';
import '../services/session_service.dart';
import 'property_detail_view.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  final _lugarRepository = LugarRepository();
  final _reservaRepository = ReservaRepository();
  final _ciudadController = TextEditingController();
  final _huespedesController = TextEditingController(text: '1');

  DateTime? _fechaLlegada;
  DateTime? _fechaSalida;
  List<Lugar> _lugares = const [];
  bool _loading = false;
  bool _mapMode = false;
  String? _message;

  @override
  void dispose() {
    _ciudadController.dispose();
    _huespedesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F8),
      body: _mapMode
          ? _MapView(
              lugares: _lugares,
              onShowList: () => setState(() => _mapMode = false),
              onOpen: _openDetails,
            )
          : _ListView(
              ciudadController: _ciudadController,
              huespedesController: _huespedesController,
              fechaLlegada: _fechaLlegada,
              fechaSalida: _fechaSalida,
              lugares: _lugares,
              loading: _loading,
              message: _message,
              onPickLlegada: () => _pickDate(isLlegada: true),
              onPickSalida: () => _pickDate(isLlegada: false),
              onSearch: () => _search(advanced: false),
              onAdvanced: _openAdvancedSearch,
              onReservations: _openReservations,
              onMap: () => setState(() => _mapMode = true),
              onOpen: _openDetails,
            ),
    );
  }

  SearchFilters _filters({
    String? nombre,
    String? descripcion,
    double? precioMin,
    double? precioMax,
    int? camas,
    int? banos,
    int? habitaciones,
    bool? wifi,
    bool? parqueo,
    int? vehiculosParqueo,
  }) {
    return SearchFilters(
      ciudad: _ciudadController.text.trim(),
      fechaLlegada: _fechaLlegada,
      fechaSalida: _fechaSalida,
      huespedes: int.tryParse(_huespedesController.text.trim()) ?? 1,
      nombre: nombre,
      descripcion: descripcion,
      precioMin: precioMin,
      precioMax: precioMax,
      camas: camas,
      banos: banos,
      habitaciones: habitaciones,
      wifi: wifi,
      parqueo: parqueo,
      vehiculosParqueo: vehiculosParqueo,
    );
  }

  Future<void> _search({required bool advanced, SearchFilters? filters}) async {
    setState(() {
      _loading = true;
      _message = null;
      _mapMode = false;
    });

    try {
      final result = advanced
          ? await _lugarRepository.advancedSearch(filters ?? _filters())
          : await _lugarRepository.search(_filters());
      if (!mounted) return;
      setState(() {
        _lugares = result;
        _message = result.isEmpty
            ? 'No se encontraron lugares con esos datos.'
            : null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _message = error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickDate({required bool isLlegada}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      initialDate: isLlegada
          ? (_fechaLlegada ?? now)
          : (_fechaSalida ?? _fechaLlegada ?? now),
    );
    if (picked == null) return;
    setState(() {
      if (isLlegada) {
        _fechaLlegada = picked;
        if (_fechaSalida != null && !_fechaSalida!.isAfter(picked)) {
          _fechaSalida = picked.add(const Duration(days: 1));
        }
      } else {
        _fechaSalida = picked;
      }
    });
  }

  Future<void> _openAdvancedSearch() async {
    final filters = await showModalBottomSheet<SearchFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => _AdvancedSearchSheet(baseFilters: _filters()),
    );
    if (filters != null) {
      await _search(advanced: true, filters: filters);
    }
  }

  Future<void> _openReservations() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ReservationsView(repository: _reservaRepository),
      ),
    );
  }

  Future<void> _openDetails(Lugar lugar) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PropertyDetailView(lugar: lugar, filters: _filters()),
      ),
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({
    required this.ciudadController,
    required this.huespedesController,
    required this.fechaLlegada,
    required this.fechaSalida,
    required this.lugares,
    required this.loading,
    required this.onPickLlegada,
    required this.onPickSalida,
    required this.onSearch,
    required this.onAdvanced,
    required this.onReservations,
    required this.onMap,
    required this.onOpen,
    this.message,
  });

  final TextEditingController ciudadController;
  final TextEditingController huespedesController;
  final DateTime? fechaLlegada;
  final DateTime? fechaSalida;
  final List<Lugar> lugares;
  final bool loading;
  final String? message;
  final VoidCallback onPickLlegada;
  final VoidCallback onPickSalida;
  final VoidCallback onSearch;
  final VoidCallback onAdvanced;
  final VoidCallback onReservations;
  final VoidCallback onMap;
  final ValueChanged<Lugar> onOpen;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Explora lugares',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B1C1C),
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: onReservations,
                    icon: const Icon(Icons.luggage_outlined),
                    tooltip: 'Ver reservas',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _BookingPanel(
                ciudadController: ciudadController,
                huespedesController: huespedesController,
                fechaLlegada: fechaLlegada,
                fechaSalida: fechaSalida,
                onPickLlegada: onPickLlegada,
                onPickSalida: onPickSalida,
                onSearch: onSearch,
                onAdvanced: onAdvanced,
              ),
              const SizedBox(height: 24),
              if (loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
              if (!loading && message != null) _EmptyMessage(message: message!),
              if (!loading && lugares.isNotEmpty) ...[
                Text(
                  '${lugares.length} lugares encontrados',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                for (final lugar in lugares) ...[
                  _PropertyCard(lugar: lugar, onTap: () => onOpen(lugar)),
                  const SizedBox(height: 22),
                ],
              ],
            ],
          ),
          if (lugares.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Center(
                child: FilledButton.icon(
                  onPressed: onMap,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1B1C1C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text(
                    'Vista de mapa',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookingPanel extends StatelessWidget {
  const _BookingPanel({
    required this.ciudadController,
    required this.huespedesController,
    required this.fechaLlegada,
    required this.fechaSalida,
    required this.onPickLlegada,
    required this.onPickSalida,
    required this.onSearch,
    required this.onAdvanced,
  });

  final TextEditingController ciudadController;
  final TextEditingController huespedesController;
  final DateTime? fechaLlegada;
  final DateTime? fechaSalida;
  final VoidCallback onPickLlegada;
  final VoidCallback onPickSalida;
  final VoidCallback onSearch;
  final VoidCallback onAdvanced;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5E2E1)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: ciudadController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.location_on_outlined),
              labelText: 'Ciudad',
              hintText: 'Santa Cruz, La Paz...',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DateButton(
                  label: 'Llegada',
                  value: _formatDate(fechaLlegada),
                  onTap: onPickLlegada,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateButton(
                  label: 'Salida',
                  value: _formatDate(fechaSalida),
                  onTap: onPickSalida,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: huespedesController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.people_outline),
              labelText: 'Huespedes',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: onAdvanced,
                    icon: const Icon(Icons.tune),
                    label: const Text('Busqueda avanzada'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: onSearch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({required this.lugar, required this.onTap});

  final Lugar lugar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1.3,
              child: _NetworkImage(url: lugar.primeraFoto),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  lugar.nombre,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF222222),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, size: 16, color: Color(0xFFFFB100)),
                  const SizedBox(width: 4),
                  Text(
                    '4.8',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${lugar.ciudad} • ${lugar.cantidadPersonas} huéspedes',
            style: const TextStyle(fontSize: 14, color: Color(0xFF717171)),
          ),
          const SizedBox(height: 2),
          Text(
            lugar.descripcion,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: Color(0xFF717171)),
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 15, color: Color(0xFF222222)),
              children: [
                TextSpan(
                  text: 'Bs ${lugar.precioNoche.toStringAsFixed(0)} ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: 'noche'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapView extends StatelessWidget {
  const _MapView({
    required this.lugares,
    required this.onShowList,
    required this.onOpen,
  });

  final List<Lugar> lugares;
  final VoidCallback onShowList;
  final ValueChanged<Lugar> onOpen;

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>{};
    for (var i = 0; i < lugares.length; i++) {
      final lugar = lugares[i];
      final position = LatLng(
        lugar.latitud ?? (-17.7833 + i * 0.01),
        lugar.longitud ?? (-63.1821 + i * 0.01),
      );
      markers.add(
        Marker(
          markerId: MarkerId(lugar.id.toString()),
          position: position,
          infoWindow: InfoWindow(
            title: lugar.nombre,
            snippet: 'Bs ${lugar.precioNoche.toStringAsFixed(0)} noche',
            onTap: () => onOpen(lugar),
          ),
        ),
      );
    }

    final initial = markers.isNotEmpty
        ? markers.first.position
        : const LatLng(-17.7833, -63.1821);
    return SafeArea(
      child: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: initial, zoom: 12),
            markers: markers,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 28,
            child: Center(
              child: FilledButton.icon(
                onPressed: onShowList,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1B1C1C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                ),
                icon: const Icon(Icons.format_list_bulleted),
                label: const Text(
                  'Vista de lista',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdvancedSearchSheet extends StatefulWidget {
  const _AdvancedSearchSheet({required this.baseFilters});

  final SearchFilters baseFilters;

  @override
  State<_AdvancedSearchSheet> createState() => _AdvancedSearchSheetState();
}

class _AdvancedSearchSheetState extends State<_AdvancedSearchSheet> {
  final _nombre = TextEditingController();
  final _descripcion = TextEditingController();
  final _precioMin = TextEditingController();
  final _precioMax = TextEditingController();
  final _camas = TextEditingController();
  final _banos = TextEditingController();
  final _habitaciones = TextEditingController();
  final _vehiculos = TextEditingController();
  bool? _wifi;
  bool? _parqueo;

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _precioMin.dispose();
    _precioMax.dispose();
    _camas.dispose();
    _banos.dispose();
    _habitaciones.dispose();
    _vehiculos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Busqueda avanzada',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _sheetField(_nombre, 'Nombre'),
            _sheetField(_descripcion, 'Descripcion'),
            Row(
              children: [
                Expanded(
                  child: _sheetField(_precioMin, 'Precio min', number: true),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _sheetField(_precioMax, 'Precio max', number: true),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(child: _sheetField(_camas, 'Camas', number: true)),
                const SizedBox(width: 12),
                Expanded(child: _sheetField(_banos, 'Banos', number: true)),
              ],
            ),
            _sheetField(_habitaciones, 'Habitaciones', number: true),
            SwitchListTile(
              value: _wifi ?? false,
              onChanged: (value) => setState(() => _wifi = value),
              title: const Text('Wi-fi'),
            ),
            SwitchListTile(
              value: _parqueo ?? false,
              onChanged: (value) => setState(() => _parqueo = value),
              title: const Text('Parqueo'),
            ),
            if (_parqueo == true)
              _sheetField(_vehiculos, 'Vehiculos de parqueo', number: true),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    SearchFilters(
                      ciudad: widget.baseFilters.ciudad,
                      fechaLlegada: widget.baseFilters.fechaLlegada,
                      fechaSalida: widget.baseFilters.fechaSalida,
                      huespedes: widget.baseFilters.huespedes,
                      nombre: _nombre.text.trim(),
                      descripcion: _descripcion.text.trim(),
                      precioMin: double.tryParse(_precioMin.text.trim()),
                      precioMax: double.tryParse(_precioMax.text.trim()),
                      camas: int.tryParse(_camas.text.trim()),
                      banos: int.tryParse(_banos.text.trim()),
                      habitaciones: int.tryParse(_habitaciones.text.trim()),
                      wifi: _wifi,
                      parqueo: _parqueo,
                      vehiculosParqueo: int.tryParse(_vehiculos.text.trim()),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Aplicar filtros'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheetField(
    TextEditingController controller,
    String label, {
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

class _ReservationsView extends StatelessWidget {
  const _ReservationsView({required this.repository});

  final ReservaRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F8),
      appBar: AppBar(
        title: const Text('Mis reservas'),
        backgroundColor: const Color(0xFFFCF9F8),
      ),
      body: FutureBuilder<List<Reserva>>(
        future: repository.reservasPorCliente(SessionService.clienteId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _EmptyMessage(
              message: snapshot.error.toString().replaceFirst(
                'Exception: ',
                '',
              ),
            );
          }
          final reservas = snapshot.data ?? const [];
          if (reservas.isEmpty) {
            return const _EmptyMessage(message: 'Todavia no tienes reservas.');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemBuilder: (context, index) =>
                _ReservationCard(reserva: reservas[index]),
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemCount: reservas.length,
          );
        },
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({required this.reserva});

  final Reserva reserva;

  @override
  Widget build(BuildContext context) {
    final hasLugar = reserva.lugar.isNotEmpty;
    final lugar = hasLugar ? reserva.lugar.first : null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E2E1)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 82,
              height: 82,
              child: _NetworkImage(url: lugar?.primeraFoto ?? ''),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lugar?.nombre ?? 'Lugar no disponible',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${reserva.fechaInicio} - ${reserva.fechaFin}',
                  style: const TextStyle(color: Color(0xFF5D5F5F)),
                ),
                const SizedBox(height: 6),
                Text(
                  'Total Bs ${reserva.precioTotal}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: Color(0xFF5D5F5F)),
        ),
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
        child: Icon(Icons.home_outlined, size: 38, color: primaryColor),
      );
    }
    return Image.network(
      sanitizedUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFFF0EDED),
        child: Icon(Icons.home_outlined, size: 38, color: primaryColor),
      ),
    );
  }
}

String _formatDate(DateTime? value) {
  if (value == null) return 'Seleccionar';
  return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
}
