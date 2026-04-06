import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({
  providedIn: 'root',
})
export class CidadesService {
  private readonly API = 'http://localhost:4044/rest/cidadesrest/cidades/lista';

  constructor(private http: HttpClient) { }

  getCidades(): Observable<any> {
    const username = 'CALVES';
    const password = 'CA1971@#tOTVS';

    // Garantir que a codificacao base64 do Basic Auth seja feita corretamente para caracteres especiais
    const credentials = btoa(`${username}:${password}`);

    const headers = new HttpHeaders({
      'Content-Type': 'application/json',
      'Authorization': `Basic ${credentials}`
    });

    return this.http.get<any>(this.API, { headers });
  }
}
