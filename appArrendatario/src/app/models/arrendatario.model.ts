export interface Arrendatario {
  id: number;
  email: string;
  nombreCompleto: string;
  telefono: string;
}

export interface LoginRequest {
  email: string;
  password: string;
}

export interface RegistroRequest extends LoginRequest {
  nombreCompleto: string;
  telefono: string;
}

export interface AuthSession {
  token?: string;
  arrendatario: Arrendatario;
}
