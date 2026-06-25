import { Injectable, inject } from '@angular/core';
import { catchError, map, Observable, of } from 'rxjs';
import { Lugar } from '../models/lugar.model';
import { Reserva } from '../models/reserva.model';
import { ApiService } from '../services/api.service';
import { NormalizersService } from '../services/normalizers.service';

@Injectable({ providedIn: 'root' })
export class ReservasRepository {
  private readonly api = inject(ApiService);
  private readonly normalizers = inject(NormalizersService);

  porLugar(lugar: Lugar): Observable<Reserva[]> {
    return this.api.get<unknown>(`/api/reservas/lugar/${lugar.id}`).pipe(
      map((raw) => this.normalizers.reservas(raw, lugar)),
      catchError(() => of([])),
    );
  }
}
