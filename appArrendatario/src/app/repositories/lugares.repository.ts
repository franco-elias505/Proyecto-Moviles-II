import { Injectable, inject } from '@angular/core';
import { catchError, map, Observable, of } from 'rxjs';
import { Lugar } from '../models/lugar.model';
import { ApiService } from '../services/api.service';
import { NormalizersService } from '../services/normalizers.service';

@Injectable({ providedIn: 'root' })
export class LugaresRepository {
  private readonly api = inject(ApiService);
  private readonly normalizers = inject(NormalizersService);

  porArrendatario(arrendatarioId: number): Observable<Lugar[]> {
    return this.api
      .get<unknown>(`/api/lugares/arrendatario/${arrendatarioId}`)
      .pipe(
        map((raw) => this.normalizers.lugares(raw)),
        catchError(() => of([]))
      );
  }

  obtener(id: number): Observable<Lugar> {
    return this.api.get<Record<string, unknown>>(`/api/lugares/${id}`).pipe(map((raw) => this.normalizers.lugar(raw)));
  }

  guardar(lugar: Lugar): Observable<Lugar> {
    return this.api.post<Record<string, unknown>>('/api/lugares', this.toApi(lugar)).pipe(map((raw) => this.normalizers.lugar(raw)));
  }

  actualizar(lugar: Lugar): Observable<Lugar> {
    const path = lugar.id ? `/api/lugares/${lugar.id}` : '/api/lugares';
    return this.api.put<Record<string, unknown>>(path, this.toApi(lugar)).pipe(map((raw) => this.normalizers.lugar(raw)));
  }

  subirFoto(lugarId: number, foto: File): Observable<unknown> {
    const body = new FormData();
    body.append('foto', foto, foto.name);
    return this.api.postForm<unknown>(`/api/lugares/${lugarId}/foto`, body);
  }

  private toApi(lugar: Lugar): Record<string, unknown> {
    const body: Record<string, unknown> = {
      arrendatario_id: lugar.arrendatarioId,
      nombre: lugar.nombre,
      descripcion: lugar.descripcion,
      cantPersonas: lugar.cantidadPersonas,
      cantCamas: lugar.cantidadCamas,
      cantBanios: lugar.cantidadBanos,
      cantHabitaciones: lugar.cantidadHabitaciones,
      tieneWifi: lugar.tieneWifi ? 1 : 0,
      cantVehiculosParqueo: lugar.parqueoVehiculos,
      precioNoche: Number(lugar.precioPorNoche).toFixed(2),
      costoLimpieza: Number(lugar.costoLimpieza).toFixed(2),
      ciudad: lugar.ciudad,
      latitud: String(lugar.latitud ?? ''),
      longitud: String(lugar.longitud ?? ''),

    };

    if (lugar.id) {
      body['id'] = lugar.id;
    }

    return body;
  }
}
