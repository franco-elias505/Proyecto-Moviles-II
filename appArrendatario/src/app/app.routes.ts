import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: 'login',
    loadComponent: () => import('./pages/login/login.page').then((m) => m.LoginPage),
  },
  {
    path: 'registro',
    loadComponent: () => import('./pages/registro/registro.page').then((m) => m.RegistroPage),
  },
  {
    path: 'lugares',
    loadComponent: () => import('./pages/lugares/lugares.page').then((m) => m.LugaresPage),
  },
  {
    path: 'lugares/nuevo',
    loadComponent: () => import('./pages/lugar-form/lugar-form.page').then((m) => m.LugarFormPage),
  },
  {
    path: 'lugares/:id',
    loadComponent: () => import('./pages/lugar-form/lugar-form.page').then((m) => m.LugarFormPage),
  },
  {
    path: 'lugares/:id/reservas',
    loadComponent: () => import('./pages/reservas/reservas.page').then((m) => m.ReservasPage),
  },
  {
    path: '',
    redirectTo: 'login',
    pathMatch: 'full',
  },
];
