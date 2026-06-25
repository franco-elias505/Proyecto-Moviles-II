export interface Reserva {
  id?: number;
  lugarId?: number;
  fotoLugar: string;
  noches: number;
  fechaLlegada: string;
  fechaSalida: string;
  nombreCliente: string;
  precioTotal: number;
  precioNoches?: number;
  precioLimpieza?: number;
  precioServicio?: number;
}
