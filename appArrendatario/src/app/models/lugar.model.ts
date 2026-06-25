export interface Lugar {
  id?: number;
  arrendatarioId?: number;
  nombre: string;
  descripcion: string;
  cantidadPersonas: number;
  cantidadCamas: number;
  cantidadBanos: number;
  cantidadHabitaciones: number;
  tieneWifi: boolean;
  parqueoVehiculos: number;
  precioPorNoche: number;
  costoLimpieza: number;
  ciudad: string;
  latitud?: number;
  longitud?: number;
  fotos: string[];
}

export const emptyLugar: Lugar = {
  nombre: '',
  descripcion: '',
  cantidadPersonas: 1,
  cantidadCamas: 1,
  cantidadBanos: 1,
  cantidadHabitaciones: 1,
  tieneWifi: false,
  parqueoVehiculos: 0,
  precioPorNoche: 0,
  costoLimpieza: 0,
  ciudad: '',
  fotos: [],
};
