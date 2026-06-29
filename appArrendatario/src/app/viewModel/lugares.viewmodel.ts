import { Injectable, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { concatMap, finalize, forkJoin, of, switchMap } from 'rxjs';
import { emptyLugar, Lugar } from '../models/lugar.model';
import { LugaresRepository } from '../repositories/lugares.repository';
import { SessionService } from '../services/session.service';

@Injectable({ providedIn: 'root' })
export class LugaresViewModel {
  private readonly lugaresRepository = inject(LugaresRepository);
  private readonly session = inject(SessionService);
  private readonly router = inject(Router);

  readonly lugares = signal<Lugar[]>([]);
  readonly lugarActual = signal<Lugar>({ ...emptyLugar });
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly error = signal('');

  cargarMisLugares(): void {
    const arrendatario = this.session.arrendatario();
    if (!arrendatario) {
      void this.router.navigateByUrl('/login');
      return;
    }

    this.loading.set(true);
    this.error.set('');
    this.lugaresRepository
      .porArrendatario(arrendatario.id)
      .pipe(finalize(() => this.loading.set(false)))
      .subscribe({
        next: (lugares) => this.lugares.set(lugares),
        error: () => this.error.set('No se pudieron cargar tus lugares.'),
      });
  }

  nuevo(): void {
    const arrendatarioId = this.session.arrendatario()?.id;
    this.lugarActual.set({ ...emptyLugar, arrendatarioId });
  }

  cargarLugar(id: number): void {
    this.loading.set(true);
    this.error.set('');
    this.lugaresRepository
      .obtener(id)
      .pipe(finalize(() => this.loading.set(false)))
      .subscribe({
        next: (lugar) => this.lugarActual.set(lugar),
        error: () => this.error.set('No se pudo cargar el lugar.'),
      });
  }

  guardar(lugar: Lugar, fotosPendientes: File[] = []): void {
    const arrendatarioId = this.session.arrendatario()?.id;
    const payload = { ...lugar, arrendatarioId: lugar.arrendatarioId ?? arrendatarioId };
    const request = payload.id ? this.lugaresRepository.actualizar(payload) : this.lugaresRepository.guardar(payload);

    this.saving.set(true);
    this.error.set('');
    request
      .pipe(
        concatMap((lugarGuardado) => this.subirFotosPendientes(lugarGuardado, fotosPendientes)),
        finalize(() => this.saving.set(false)),
      )
      .subscribe({
        next: (lugarGuardado) => {
          this.lugarActual.set(lugarGuardado);
          this.actualizarListaLocal(lugarGuardado);
          this.cargarMisLugares();
          void this.router.navigateByUrl('/lugares');
        },
        error: (err) => {
          console.error('Error al guardar:', err);
          const msg = err?.error?.message || err?.message || JSON.stringify(err);
          this.error.set(`No se pudo guardar: ${msg}`);
        },
      });
  }

  private subirFotosPendientes(lugar: Lugar, fotosPendientes: File[]) {
    if (!lugar.id || fotosPendientes.length === 0) {
      return of(lugar);
    }

    return forkJoin(fotosPendientes.map((foto) => this.lugaresRepository.subirFoto(lugar.id!, foto))).pipe(
      switchMap(() => this.lugaresRepository.obtener(lugar.id!)),
    );
  }

  private actualizarListaLocal(lugar: Lugar): void {
    const lugares = this.lugares();
    const index = lugares.findIndex((item) => item.id === lugar.id);

    if (index >= 0) {
      this.lugares.set(lugares.map((item) => (item.id === lugar.id ? lugar : item)));
      return;
    }

    this.lugares.set([lugar, ...lugares]);
  }
}
