import { Injectable, computed, inject, signal } from '@angular/core';
import { HttpErrorResponse } from '@angular/common/http';
import { Router } from '@angular/router';
import { finalize } from 'rxjs';
import { LoginRequest, RegistroRequest } from '../models/arrendatario.model';
import { AuthRepository } from '../repositories/auth.repository';
import { SessionService } from '../services/session.service';

@Injectable({ providedIn: 'root' })
export class AuthViewModel {
  private readonly authRepository = inject(AuthRepository);
  private readonly session = inject(SessionService);
  private readonly router = inject(Router);

  readonly loading = signal(false);
  readonly error = signal('');
  readonly isLoggedIn = computed(() => !!this.session.arrendatario());

  login(request: LoginRequest): void {
    this.submit(() => this.authRepository.login(request));
  }

  registro(request: RegistroRequest): void {
    this.submit(() => this.authRepository.registro(request));
  }

  logout(): void {
    this.session.clear();
    void this.router.navigateByUrl('/login');
  }

  private submit(factory: () => ReturnType<AuthRepository['login']>): void {
    this.loading.set(true);
    this.error.set('');
    factory()
      .pipe(finalize(() => this.loading.set(false)))
      .subscribe({
        next: (session) => {
          this.session.save(session);
          void this.router.navigateByUrl('/lugares');
        },
        error: (error: unknown) => this.error.set(this.errorMessage(error)),
      });
  }

  private errorMessage(error: unknown): string {
    if (error instanceof HttpErrorResponse) {
      const apiMessage = this.extractApiMessage(error.error);
      if (apiMessage) {
        return apiMessage;
      }

      if (error.status === 0) {
        return `Status 0: no se pudo conectar con el API (${error.url ?? 'sin URL'}).`;
      }

      if (error.status === 401) {
        return 'El API rechazo el login. Revisa email y contrasena o confirma que la cuenta sea de arrendatario.';
      }

      return `Error ${error.status}: no se pudo completar la operacion.`;
    }

    return 'No se pudo completar la operacion. Revisa tus datos e intenta otra vez.';
  }

  private extractApiMessage(errorBody: unknown): string {
    if (typeof errorBody === 'string') {
      return errorBody;
    }

    if (errorBody && typeof errorBody === 'object') {
      const record = errorBody as Record<string, unknown>;
      const message = record['message'] ?? record['error'] ?? record['mensaje'];
      return typeof message === 'string' ? message : '';
    }

    return '';
  }
}
