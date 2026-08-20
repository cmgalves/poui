import { Component, ChangeDetectionStrategy, inject, OnInit, signal, computed, ChangeDetectorRef } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { 
  PoPageModule, 
  PoTableModule, 
  PoLoadingModule, 
  PoFieldModule, 
  PoButtonModule,
  PoBreadcrumb,
  PoTableColumn
} from '@po-ui/ng-components';
import { UsuariosService, UsuarioProtheus } from '../a_services/usuarios.service';

@Component({
  selector: 'app-usuarios',
  imports: [
    CommonModule, 
    FormsModule, 
    PoPageModule, 
    PoTableModule, 
    PoLoadingModule, 
    PoFieldModule, 
    PoButtonModule
  ],
  templateUrl: './usuarios.html',
  styleUrls: ['./usuarios.css'],
  changeDetection: ChangeDetectionStrategy.OnPush
})
export class UsuariosComponent implements OnInit {
  private readonly service = inject(UsuariosService);
  private readonly cdr = inject(ChangeDetectorRef);

  // Controle de estados via Angular Signals (Requisito PO-UI/Angular moderno)
  readonly registros = signal<UsuarioProtheus[]>([]);
  readonly isLoading = signal<boolean>(false);
  readonly errorMessage = signal<string | null>(null);
  readonly searchFilter = signal<string>('');

  // Paginação
  readonly currentPage = signal<number>(1);
  readonly pageSize = 10;

  // Rota de navegação breadcrumb
  readonly breadcrumb: PoBreadcrumb = {
    items: [
      { label: 'Home', link: '/home' },
      { label: 'Usuários' }
    ]
  };

  // Definição das colunas da tabela do PO-UI com mapeamento premium de status
  readonly columns: Array<PoTableColumn> = [
    { property: 'USR_ID', label: 'ID', width: '8%' },
    { property: 'USR_CODIGO', label: 'Código', width: '15%' },
    { property: 'USR_NOME', label: 'Nome Completo', width: '25%' },
    { property: 'USR_EMAIL', label: 'E-mail', width: '22%' },
    { property: 'USR_DEPTO', label: 'Departamento', width: '15%' },
    { property: 'USR_CARGO', label: 'Cargo', width: '15%' },
    { 
      property: 'statusExibicao', 
      label: 'Status', 
      width: '10%',
      type: 'label',
      labels: [
        { value: 'Ativo', color: 'color-11', label: 'Ativo', tooltip: 'Usuário com acesso liberado' },
        { value: 'Bloqueado', color: 'color-07', label: 'Bloqueado', tooltip: 'Acesso suspenso no Protheus' }
      ]
    }
  ];

  // Filtro de busca reativo dinâmico computado em tempo real
  readonly filteredRegistros = computed(() => {
    const filter = this.searchFilter().toLowerCase().trim();
    const allItems = this.registros();

    if (!filter) {
      return allItems;
    }

    return allItems.filter(item => 
      (item.USR_CODIGO && item.USR_CODIGO.toLowerCase().includes(filter)) ||
      (item.USR_NOME && item.USR_NOME.toLowerCase().includes(filter)) ||
      (item.USR_EMAIL && item.USR_EMAIL.toLowerCase().includes(filter)) ||
      (item.USR_DEPTO && item.USR_DEPTO.toLowerCase().includes(filter)) ||
      (item.USR_CARGO && item.USR_CARGO.toLowerCase().includes(filter))
    );
  });

  // Registros paginados para exibição (10 por página)
  readonly paginatedRegistros = computed(() => {
    const startIndex = (this.currentPage() - 1) * this.pageSize;
    return this.filteredRegistros().slice(startIndex, startIndex + this.pageSize);
  });

  // Total de páginas computado
  readonly totalPages = computed(() => {
    return Math.ceil(this.filteredRegistros().length / this.pageSize) || 1;
  });

  // Mensagem reativa para leitores de tela de acessibilidade (WCAG AA)
  readonly accessibilityMessage = computed(() => {
    const count = this.filteredRegistros().length;
    const total = this.registros().length;
    const page = this.currentPage();
    const pages = this.totalPages();
    if (this.isLoading()) {
      return 'Carregando lista de usuários do Protheus...';
    }
    if (this.errorMessage()) {
      return 'Ocorreu um erro ao carregar os dados.';
    }
    return `Exibindo página ${page} de ${pages}. Mostrando ${count} de ${total} usuários. Pesquisa atualizada.`;
  });

  ngOnInit(): void {
    this.loadUsuarios();
  }

  /**
   * Consome o serviço de usuários e atualiza os sinais do componente.
   */
  loadUsuarios(): void {
    this.isLoading.set(true);
    this.errorMessage.set(null);

    this.service.getUsuarios().subscribe({
      next: (data) => {
        this.registros.set(data);
        this.currentPage.set(1);
        this.isLoading.set(false);
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 50);
      },
      error: (err) => {
        console.error('Falha ao carregar usuários:', err);
        this.errorMessage.set('Não foi possível carregar os usuários. Verifique sua conexão ou tente novamente.');
        this.isLoading.set(false);
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 50);
      }
    });
  }

  onFilterChange(value: string): void {
    this.searchFilter.set(value || '');
    this.currentPage.set(1); // Redefine para a primeira página ao filtrar
  }

  prevPage(): void {
    if (this.currentPage() > 1) {
      this.currentPage.update(page => page - 1);
    }
  }

  nextPage(): void {
    if (this.currentPage() < this.totalPages()) {
      this.currentPage.update(page => page + 1);
    }
  }
}
