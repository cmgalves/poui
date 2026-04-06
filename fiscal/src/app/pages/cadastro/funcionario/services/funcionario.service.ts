import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Router } from '@angular/router';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao serviço
})
export class FuncionarioService {

  constructor(
    public router: Router,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService
  ) { }


  getColunas(): Array<PoTableColumn> {
    return [
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'matric', label: 'Matricula', type: 'string' },
      { property: 'nome', label: 'Nome Funcionário', type: 'string' },
      { property: 'cc', label: 'Centro de Custo', type: 'string' },
      { property: 'admissa', label: 'Data Admissão', type: 'string' },
      { property: 'cidade', label: 'Cidade', type: 'string' },
      { property: 'fone', label: 'Telefone', type: 'string' },
      { property: 'situaca', label: 'Situação', type: 'string' },
      { property: 'codfunc', label: 'Cod Funcionário', type: 'string' },
      { property: 'process', label: 'Processo', type: 'string' },
    ];
  }

  detalhesFuncionario(a: any, dadosLin: any) {
    localStorage.setItem('dadosFuncionario', JSON.stringify(dadosLin));
    this.router.navigate(['detalheFuncionario'])
  }

}