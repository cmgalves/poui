import { Component, OnInit, NgZone, ViewChild } from '@angular/core';
import { Router } from '@angular/router';
import { PoNotificationService, PoTableAction, PoModalComponent, PoPageAction } from '@po-ui/ng-components';
import { EnderecoListService } from '../a_services/endereco-list.service';
import { EnderecoModel } from '../model/enderecoModel';

@Component({
  selector: 'app-endereco-list',
  templateUrl: './endereco-list.component.html',
  styleUrls: ['./endereco-list.component.css']
})
export class EnderecoListComponent implements OnInit {

  @ViewChild('addressModal', { static: true }) addressModal!: PoModalComponent;

  enderecoList: Array<EnderecoModel> = [];
  filteredList: Array<EnderecoModel> = [];
  displayedItems: Array<EnderecoModel> = [];
  
  colunasTable: Array<any> = [];
  isLoading: boolean = false;

  searchTerm: string = '';
  itemsPerPage: number = 15;
  currentPage: number = 1;

  pageActions: Array<PoPageAction> = [
    { label: 'Atualizar', action: this.atualizarLista.bind(this), icon: 'po-icon-refresh' }
  ];

  availableAddresses: Array<any> = [];
  isModalLoading: boolean = false;
  selectedRecordForAddress: any = null;


  constructor(
    private enderecoListService: EnderecoListService,
    private poNotification: PoNotificationService,
    private router: Router,
    private ngZone: NgZone
  ) { }

  ngOnInit(): void {
    this.colunasTable = this.enderecoListService.getColumns();
    const enderecoColumn = this.colunasTable.find(c => c.property === 'ZED_ENDERE_DISPLAY');
    if (enderecoColumn) {
      enderecoColumn.action = (value: any, row: any) => this.openAddressModal(row);
    }

    const customRowColor = (arg1: any, arg2: any) => {
      const row = (arg1 && typeof arg1 === 'object') ? arg1 : arg2;
      const address = row?.ZED_ENDERE || '';
      return (!address || address.trim() === '' || address.trim() === 'SEM') ? 'color-07' : 'color-10';
    };

    this.colunasTable.forEach(c => {
      c.color = customRowColor;
    });

    this.updateEnderecoList();
  }

  updateEnderecoList(): void {
    this.isLoading = true;
    this.enderecoListService.getEnderecoList().subscribe(
      (response: any) => {
        this.ngZone.run(() => {
          let items = Array.isArray(response) ? response : (response.data || response.items || []);
          items.forEach((item: any) => {
            item.ZED_ENDERE_DISPLAY = item.ZED_ENDERE && item.ZED_ENDERE.trim() !== '' ? item.ZED_ENDERE : 'SEM';
          });
          this.enderecoList = [...items];
          this.applyFilter(this.searchTerm);
          this.isLoading = false;
        });
      },
      (error) => {
        this.ngZone.run(() => {
          console.error('SERVER ERROR: ', error);
          this.poNotification.error('Erro ao buscar endereços. Verifique o console.');
          this.isLoading = false;
        });
      }
    );
  }

  atualizarLista(): void {
    this.isLoading = true;
    this.enderecoListService.syncRegistros().subscribe(
      () => {
        this.poNotification.success('Registros atualizados com sucesso da base.');
        this.updateEnderecoList();
      },
      (error) => {
        this.poNotification.error('Erro ao desencadear a atualização no ERP.');
        this.isLoading = false;
      }
    );
  }


  applyFilter(value: string | undefined): void {
    const filterValue = (value || '').toLowerCase();
    
    if (!filterValue) {
      this.filteredList = [...this.enderecoList];
    } else {
      this.filteredList = this.enderecoList.filter(item => {
        return Object.values(item).some(val => 
          val && val.toString().toLowerCase().includes(filterValue)
        );
      });
    }
    
    this.currentPage = 1;
    this.updatePageData();
  }

  totalPages(): number {
    if (this.filteredList.length === 0) return 1;
    return Math.ceil(this.filteredList.length / this.itemsPerPage);
  }

  updatePageData(): void {
    const startIndex = (this.currentPage - 1) * this.itemsPerPage;
    const endIndex = startIndex + this.itemsPerPage;
    this.displayedItems = this.filteredList.slice(startIndex, endIndex);
  }

  prevPage(): void {
    if (this.currentPage > 1) {
      this.currentPage--;
      this.updatePageData();
    }
  }

  nextPage(): void {
    if (this.currentPage < this.totalPages()) {
      this.currentPage++;
      this.updatePageData();
    }
  }

  onSort(event: any): void {
    const property = event.column.property;
    const isAscending = event.type === 'ascending';

    this.enderecoList.sort((a: any, b: any) => {
      let valA = a[property] || '';
      let valB = b[property] || '';

      if (property === 'ZED_DTVALI') {
        const parseDate = (d: string) => {
          if (!d || !d.includes('/')) return 0;
          const parts = d.split('/');
          if (parts.length === 3) return Number(`${parts[2]}${parts[1]}${parts[0]}`);
          return 0;
        };
        valA = parseDate(valA);
        valB = parseDate(valB);
      } else {
        if (typeof valA === 'string') valA = valA.toString().toLowerCase();
        if (typeof valB === 'string') valB = valB.toString().toLowerCase();
      }

      if (valA < valB) return isAscending ? -1 : 1;
      if (valA > valB) return isAscending ? 1 : -1;
      return 0;
    });

    this.applyFilter(this.searchTerm);
  }

  openAddressModal(row: any): void {
    this.selectedRecordForAddress = row;
    this.isModalLoading = true;
    this.availableAddresses = [];
    this.addressModal.open();

    this.enderecoListService.getAvailableAddresses().subscribe(
      (response: any) => {
        const data = Array.isArray(response) ? response : (response.data || response.items || []);
        this.availableAddresses = data;
        this.isModalLoading = false;
      },
      (error) => {
        console.error('SERVER ERROR: ', error);
        this.poNotification.error('Erro ao buscar endereços disponíveis.');
        this.isModalLoading = false;
        this.addressModal.close();
      }
    );
  }

  selectAddress(addressObj: any): void {
    if (!this.selectedRecordForAddress) return;

    // Atualiza o endereço
    this.selectedRecordForAddress.ZED_ENDERE = addressObj.endereco;
    
    // Gravar com PUT na nova rota
    this.isLoading = true;
    this.enderecoListService.trocaEndereco(this.selectedRecordForAddress).subscribe(
      () => {
        this.poNotification.success('Endereço atribuído com sucesso!');
        this.addressModal.close();
        this.updateEnderecoList();
      },
      (error) => {
        this.poNotification.error('Erro ao gravar o endereço.');
        this.isLoading = false;
      }
    );
  }
}
