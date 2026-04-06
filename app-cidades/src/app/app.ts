import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';

import {
  PoMenuItem,
  PoMenuModule,
  PoPageModule,
  PoToolbarModule,
  PoTableModule,
  PoTableColumn,
  PoPageAction,
  PoTableAction
} from '@po-ui/ng-components';

import { CidadesService } from './api/cidades';

@Component({
  selector: 'app-root',
  imports: [
    CommonModule,
    PoToolbarModule,
    PoMenuModule,
    PoPageModule,
    PoTableModule
  ],
  templateUrl: './app.html',
  styleUrls: ['./app.css'],
})
export class App implements OnInit {
  cidades: Array<any> = [];
  cidadesFiltradas: Array<any> = [];
  cidadesExibidas: Array<any> = [];

  temMaisCidades: boolean = false;
  private paginaAtual: number = 1;
  private readonly itensPorPagina: number = 20;

  readonly pageActions: Array<PoPageAction> = [
    { label: 'Nova Cidade', action: this.novaCidade.bind(this), icon: 'po-icon-plus' }
  ];

  readonly tableActions: Array<PoTableAction> = [
    { action: this.editarCidade.bind(this), icon: 'po-icon-edit', label: 'Editar' },
    { action: this.excluirCidade.bind(this), icon: 'po-icon-delete', type: 'danger', label: 'Excluir' }
  ];

  columns: Array<PoTableColumn> = [
    { property: 'codigo', label: 'Código', type: 'link', action: this.verDetalhes.bind(this) },
    { property: 'nome', label: 'Descrição' },
    {
      property: 'uf', label: 'Estado', type: 'label', labels: [
        { value: 'AC', color: 'color-01', label: 'Acre' },
        { value: 'AL', color: 'color-02', label: 'Alagoas' },
        { value: 'AP', color: 'color-03', label: 'Amapá' },
        { value: 'AM', color: 'color-04', label: 'Amazonas' },
        { value: 'BA', color: 'color-05', label: 'Bahia' },
        { value: 'CE', color: 'color-06', label: 'Ceará' },
        { value: 'DF', color: 'color-07', label: 'Distrito Federal' },
        { value: 'ES', color: 'color-08', label: 'Espírito Santo' },
        { value: 'GO', color: 'color-09', label: 'Goiás' },
        { value: 'MA', color: 'color-10', label: 'Maranhão' },
        { value: 'MT', color: 'color-11', label: 'Mato Grosso' },
        { value: 'MS', color: 'color-12', label: 'Mato Grosso do Sul' },
        { value: 'MG', color: 'color-07', label: 'Minas Gerais' },
        { value: 'PA', color: 'color-01', label: 'Pará' },
        { value: 'PB', color: 'color-02', label: 'Paraíba' },
        { value: 'PR', color: 'color-04', label: 'Paraná' },
        { value: 'PE', color: 'color-03', label: 'Pernambuco' },
        { value: 'PI', color: 'color-05', label: 'Piauí' },
        { value: 'RJ', color: 'color-08', label: 'Rio de Janeiro' },
        { value: 'RN', color: 'color-06', label: 'Rio Grande do Norte' },
        { value: 'RS', color: 'color-02', label: 'Rio G. do Sul' },
        { value: 'RO', color: 'color-09', label: 'Rondônia' },
        { value: 'RR', color: 'color-10', label: 'Roraima' },
        { value: 'SC', color: 'color-05', label: 'Santa Catarina' },
        { value: 'SP', color: 'color-01', label: 'São Paulo' },
        { value: 'SE', color: 'color-11', label: 'Sergipe' },
        { value: 'TO', color: 'color-12', label: 'Tocantins' }
      ]
    }
  ];

  readonly menus: Array<PoMenuItem> = [
    { label: 'Cidades', action: this.onClick.bind(this) },
  ];

  constructor(private cidadesService: CidadesService) { }

  ngOnInit(): void {
    this.cidadesService.getCidades().subscribe({
      next: (response) => {
        this.cidades = response.cities ? response.cities : (response.items ? response.items : response);
        this.cidadesFiltradas = [...this.cidades];
        this.atualizarExibicao();
      },
      error: (err) => {
        console.error('Erro ao buscar cidades:', err);
      }
    });
  }

  onQuickSearch(filter: any) {
    const term = typeof filter === 'string' ? filter : (filter?.value || '');
    const cleanTerm = term.trim().toLowerCase();

    this.cidadesFiltradas = this.cidades.filter(cidade =>
      (cidade.nome && cidade.nome.toLowerCase().includes(cleanTerm)) ||
      (cidade.codigo && cidade.codigo.toLowerCase().includes(cleanTerm)) ||
      (cidade.uf && cidade.uf.toLowerCase().includes(cleanTerm))
    );

    this.paginaAtual = 1;
    this.atualizarExibicao();
  }

  carregarMaisCidades() {
    this.paginaAtual++;
    this.atualizarExibicao(true);
  }

  private atualizarExibicao(append: boolean = false) {
    const inicio = (this.paginaAtual - 1) * this.itensPorPagina;
    const fim = this.paginaAtual * this.itensPorPagina;
    const novosItens = this.cidadesFiltradas.slice(inicio, fim);

    if (append) {
      this.cidadesExibidas = [...this.cidadesExibidas, ...novosItens];
    } else {
      this.cidadesExibidas = novosItens;
    }

    this.temMaisCidades = this.cidadesExibidas.length < this.cidadesFiltradas.length;
  }

  private onClick() {
    this.cidadesFiltradas = [...this.cidades]; // Reset filter on menu click
  }

  private novaCidade() {
    alert('Ação: Nova Cidade');
  }

  private verDetalhes(row: any) {
    alert(`Detalhes da cidade: ${row.descricao}`);
  }

  private editarCidade(row: any) {
    alert(`Editar cidade: ${row.descricao}`);
  }

  private excluirCidade(row: any) {
    alert(`Excluir cidade: ${row.descricao}`);
  }
}
