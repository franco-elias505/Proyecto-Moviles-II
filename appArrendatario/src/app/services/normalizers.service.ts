import { Injectable } from '@angular/core';
import { Arrendatario, AuthSession } from '../models/arrendatario.model';
import { Lugar } from '../models/lugar.model';
import { Reserva } from '../models/reserva.model';
import { environment } from '../../environments/environment';

type ApiRecord = Record<string, any>;

@Injectable({ providedIn: 'root' })
export class NormalizersService {
  auth(raw: ApiRecord, email: string, nombreCompleto = '', telefono = ''): AuthSession {
    const source = this.pick(raw, 'arrendatario', 'usuario', 'user') ?? raw ?? {};
    const arrendatario: Arrendatario = {
      id: Number(this.pick(source, 'id', 'arrendatarioId', 'idArrendatario') ?? raw['id'] ?? 1),
      email: String(this.pick(source, 'email') ?? email),
      nombreCompleto: String(this.pick(source, 'nombreCompleto', 'nombrecompleto', 'nombre', 'fullName') ?? nombreCompleto),
      telefono: String(this.pick(source, 'telefono', 'phone') ?? telefono),
    };

    return {
      token: this.pick(raw, 'token', 'accessToken') as string | undefined,
      arrendatario,
    };
  }

  lugares(raw: unknown): Lugar[] {
    const record = raw as ApiRecord;
    const list = Array.isArray(raw) ? raw : this.pick(record, 'data', 'lugares') ?? [];
    return Array.isArray(list) ? list.map((item) => this.lugar(item)) : [];
  }

  lugar(raw: ApiRecord): Lugar {
    const source = (this.pick(raw, 'data', 'lugar') as ApiRecord | undefined) ?? raw;
    const fotos = this.pick(source, 'fotos', 'imagenes', 'photos', 'fotoUrls') ?? [];
    const firstPhoto = this.pick(source, 'foto', 'fotoPrincipal', 'imagen', 'imageUrl');
    const normalizedPhotos = Array.isArray(fotos)
      ? fotos.map((foto) => this.photoUrl(foto)).filter((foto): foto is string => Boolean(foto))
      : [];

    return {
      id: this.numberOrUndefined(this.pick(source, 'id', 'lugarId')),
      arrendatarioId: this.numberOrUndefined(this.pick(source, 'arrendatarioId', 'idArrendatario', 'arrendatario_id')),
      nombre: String(this.pick(source, 'nombre', 'name') ?? ''),
      descripcion: String(this.pick(source, 'descripcion', 'description') ?? ''),
      cantidadPersonas: Number(this.pick(source, 'cantidadPersonas', 'cantPersonas', 'personas', 'capacidad') ?? 1),
      cantidadCamas: Number(this.pick(source, 'cantidadCamas', 'cantCamas', 'camas', 'beds') ?? 1),
      cantidadBanos: Number(this.pick(source, 'cantidadBanos', 'cantBanios', 'cantBanos', 'banos', 'bathrooms') ?? 1),
      cantidadHabitaciones: Number(this.pick(source, 'cantidadHabitaciones', 'cantHabitaciones', 'habitaciones', 'rooms') ?? 1),
      tieneWifi: this.booleanValue(this.pick(source, 'tieneWifi', 'wifi', 'wiFi')),
      parqueoVehiculos: Number(this.pick(source, 'parqueoVehiculos', 'cantVehiculosParqueo', 'parqueo', 'parking') ?? 0),
      precioPorNoche: Number(this.pick(source, 'precioPorNoche', 'precioNoche', 'precio', 'price') ?? 0),
      costoLimpieza: Number(this.pick(source, 'costoLimpieza', 'limpieza', 'cleaningFee') ?? 0),
      ciudad: String(this.pick(source, 'ciudad', 'city') ?? ''),
      latitud: this.numberOrUndefined(this.pick(source, 'latitud', 'lat', 'latitude')),
      longitud: this.numberOrUndefined(this.pick(source, 'longitud', 'lng', 'longitude')),
      fotos: normalizedPhotos.length > 0 ? normalizedPhotos : this.photoUrl(firstPhoto) ? [this.photoUrl(firstPhoto)!] : [],
    };
  }

