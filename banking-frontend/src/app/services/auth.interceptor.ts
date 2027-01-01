import { HttpErrorResponse, HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { Router } from '@angular/router';
import { catchError, throwError } from 'rxjs';
import { AuthService, LOGIN_AUTHORIZATION } from './auth.service';
import { environment } from '../../environments/environment';

const OWN_API_PREFIXES = [environment.kontoServiceUrl, environment.benachrichtigungServiceUrl]
  .map(base => new URL(`${base.replace(/\/$/, '')}/api/`, window.location.origin).href);

function isOwnApiRequest(url: string): boolean {
  try {
    const { href } = new URL(url, window.location.origin);
    return OWN_API_PREFIXES.some(prefix => href.startsWith(prefix));
  } catch {
    return false;
  }
}

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const auth = inject(AuthService);
  const router = inject(Router);

  if (!isOwnApiRequest(req.url)) {
    return next(req);
  }

  // Login-Versuche bringen ihre eigenen Credentials mit, alle anderen nutzen die Session.
  const header = req.context.get(LOGIN_AUTHORIZATION) ?? auth.authorizationHeader();
  const request = header && !req.headers.has('Authorization')
    ? req.clone({ setHeaders: { Authorization: header } })
    : req;

  return next(request).pipe(
    catchError((error: HttpErrorResponse) => {
      // Nur die aktuelle Session beenden: Login-Versuche und verspätete Antworten
      // tragen einen anderen Header und dürfen sie nicht löschen.
      if (error.status === 401 && request.headers.get('Authorization') === auth.authorizationHeader()) {
        auth.logout();
        router.navigate(['/login']);
      }
      return throwError(() => error);
    })
  );
};
