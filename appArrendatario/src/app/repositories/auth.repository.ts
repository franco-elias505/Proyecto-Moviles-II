import { Injectable, inject } from '@angular/core';
import { map, Observable } from 'rxjs';
import { AuthSession, LoginRequest, RegistroRequest } from '../models/arrendatario.model';
import { ApiService } from '../services/api.service';
import { NormalizersService } from '../services/normalizers.service';

@Injectable({ providedIn: 'root' })
export class AuthRepository {
  private readonly api = inject(ApiService);
  private readonly normalizers = inject(NormalizersService);

  login(request: LoginRequest): Observable<AuthSession> {
    const email = request.email.trim();
    const body = {
      email,
      password: request.password,
      contrasena: request.password,
    };

    return this.api
      .post<Record<string, unknown>>('/api/arrendatario/login', body, { skipAuth: true })
      .pipe(map((raw) => this.normalizers.auth(raw, email)));
  }

  registro(request: RegistroRequest): Observable<AuthSession> {
    const email = request.email.trim();
    const body = {
      email,
      nombre: request.nombreCompleto.trim(),
      nombreCompleto: request.nombreCompleto.trim(),
      password: request.password,
      contrasena: request.password,
      telefono: request.telefono.trim(),
    };

    return this.api
      .post<Record<string, unknown>>('/api/arrendatario/registro', body, { skipAuth: true })
      .pipe(map((raw) => this.normalizers.auth(raw, email, request.nombreCompleto.trim(), request.telefono.trim())));
  }
}
