import { HttpClient } from '@angular/common/http';
import { inject, Injectable, signal } from '@angular/core';
import { catchError, of, tap } from 'rxjs';

export type EstruturaRecord = Record<string, string | number | boolean | null | undefined>;

@Injectable({
  providedIn: 'root',
})
export class EstruturaService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/cadastro_de_estruturas';

  readonly itemsSignal = signal<EstruturaRecord[]>([]);
  readonly loadingSignal = signal(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal(true);

  constructor() {
    this.loadItems();
  }

  loadItems(): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    this.http
      .post<any>(this.apiUrl, {})
      .pipe(
        tap((response) => {
          this.apiOnlineSignal.set(true);

          const rawItems: any[] = Array.isArray(response)
            ? response
            : response?.items && Array.isArray(response.items)
              ? response.items
              : [];

          const normalizedItems = rawItems.map((item) => {
            const record: EstruturaRecord = {};
            if (!item || typeof item !== 'object') {
              return record;
            }

            Object.keys(item).forEach((key) => {
              const normalizedKey = String(key).trim().toLowerCase();
              record[normalizedKey] = item[key];
            });

            return record;
          });

          this.itemsSignal.set(normalizedItems);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('Erro ao buscar estruturas:', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de estruturas. Verifique a conexão e tente novamente.',
          );
          this.itemsSignal.set([]);
          this.loadingSignal.set(false);
          return of([]);
        }),
      )
      .subscribe();
  }
}
