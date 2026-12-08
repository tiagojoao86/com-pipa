import { Routes } from '@angular/router';

import { authGuard, guestGuard } from './core/auth.guards';
import { Shell } from './layout/shell';

export const routes: Routes = [
  {
    path: 'entrar',
    canActivate: [guestGuard],
    title: 'Entrar · CAA',
    loadComponent: () => import('./features/auth/login-page').then((m) => m.LoginPage),
  },
  {
    path: 'cadastro',
    canActivate: [guestGuard],
    title: 'Criar conta · CAA',
    loadComponent: () => import('./features/auth/register-page').then((m) => m.RegisterPage),
  },
  {
    path: 'esqueci-senha',
    canActivate: [guestGuard],
    title: 'Esqueci a senha · CAA',
    loadComponent: () =>
      import('./features/auth/forgot-password-page').then((m) => m.ForgotPasswordPage),
  },
  {
    // Sem guard: o link do e-mail pode ser aberto com o portal logado
    path: 'redefinir-senha',
    title: 'Criar nova senha · CAA',
    loadComponent: () =>
      import('./features/auth/reset-password-page').then((m) => m.ResetPasswordPage),
  },
  {
    path: '',
    component: Shell,
    canActivate: [authGuard],
    children: [
      { path: '', pathMatch: 'full', redirectTo: 'pranchas' },
      {
        path: 'pranchas',
        title: 'Pranchas · CAA',
        loadComponent: () => import('./features/boards/boards-page').then((m) => m.BoardsPage),
      },
      {
        path: 'pranchas/:id',
        title: 'Prancha · CAA',
        loadComponent: () => import('./features/boards/board-page').then((m) => m.BoardPage),
      },
      {
        path: 'conta',
        title: 'Meus dados · CAA',
        loadComponent: () => import('./features/account/profile-page').then((m) => m.ProfilePage),
      },
      {
        path: 'conta/senha',
        title: 'Trocar senha · CAA',
        loadComponent: () => import('./features/account/password-page').then((m) => m.PasswordPage),
      },
    ],
  },
  { path: '**', redirectTo: '' },
];
