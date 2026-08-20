export interface ProductRule {
  branch: string;
  branchName?: string;
  product: string;
  productName?: string;
  cnpj: string;
  customerCode?: string;
  store?: string;
  supplierGroupCode: string;
  supplierGroupName?: string;
  operationPercentage: number;
  customerDiscount: number;
  user?: string;
  date?: string;
}
