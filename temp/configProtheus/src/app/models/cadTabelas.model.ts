export interface cadTabelas {
  ZX5_TABELA: string;
  ZX5_CHAVE: string;
  ZX5_DESCRI: string;
  ZX5_TRUFAL: boolean;
  ZX5_DECHAR: string;
  ZX5_TECHAR: string;
  ZX5_DENUME: number | null;
  ZX5_TENUME: number | null;
  ZX5_DEDATA: string | null;
  ZX5_TEDATA: string | null;
  ZX5_MEMO: string;
}

export const createEmptycadTabelas = (): cadTabelas => ({
  ZX5_TABELA: '',
  ZX5_CHAVE: '',
  ZX5_DESCRI: '',
  ZX5_TRUFAL: false,
  ZX5_DECHAR: '',
  ZX5_TECHAR: '',
  ZX5_DENUME: null,
  ZX5_TENUME: null,
  ZX5_DEDATA: null,
  ZX5_TEDATA: null,
  ZX5_MEMO: '',
});
