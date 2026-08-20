import { inject, Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { apiUrl as baseApiUrl } from '../b_config/configGeral';

export interface ParametroRegistro {
  X6_FIL: string;
  X6_VAR: string;
  X6_TIPO: string;
  X6_DESCRIC: string;
  X6_DESC1: string;
  X6_CONTEUD: string;
}

interface ApiResponse {
  success: boolean;
  count: number;
  data: ParametroRegistro[];
}

@Injectable({
  providedIn: 'root'
})
export class ParametrosService {
  private readonly http = inject(HttpClient);

  private readonly apiUrl = baseApiUrl;
  private readonly apiLer = 'parametrosProtheus';
  private readonly apiAtu = 'atualizaParametros';

  private readonly headers = new HttpHeaders({
    'Authorization': 'Basic V0VCLkFQSTphcGkyMDI2QCNFbGZhUGFjaw=='
  });

  /**
   * Método de higienização de strings JSON do Protheus que contêm
   * aspas internas, barras invertidas e caracteres de controle corrompidos.
   */
  private cleanProtheusJson(rawText: string): string {
    let result = '';
    let inString = false;
    let stringBuffer = '';
    let i = 0;

    const dataStartIndex = rawText.indexOf('"data":[');
    if (dataStartIndex === -1) {
      return rawText;
    }

    result += rawText.substring(0, dataStartIndex + 8);
    i = dataStartIndex + 8;

    const len = rawText.length;

    while (i < len) {
      const char = rawText[i];

      // Delimitador do final do array de dados
      if (!inString && char === ']') {
        result += rawText.substring(i);
        break;
      }

      if (char === '{' && !inString) {
        result += '{';
        i++;
        continue;
      }

      if (char === '}' && !inString) {
        result += '}';
        i++;
        continue;
      }

      if (char === ',' && !inString) {
        result += ',';
        i++;
        continue;
      }

      if (!inString && char === '"') {
        let keyMatch = false;
        const keys = ['"X6_FIL"', '"X6_VAR"', '"X6_TIPO"', '"X6_DESCRIC"', '"X6_DESC1"', '"X6_CONTEUD"'];
        for (const k of keys) {
          if (rawText.substring(i, i + k.length) === k) {
            result += k;
            i += k.length;
            keyMatch = true;
            break;
          }
        }

        if (keyMatch) {
          // Ignora espaços ou quebras de linha antes do ':'
          while (i < len && (rawText[i] === ' ' || rawText[i] === '\t' || rawText[i] === '\r' || rawText[i] === '\n')) {
            result += rawText[i];
            i++;
          }

          if (i < len && rawText[i] === ':') {
            result += ':';
            i++;

            // Ignora espaços ou quebras de linha depois do ':' e antes das aspas de abertura do valor
            while (i < len && (rawText[i] === ' ' || rawText[i] === '\t' || rawText[i] === '\r' || rawText[i] === '\n')) {
              result += rawText[i];
              i++;
            }

            if (i < len && rawText[i] === '"') {
              result += '"';
              i++;
              inString = true;
              stringBuffer = '';
            }
          }
          continue;
        }
      }

      if (inString) {
        if (char === '"') {
          // Olha à frente para identificar se as aspas indicam fechamento de propriedade ou do objeto
          const nextChars = rawText.substring(i + 1, i + 30);
          const nextCompact = nextChars.replace(/\s+/g, '');
          const isDelimiter =
            nextCompact.startsWith(',"X6_') ||
            nextCompact.startsWith('},{"X6_') ||
            nextCompact.startsWith('}]');

          if (isDelimiter) {
            // Escapa barras invertidas, aspas duplas internas e caracteres de controle
            const cleanedVal = stringBuffer
              .replace(/\\/g, '\\\\')
              .replace(/"/g, '\\"')
              .replace(/\t/g, '\\t')
              .replace(/\n/g, '\\n')
              .replace(/\r/g, '\\r');

            result += cleanedVal + '"';
            inString = false;
            i++;
            continue;
          } else {
            stringBuffer += '"';
            i++;
            continue;
          }
        }

        stringBuffer += char;
        i++;
      } else {
        result += char;
        i++;
      }
    }

    return result;
  }

  /**
   * Busca e higieniza os parâmetros do Protheus da API.
   */
  getParametros(): Observable<ParametroRegistro[]> {
    return this.http.get(this.apiUrl+this.apiLer, { headers: this.headers, responseType: 'arraybuffer' }).pipe(
      map(responseBuffer => {
        try {
          const decoder = new TextDecoder('windows-1252');
          const text = decoder.decode(responseBuffer);
          const cleanedText = this.cleanProtheusJson(text);
          const parsed = JSON.parse(cleanedText) as ApiResponse;
          return parsed.data || [];
        } catch (error) {
          console.error('Erro de parsing após higienização de Parâmetros:', error);
          throw new Error('Erro ao processar os dados da Nuvem Protheus. Formato JSON inválido.');
        }
      })
    );
  }

  salvarParametro(parametro: ParametroRegistro, tpAcao: 'I' | 'A' | 'E'): Observable<any> {
    const body = {
      ...parametro,
      tpAcao
    };
    return this.http.post(this.apiUrl+this.apiAtu, body, { headers: this.headers, responseType: 'arraybuffer' }).pipe(
      map(responseBuffer => {
        const decoder = new TextDecoder('windows-1252');
        const text = decoder.decode(responseBuffer);
        return JSON.parse(text);
      })
    );
  }
}
