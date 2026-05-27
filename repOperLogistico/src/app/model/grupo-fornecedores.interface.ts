export interface GrupoFornecedores {
  id?: string;
  code: string;
  name: string;
}

export interface GrupoFornecedoresResponse {
  data: GrupoFornecedores[];
}
