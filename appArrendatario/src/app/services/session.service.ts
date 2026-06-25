import { Injectable, signal } from '@angular/core';
import { Arrendatario, AuthSession } from '../models/arrendatario.model';

@Injectable({ providedIn: 'root' })
export class SessionService {
  private readonly userKey = 'arrendatario_user';
  private readonly tokenKey = 'arrendatario_token';

  readonly arrendatario = signal<Arrendatario | null>(this.loadUser());

  save(session: AuthSession): void {
    localStorage.setItem(this.userKey, JSON.stringify(session.arrendatario));
    if (session.token) {
      localStorage.setItem(this.tokenKey, session.token);
    }
    this.arrendatario.set(session.arrendatario);
  }

  clear(): void {
    localStorage.removeItem(this.userKey);
    localStorage.removeItem(this.tokenKey);
    this.arrendatario.set(null);
  }

  private loadUser(): Arrendatario | null {
    const raw = localStorage.getItem(this.userKey);
    if (!raw) {
      return null;
    }

    try {
      return JSON.parse(raw) as Arrendatario;
    } catch {
      return null;
    }
  }
}
