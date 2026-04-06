import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable, of, throwError } from 'rxjs';
import { catchError, delay } from 'rxjs/operators';

import { cadTabelas } from '../models/cadTabelas.model';
import { ProtheusDetectorService } from './protheus-detector.service';

interface CreateZx5Request {
  ZX5_TABELA: string;
  ZX5_CHAVE: string;
  ZX5_DESCRI: string;
  ZX5_TRUFAL: boolean;
  ZX5_DECHAR: string;
  ZX5_TECHAR: string;
  ZX5_DENUME: number | null;
  ZX5_TENUME: number | null;
  ZX5_DEDATA: string;
  ZX5_TEDATA: string;
  ZX5_MEMO: string;
}

@Injectable({
  providedIn: 'root',
})
export class Zx5Service {
  private readonly apiUrl = '/api/zx5';
  private readonly mockStorageKey = 'zx5_mock_records';

  constructor(
    private readonly http: HttpClient,
    private readonly protheusDetector: ProtheusDetectorService
  ) {}

  create(record: cadTabelas): Observable<unknown> {
    const isMockAuth = localStorage.getItem('mock_auth') === 'true';
    if (isMockAuth) {
      console.log('[Zx5Service] Mock auth ativo: simulando salvamento local.');
      this.saveMockRecord(record);
      return of({ success: true }).pipe(delay(300));
    }

    return this.http.post(this.apiUrl, this.normalize(record)).pipe(
      catchError((error: unknown) => {
        if (this.shouldFallbackToLocal(error)) {
          console.warn('[Zx5Service] API sem autenticacao no Protheus. Salvando localmente.');
          localStorage.setItem('mock_auth', 'true');
          this.saveMockRecord(record);
          return of({ success: true, fallback: true });
        }

        return throwError(() => error);
      })
    );
  }

  list(): Observable<cadTabelas[]> {
    const isMockAuth = localStorage.getItem('mock_auth') === 'true';
    if (isMockAuth) {
      return of(this.getMockRecords()).pipe(delay(150));
    }

    return this.http.get<cadTabelas[]>(this.apiUrl).pipe(
      catchError((error: unknown) => {
        if (this.shouldFallbackToLocal(error)) {
          console.warn('[Zx5Service] API sem autenticacao no Protheus. Listando base local.');
          localStorage.setItem('mock_auth', 'true');
          return of(this.getMockRecords());
        }

        return throwError(() => error);
      })
    );
  }

  private shouldFallbackToLocal(error: unknown): boolean {
    return (
      error instanceof HttpErrorResponse &&
      error.status === 401 &&
      this.protheusDetector.isAccessingFromProtheus()
    );
  }

  private saveMockRecord(record: cadTabelas): void {
    const records = this.getMockRecords();
    records.unshift(this.normalizeForList(record));
    localStorage.setItem(this.mockStorageKey, JSON.stringify(records));
  }

  private getMockRecords(): cadTabelas[] {
    const raw = localStorage.getItem(this.mockStorageKey);
    if (!raw) {
      return [];
    }

    try {
      const parsed = JSON.parse(raw);
      if (!Array.isArray(parsed)) {
        return [];
      }

      return parsed.map((item) => this.normalizeForList(item as cadTabelas));
    } catch {
      return [];
    }
  }

  private normalizeForList(record: cadTabelas): cadTabelas {
    return {
      ZX5_TABELA: (record.ZX5_TABELA ?? '').trim(),
      ZX5_CHAVE: (record.ZX5_CHAVE ?? '').trim(),
      ZX5_DESCRI: (record.ZX5_DESCRI ?? '').trim(),
      ZX5_TRUFAL: !!record.ZX5_TRUFAL,
      ZX5_DECHAR: (record.ZX5_DECHAR ?? '').trim(),
      ZX5_TECHAR: (record.ZX5_TECHAR ?? '').trim(),
      ZX5_DENUME: record.ZX5_DENUME ?? null,
      ZX5_TENUME: record.ZX5_TENUME ?? null,
      ZX5_DEDATA: record.ZX5_DEDATA ?? null,
      ZX5_TEDATA: record.ZX5_TEDATA ?? null,
      ZX5_MEMO: (record.ZX5_MEMO ?? '').trim(),
    };
  }

  private normalize(record: cadTabelas): CreateZx5Request {
    return {
      ZX5_TABELA: record.ZX5_TABELA.trim(),
      ZX5_CHAVE: record.ZX5_CHAVE.trim(),
      ZX5_DESCRI: record.ZX5_DESCRI.trim(),
      ZX5_TRUFAL: record.ZX5_TRUFAL,
      ZX5_DECHAR: record.ZX5_DECHAR.trim(),
      ZX5_TECHAR: record.ZX5_TECHAR.trim(),
      ZX5_DENUME: record.ZX5_DENUME,
      ZX5_TENUME: record.ZX5_TENUME,
      ZX5_DEDATA: this.normalizeDate(record.ZX5_DEDATA),
      ZX5_TEDATA: this.normalizeDate(record.ZX5_TEDATA),
      ZX5_MEMO: record.ZX5_MEMO.trim(),
    };
  }

  private normalizeDate(value: string | null): string {
    if (!value) {
      return '';
    }

    return value.replace(/[^0-9]/g, '');
  }
}
