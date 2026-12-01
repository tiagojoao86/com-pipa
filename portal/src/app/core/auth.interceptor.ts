import { HttpErrorResponse, HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { Router } from '@angular/router';
import { catchError, throwError } from 'rxjs';

import { AuthService } from './auth.service';

/** Se a sessão expirar durante o uso, volta para a tela de login. */
export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const auth = inject(AuthService);
  const router = inject(Router);
  return next(req).pipe(
    catchError((err: unknown) => {
      if (err instanceof HttpErrorResponse && err.status === 401 && auth.isLoggedIn()) {
        auth.sessionExpired();
        router.navigate(['/entrar'], { queryParams: { voltar: router.url, expirou: 1 } });
      }
      return throwError(() => err);
    }),
  );
};
