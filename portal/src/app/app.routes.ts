import { Routes } from '@angular/router';

import { authGuard, guestGuard } from './core/auth.guards';
import { Shell } from './layout/shell';

export const routes: Routes = [
  {
    path: 'entrar',
    canActivate: [guestGuard],
    title: 'Entrar · PIPA',
    loadComponent: () => import('./features/auth/login-page').then((m) => m.LoginPage),
  },
  {
    path: 'cadastro',
    canActivate: [guestGuard],
    title: 'Criar conta · PIPA',
    loadComponent: () => import('./features/auth/register-page').then((m) => m.RegisterPage),
  },
  {
    path: '',
    component: Shell,
    canActivate: [authGuard],
    children: [
      { path: '', pathMatch: 'full', redirectTo: 'pranchas' },
      {
        path: 'pranchas',
        title: 'Pranchas · PIPA',
        loadComponent: () => import('./features/boards/boards-page').then((m) => m.BoardsPage),
      },
      {
        path: 'conta',
        title: 'Meus dados · PIPA',
        loadComponent: () => import('./features/account/profile-page').then((m) => m.ProfilePage),
      },
      {
        path: 'conta/senha',
        title: 'Trocar senha · PIPA',
        loadComponent: () => import('./features/account/password-page').then((m) => m.PasswordPage),
      },
    ],
  },
  { path: '**', redirectTo: '' },
];
