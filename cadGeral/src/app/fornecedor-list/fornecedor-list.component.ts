import { Component, OnInit } from '@angular/core';
import { PoNotificationService, PoTableAction } from '@po-ui/ng-components'; //componentes poui
import { FornecedorListService } from './fornecedor-list.service';
import { FornecedorFormService } from '../fornecedor-form/fornecedor-form.service';
import { Supplier } from '../model/supplierModel';
import { first } from 'rxjs/operators';


@Component({
  selector: 'app-fornecedor-list',
  templateUrl: './fornecedor-list.component.html',
  styleUrls: ['./fornecedor-list.component.css']
})
export class FornecedorListComponent implements OnInit {

  supplierList: Array<any> = new Array();
  colunasTable: Array<any> = new Array();
  showFormPanel = false;
  panelTitle = '';
  formMode: 'create' | 'edit' | 'delete' | null = null;
  selectedSupplierId = '';
  selectedSupplierType = '2';

  supplierValues = {
    type: 2,
    code: '',
    storeId: '',
    shortName: '',
    name: '',
    strategicCustomerType: 'J',
    entityType: 'J',
    number: '',
    address: '',
    zipCode: '',
    stateId: '',
    stateInternalId: '',
    registerSituation: '1',
    stateDescription: '',
    complement: '',
    district: '',
    cityCode: '',
    cityDescription: ''
  };

  fields: Array<any> = [
    { property: 'code', label: 'Código', divider: 'Dados Pessoais', maxLength: 6 },
    { property: 'storeId', label: 'Loja', maxLength: 2 },
    { property: 'name', label: 'Nome', maxLength: 40 },
    { property: 'shortName', label: 'Nome Reduzido', maxLength: 20 },
    {
      property: 'strategicCustomerType',
      label: 'Tipo do cliente',
      options: [
        { label: 'Cons. Final', value: 'F' },
        { label: 'Produtor Rural', value: 'L' },
        { label: 'Revendedor', value: 'R' },
        { label: 'Solidario', value: 'S' },
        { label: 'Exportação', value: 'X' }
      ]
    },
    {
      property: 'entityType',
      label: 'Tipo da entidade',
      options: [
        { label: 'Juridica', value: 'J' },
        { label: 'Fisica', value: 'F' }
      ]
    },
    {
      property: 'registerSituation',
      label: 'Situação(MSBLQL)',
      options: [
        { label: 'Inativo', value: '1' },
        { label: 'Ativo', value: '2' }
      ]
    },
    {
      property: 'type',
      label: 'Tipo',
      options: [
        { label: 'Cliente', value: 1 },
        { label: 'Fornecedor', value: 2 }
      ]
    },
    { property: 'zipCode', label: 'CEP', divider: 'Endereço', maxLength: 9 },
    { property: 'address', label: 'Endereço' },
    {
      property: 'cityCode',
      label: 'Cidade',
      options: [
        { label: 'Adolfo', value: '00204' },
        { label: 'São José do Rio Preto', value: '49805' },
        { label: 'José Bonifácio', value: '25706' },
        { label: 'Joinville', value: '09102' }
      ]
    },
    {
      property: 'stateId',
      label: 'Estado',
      options: [
        { label: 'Santa Catarina', value: 'SC' },
        { label: 'São Paulo', value: 'SP' },
        { label: 'Rio de Janeiro', value: 'RJ' },
        { label: 'Minas Gerais', value: 'MG' }
      ]
    }
  ];


  //Adicionado ação deleter e editar
  actions: Array<PoTableAction> = [
    { action: this.updateSupplier.bind(this), icon: 'po-icon-edit', label: 'Alterar Fornecedor' },
    { action: this.deleteSupplier.bind(this), icon: 'po-icon-delete', label: 'Excluir Fornecedor' }
  ];

  //método para editar
  updateSupplier(row: any) {
    this.openFormPanel('edit', row);
  }

  //método para deleter o fornecedor
  deleteSupplier(row: any) {
    this.openFormPanel('delete', row);
  }

  addSupplier() {
    this.formMode = 'create';
    this.panelTitle = 'Inclusão de Fornecedor';
    this.showFormPanel = true;
    this.selectedSupplierId = '';
    this.selectedSupplierType = '2';
    this.resetFormValues();
  }

  cancelFormPanel() {
    this.showFormPanel = false;
    this.formMode = null;
  }

  submitFormPanel() {
    if (this.formMode === 'create') {
      this.insertSupplier();
      return;
    }

    if (this.formMode === 'edit') {
      this.saveSupplierChanges();
      return;
    }

    if (this.formMode === 'delete') {
      this.confirmDeleteSupplier();
    }
  }

  private openFormPanel(mode: 'edit' | 'delete', row: any) {
    const supplierId = row.code + row.storeId;
    const supplierType = String(row.type || '2');

    this.formMode = mode;
    this.selectedSupplierId = supplierId;
    this.selectedSupplierType = supplierType;
    this.panelTitle = mode === 'edit' ? 'Alteração de Fornecedor' : 'Exclusão de Fornecedor';
    this.showFormPanel = true;

    this.FornecedorFormService
      .getSupplier(supplierId, supplierType)
      .pipe(first())
      .subscribe((supplier: Supplier) => this.fillFormValues(supplier), err => this.poNotification.error(this.getErrorMessage(err)));
  }

