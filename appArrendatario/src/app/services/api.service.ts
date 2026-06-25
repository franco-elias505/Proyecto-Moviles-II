import { HttpClient, HttpErrorResponse, HttpHeaders } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Capacitor, CapacitorHttp } from '@capacitor/core';
import { from, Observable } from 'rxjs';
import { environment } from '../../environments/environment';

interface RequestOptions {
  skipAuth?: boolean;
}

@Injectable({ providedIn: 'root' })
export class ApiService {
  private readonly http = inject(HttpClient);
  private readonly baseUrl = environment.apiUrl.trim().replace(/\/+$/, '');

  get<T>(path: string, options: RequestOptions = {}): Observable<T> {
    if (Capacitor.isNativePlatform()) {
      return from(this.nativeRequest<T>('GET', path, undefined, options));
    }

    return this.http.get<T>(this.url(path), { headers: this.headers(options) });
  }

  post<T>(path: string, body: unknown, options: RequestOptions = {}): Observable<T> {
    if (Capacitor.isNativePlatform()) {
      return from(this.nativeRequest<T>('POST', path, body, options));
    }

    return this.http.post<T>(this.url(path), body, { headers: this.headers(options) });
  }

  postForm<T>(path: string, body: FormData, options: RequestOptions = {}): Observable<T> {
    return this.http.post<T>(this.url(path), body, { headers: this.headers(options) });
  }

  put<T>(path: string, body: unknown, options: RequestOptions = {}): Observable<T> {
    if (Capacitor.isNativePlatform()) {
      return from(this.nativeRequest<T>('PUT', path, body, options));
    }

    return this.http.put<T>(this.url(path), body, { headers: this.headers(options) });
  }

  private url(path: string): string {
    const normalizedPath = path.startsWith('/') ? path : `/${path}`;
    return `${this.baseUrl}${normalizedPath}`;
  }

  private headers(options: RequestOptions): HttpHeaders {
    if (options.skipAuth) {
      return new HttpHeaders();
    }

    const token = localStorage.getItem('arrendatario_token');
    return token ? new HttpHeaders({ Authorization: `Bearer ${token}` }) : new HttpHeaders();
  }

  private plainHeaders(options: RequestOptions): Record<string, string> {
    const headers: Record<string, string> = {
      'Content-Type': 'application/json',
      Accept: 'application/json',
    };

    if (!options.skipAuth) {
      const token = localStorage.getItem('arrendatario_token');
      if (token) {
        headers['Authorization'] = `Bearer ${token}`;
      }
    }

    return headers;
  }

  private async nativeRequest<T>(
    method: 'GET' | 'POST' | 'PUT',
    path: string,
    body: unknown,
    options: RequestOptions,
  ): Promise<T> {
    const response = await CapacitorHttp.request({
      method,
      url: this.url(path),
      headers: this.plainHeaders(options),
      data: body,
      responseType: 'json',
    });

    if (response.status >= 400) {
      throw new HttpErrorResponse({
        error: response.data,
        status: response.status,
        statusText: 'CapacitorHttp error',
        url: response.url,
      });
    }

    return response.data as T;
  }
}