  reservas(raw: unknown, lugar: Lugar): Reserva[] {
    const record = raw as ApiRecord;
    const list = Array.isArray(raw) ? raw : this.pick(record, 'data', 'reservas') ?? [];
    return Array.isArray(list) ? list.map((item) => this.reserva(item, lugar)) : [];
  }

  reserva(raw: ApiRecord, lugar: Lugar): Reserva {
    const cliente = this.pick(raw, 'cliente') as ApiRecord | undefined;
    const foto = this.photoUrl(this.pick(raw, 'fotoLugar', 'foto', 'imagen', 'urlFoto')) ?? lugar.fotos[0] ?? '';

    const fechaLlegada = String(this.pick(raw, 'fechaLlegada', 'fechaInicio', 'checkIn') ?? '');
    const fechaSalida = String(this.pick(raw, 'fechaSalida', 'fechaFin', 'checkOut') ?? '');
    let noches = Number(this.pick(raw, 'noches', 'cantidadNoches', 'nights') ?? 0);

    if (noches === 0 && fechaLlegada && fechaSalida) {
      const start = new Date(fechaLlegada);
      const end = new Date(fechaSalida);
      if (!isNaN(start.getTime()) && !isNaN(end.getTime())) {
        noches = Math.round((end.getTime() - start.getTime()) / 86400000);
      }
    }

    return {
      id: this.numberOrUndefined(this.pick(raw, 'id', 'reservaId')),
      lugarId: this.numberOrUndefined(this.pick(raw, 'lugarId') ?? lugar.id),
      fotoLugar: foto,
      noches,
      fechaLlegada,
      fechaSalida,
      nombreCliente: String(this.pick(raw, 'nombreCliente', 'clienteNombre', 'guestName') ?? cliente?.['nombrecompleto'] ?? cliente?.['nombre'] ?? ''),
      precioTotal: Number(this.pick(raw, 'precioTotal', 'total', 'totalPrice') ?? 0),
      precioNoches: this.numberOrUndefined(this.pick(raw, 'precioNoches')),
      precioLimpieza: this.numberOrUndefined(this.pick(raw, 'precioLimpieza')),
      precioServicio: this.numberOrUndefined(this.pick(raw, 'precioServicio')),
    };
  }

  private pick(record: ApiRecord | undefined, ...keys: string[]): unknown {
    return keys.map((key) => record?.[key]).find((value) => value !== undefined && value !== null);
  }

  private numberOrUndefined(value: unknown): number | undefined {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed : undefined;
  }

  private booleanValue(value: unknown): boolean {
    return value === true || value === 1 || value === '1';
  }

  private photoUrl(value: unknown): string | undefined {
    if (!value) {
      return undefined;
    }

    const raw =
      typeof value === 'string'
        ? value.trim()
        : String(
            this.pick(value as ApiRecord, 'url', 'foto', 'imagen', 'ruta', 'path', 'src', 'imageUrl', 'fotoUrl') ?? '',
          ).trim();

    if (!raw || raw === '[object Object]') {
      return undefined;
    }

    if (raw.startsWith('data:') || raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }

    if (raw.startsWith('//')) {
      return `http:${raw}`;
    }

    if (/^(?:\d{1,3}\.){3}\d{1,3}(?::\d+)?\//.test(raw) || /^[a-z0-9.-]+\.[a-z]{2,}(?::\d+)?\//i.test(raw)) {
      return `http://${raw}`;
    }

    const baseUrl = environment.apiUrl.trim().replace(/\/+$/, '');
    const path = raw.startsWith('/') ? raw : `/${raw}`;
    return `${baseUrl}${path}`;
  }
}
