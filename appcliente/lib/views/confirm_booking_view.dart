import 'package:flutter/material.dart';

import '../models/lugar.dart';
import '../models/search_filters.dart';
import '../repositories/reserva_repository.dart';
import '../services/session_service.dart';

class ConfirmBookingView extends StatefulWidget {
  const ConfirmBookingView({
    super.key,
    required this.lugar,
    required this.filters,
  });

  final Lugar lugar;
  final SearchFilters filters;

  @override
  State<ConfirmBookingView> createState() => _ConfirmBookingViewState();
}

class _ConfirmBookingViewState extends State<ConfirmBookingView> {
  final _repository = ReservaRepository();
  bool _saving = false;

  double get _subtotal => widget.lugar.precioNoche * widget.filters.noches;
  double get _cleaning => widget.lugar.costoLimpieza;
  double get _serviceFee => _subtotal * 0.12;
  double get _total => _subtotal + _cleaning + _serviceFee;

  @override
  Widget build(BuildContext context) {
    final llegada = widget.filters.fechaLlegada ?? DateTime.now();
    final salida =
        widget.filters.fechaSalida ?? llegada.add(const Duration(days: 1));

    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F8),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              children: [
                Row(
                  children: [
                    _RoundButton(
                      icon: Icons.chevron_left,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Confirmar reserva',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B1C1C),
                        ),
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
                const SizedBox(height: 28),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        width: 128,
                        height: 128,
                        child: _NetworkImage(url: widget.lugar.primeraFoto),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.lugar.ciudad,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF5D5F5F),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.lugar.nombre,
                            style: const TextStyle(
                              fontSize: 17,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1B1C1C),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${widget.lugar.cantidadPersonas} huespedes',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF5D5F5F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(color: Color(0xFFE5E2E1)),
                const SizedBox(height: 24),
                const Text(
                  'Tu viaje',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1B1C1C),
                  ),
                ),
                const SizedBox(height: 22),
                _KeyValueRow(
                  label: 'Fechas',
                  value: '${_dateText(llegada)} - ${_dateText(salida)}',
                ),
                const SizedBox(height: 20),
                _KeyValueRow(
                  label: 'Huespedes',
                  value: '${widget.filters.huespedes} huespedes',
                ),
                const SizedBox(height: 24),
                const Divider(color: Color(0xFFE5E2E1)),
                const SizedBox(height: 24),
                const Text(
                  'Informacion del precio',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1B1C1C),
                  ),
                ),
                const SizedBox(height: 18),
                _PriceRow(
                  label:
                      'Bs ${widget.lugar.precioNoche.toStringAsFixed(2)} x ${widget.filters.noches} noches',
                  value: _money(_subtotal),
                ),
                const SizedBox(height: 10),
                _PriceRow(
                  label: 'Gastos de limpieza',
                  value: _money(_cleaning),
                  underline: true,
                ),
                const SizedBox(height: 10),
                _PriceRow(
                  label: 'Cobro por servicio',
                  value: _money(_serviceFee),
                  underline: true,
                ),
                const SizedBox(height: 20),
                const Divider(color: Color(0xFFE5E2E1)),
                const SizedBox(height: 18),
                _PriceRow(
                  label: 'Total (BOB)',
                  value: _money(_total),
                  bold: true,
                ),
                const SizedBox(height: 20),
                const Divider(color: Color(0xFFE5E2E1)),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F3F2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE5E2E1)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.shield_outlined, color: Color(0xFF5D5F5F)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tu reserva se enviara a la API y quedara asociada a tu usuario cliente.',
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            color: Color(0xFF5D5F5F),
                          ),
                        ),
                      ),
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE5E2E1))),
                ),
                child: SizedBox(
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _saving ? null : () => _confirm(llegada, salida),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Confirmar reserva',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirm(DateTime llegada, DateTime salida) async {
    setState(() => _saving = true);
    try {
      await _repository.crearReserva(
        clienteId: SessionService.clienteId,
        lugarId: widget.lugar.id,
        fechaInicio: llegada,
        fechaFin: salida,
        precioTotal: _total,
        precioLimpieza: _cleaning,
        precioNoches: _subtotal,
        precioServicio: _serviceFee,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reserva confirmada')));
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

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
        child: Icon(Icons.home_outlined, color: primaryColor),
      );
    }
    return Image.network(
      sanitizedUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFFF0EDED),
        child: Icon(Icons.home_outlined, color: primaryColor),
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1B1C1C),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 15, color: Color(0xFF5D5F5F)),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.underline = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontSize: bold ? 18 : 15,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: bold ? const Color(0xFF1B1C1C) : const Color(0xFF5D5F5F),
      decoration: underline ? TextDecoration.underline : TextDecoration.none,
    );
    final valueStyle = TextStyle(
      fontSize: bold ? 18 : 15,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: const Color(0xFF1B1C1C),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(label, style: labelStyle)),
        const SizedBox(width: 12),
        Text(value, style: valueStyle),
      ],
    );
  }
}

String _money(double value) => 'Bs ${value.toStringAsFixed(2)}';

String _dateText(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
