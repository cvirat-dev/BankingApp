import { HttpContext, HttpContextToken } from '@angular/common/http';
import { Injectable, computed, signal } from '@angular/core';
import { tap, map } from 'rxjs/operators';
import { Observable } from 'rxjs';
import { MeControllerService } from '../api/konto-service/api/meController.service';

const STORAGE_KEY = 'banking-auth';

/**
 * Authorization-Header für einen Login-Versuch. Der generierte Client erlaubt keine
 * eigenen Header, daher reicht der authInterceptor diesen Wert statt der Session weiter.
 */
export const LOGIN_AUTHORIZATION = new HttpContextToken<string | null>(() => null);

@Injectable({
  providedIn: 'root'
})
export class AuthService {

  private readonly token = signal<string | null>(sessionStorage.getItem(STORAGE_KEY));
  readonly isLoggedIn = computed(() => this.token() !== null);

  constructor(private meApi: MeControllerService) { }

  login(username: string, password: string): Observable<void> {
    // btoa akzeptiert nur Latin-1, Spring dekodiert Basic-Credentials als UTF-8.
    const credentials = new TextEncoder().encode(`${username}:${password}`);
    const token = btoa(String.fromCharCode(...credentials));
    const context = new HttpContext().set(LOGIN_AUTHORIZATION, `Basic ${token}`);
    return this.meApi.me('body', false, { context }).pipe(
      tap(() => {
        sessionStorage.setItem(STORAGE_KEY, token);
        this.token.set(token);
      }),
      map(() => undefined)
    );
  }

  logout(): void {
    sessionStorage.removeItem(STORAGE_KEY);
    this.token.set(null);
  }

  authorizationHeader(): string | null {
    const token = this.token();
    return token ? `Basic ${token}` : null;
  }
}
