import '../models/reserva.dart';
import '../services/reserva_service.dart';

class ReservaRepository {
  ReservaRepository([ReservaService? service])
    : _service = service ?? ReservaService();

  final ReservaService _service;

  Future<List<Reserva>> reservasPorCliente(int clienteId) {
    return _service.reservasPorCliente(clienteId);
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
  }) {
    return _service.crearReserva(
      clienteId: clienteId,
      lugarId: lugarId,
      fechaInicio: fechaInicio,
      fechaFin: fechaFin,
      precioTotal: precioTotal,
      precioLimpieza: precioLimpieza,
      precioNoches: precioNoches,
      precioServicio: precioServicio,
    );
  }
}
