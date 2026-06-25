import { Injectable, inject, signal } from '@angular/core';
import { finalize } from 'rxjs';
import { Lugar } from '../models/lugar.model';
import { Reserva } from '../models/reserva.model';
import { LugaresRepository } from '../repositories/lugares.repository';
import { ReservasRepository } from '../repositories/reservas.repository';

@Injectable({ providedIn: 'root' })
export class ReservasViewModel {
  private readonly lugaresRepository = inject(LugaresRepository);
  private readonly reservasRepository = inject(ReservasRepository);

  readonly lugar = signal<Lugar | null>(null);
  readonly reservas = signal<Reserva[]>([]);
  readonly loading = signal(false);
  readonly error = signal('');

  cargar(lugarId: number): void {
    this.loading.set(true);
    this.error.set('');
    this.lugaresRepository.obtener(lugarId).subscribe({
      next: (lugar) => {
        this.lugar.set(lugar);
        this.reservasRepository
          .porLugar(lugar)
          .pipe(finalize(() => this.loading.set(false)))
          .subscribe({
            next: (reservas) => this.reservas.set(reservas),
            error: () => this.error.set('No se pudieron cargar las reservas.'),
          });
      },
      error: () => {
        this.loading.set(false);
        this.error.set('No se pudo cargar el lugar.');
      },
    });
  }
}
