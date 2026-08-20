export interface CalculationRule {
  code: string;
  name: string;
  rule: string;
}

export interface CalculationRulesResponse {
  data: CalculationRule[];
}