  private insertSupplier(): void {
    const supplier = this.buildSupplierFromForm();

    this.FornecedorFormService
      .postNewSupplier(JSON.stringify(supplier))
      .pipe(first())
      .subscribe(() => {
        this.poNotification.success('Fornecedor foi inserido com Sucesso');
        this.updateSupplierList();
        this.cancelFormPanel();
      }, err => this.poNotification.error(this.getErrorMessage(err)));
  }

  private saveSupplierChanges(): void {
    const supplier = this.buildSupplierFromForm();
    const id = this.selectedSupplierId || supplier.code + supplier.storeId;

    this.FornecedorFormService
      .putSupplier(id, JSON.stringify(supplier), this.selectedSupplierType)
      .pipe(first())
      .subscribe(() => {
        this.poNotification.success('Fornecedor alterado com Sucesso');
        this.updateSupplierList();
        this.cancelFormPanel();
      }, err => this.poNotification.error(this.getErrorMessage(err)));
  }

  private confirmDeleteSupplier(): void {
    this.FornecedorListService
      .deleteSupplier(this.selectedSupplierId, this.selectedSupplierType)
      .pipe(first())
      .subscribe(() => {
        this.poNotification.success('Fornecedor excluido com sucesso');
        this.updateSupplierList();
        this.cancelFormPanel();
      }, err => this.poNotification.error(this.getErrorMessage(err)));
  }

  private buildSupplierFromForm(): Supplier {
    const supplier = new Supplier();
    supplier.code = this.supplierValues.code;
    supplier.storeId = this.supplierValues.storeId;
    supplier.name = this.supplierValues.name;
    supplier.shortName = this.supplierValues.shortName;
    supplier.strategicCustomerType = this.supplierValues.strategicCustomerType;
    supplier.entityType = this.supplierValues.entityType;
    supplier.type = this.supplierValues.type;
    supplier.registerSituation = this.supplierValues.registerSituation;
    supplier.address.address = this.supplierValues.address;
    supplier.address.city.cityCode = this.supplierValues.cityCode;
    supplier.address.city.cityDescription = this.supplierValues.cityCode;
    supplier.address.city.cityInternalId = this.supplierValues.cityCode;
    supplier.address.state.stateId = this.supplierValues.stateId;
    supplier.address.state.stateInternalId = this.supplierValues.stateId;

    return supplier;
  }

  private fillFormValues(supplier: Supplier): void {
    this.supplierValues = {
      ...this.supplierValues,
      type: supplier.type,
      code: supplier.code,
      storeId: supplier.storeId,
      shortName: supplier.shortName,
      name: supplier.name,
      strategicCustomerType: supplier.strategicCustomerType,
      entityType: supplier.entityType,
      registerSituation: supplier.registerSituation,
      address: supplier.address?.address || '',
      cityCode: supplier.address?.city?.cityCode || '',
      stateId: supplier.address?.state?.stateId || ''
    };
  }

  private resetFormValues(): void {
    this.supplierValues = {
      type: 2,
      code: '',
      storeId: '',
      shortName: '',
      name: '',
      strategicCustomerType: 'J',
      entityType: 'J',
      number: '',
      address: '',
      zipCode: '',
      stateId: '',
      stateInternalId: '',
      registerSituation: '1',
      stateDescription: '',
      complement: '',
      district: '',
      cityCode: '',
      cityDescription: ''
    };
  }

  private getErrorMessage(err: any): string {
    const backendError = err?.error;

    if (backendError?.errorMessage) {
      try {
        const parsedError = JSON.parse(backendError.errorMessage);
        const messageParts = [
          this.decodeBackendText(parsedError.message),
          this.decodeBackendText(parsedError.detailedMessage)
        ].filter(Boolean);

        if (messageParts.length > 0) {
          return `Erro codigo ${parsedError.code}: ${messageParts.join(' - ')}`;
        }
      } catch {
        return backendError.errorMessage;
      }
    }

    if (typeof backendError === 'string' && backendError.trim()) {
      return backendError;
    }

    if (err?.message) {
      return err.message;
    }

    return 'Nao foi possivel excluir o fornecedor.';
  }

  private decodeBackendText(value: string | undefined): string {
    if (!value) {
      return '';
    }

    try {
      return decodeURIComponent(escape(value)).trim();
    } catch {
      return value.trim();
    }
  }


  constructor(private FornecedorListService: FornecedorListService,
    private FornecedorFormService: FornecedorFormService,
    private poNotification: PoNotificationService) { }

  ngOnInit(): void {
    this.updateSupplierList(); //busca a lista de fornecedores do nosso Api
    this.colunasTable = this.FornecedorListService.getColumns(); //atualiza as colunas que queremos ser listadas em nossa tabela.
  }
  //Metódo responsável por se isncrever no serviço e atualizar a lista de fornecedores
  updateSupplierList(): void {
    this.FornecedorListService.getSupplierList().subscribe(response => {
      this.supplierList = response.items;
    });
  }

}
