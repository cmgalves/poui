export interface Fornecedor {
  code: string;
  store: string;
  name: string;
  cnpj: string;
  groupCode?: string;
  groupName?: string;
  state: string;
}

export interface FornecedoresResponse {
  data: Fornecedor[];
}
