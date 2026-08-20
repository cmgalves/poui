import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { PoDynamicFormField, PoNotificationService } from '@po-ui/ng-components';
import { EnderecoFormService } from '../a_services/endereco-form.service';

@Component({
  selector: 'app-endereco-form',
  templateUrl: './endereco-form.component.html',
  styleUrls: ['./endereco-form.component.css']
})
export class EnderecoFormComponent implements OnInit {

  title = 'Incluir Endereço';
  isEdit = false;
  enderecoFilial = '';
  enderecoId = '';

  enderecoValues: any = {};

  fields: Array<PoDynamicFormField> = [
    { property: 'ZED_FILIAL', label: 'Filial', required: true, divider: 'Dados do Endereço' },
    { property: 'ZED_FIL', label: 'Fil(ZED_FIL)', required: false },
    { property: 'ZED_LOCAL', label: 'Local (Armazém)', required: true },
    { property: 'ZED_ENDERE', label: 'Endereço', required: true },
    { property: 'ZED_PRODUT', label: 'Produto' },
    { property: 'ZED_LOTECT', label: 'Lote CT' },
    { property: 'ZED_DTVALI', label: 'Data Validade', type: 'date' },
    { property: 'ZED_SALDO', label: 'Saldo', type: 'number' },
    { property: 'ZED_FORNEC', label: 'Fornecedor', divider: 'Detalhes Adicionais' },
    { property: 'ZED_LOJA', label: 'Loja', maxLength: 2 },
    { property: 'ZED_AMARRA', label: 'Amarração' },
    { property: 'ZED_CODBAR', label: 'Cód. Barras' },
    { property: 'ZED_REQUDI', label: 'Requ. UDI' },
    { property: 'ZED_NUMATU', label: 'Núm. Atu.', type: 'number' },
    { property: 'ZED_CODUDI', label: 'Cód. UDI' }
  ];

  constructor(
    private formService: EnderecoFormService,
    private route: ActivatedRoute,
    private router: Router,
    private poNotification: PoNotificationService
  ) { }

  ngOnInit(): void {
    this.enderecoId = this.route.snapshot.paramMap.get('id') || '';
    this.enderecoFilial = this.route.snapshot.paramMap.get('filial') || '';

    if (this.enderecoId) {
      if (this.enderecoFilial === ' ') this.enderecoFilial = ''; // Handle default empty params
      this.isEdit = true;
      this.title = 'Alterar Endereço';
      this.loadEndereco();
    }
  }

  loadEndereco() {
    this.formService.getEndereco(this.enderecoFilial, this.enderecoId).subscribe((res: any) => {
      const data = Array.isArray(res) ? res : (res.data || res.items || []);
      if (data.length > 0) {
        // Find by endereco id
        const found = data.find((e: any) => String(e.ZED_ENDERE).trim() === String(this.enderecoId).trim()) || data[0];
        this.enderecoValues = found;
      }
    }, err => {
      this.poNotification.error('Erro ao buscar dados do endereço.');
    });
  }

  save() {
    if (this.isEdit) {
      this.formService.putEndereco(JSON.stringify(this.enderecoValues)).subscribe(() => {
        this.poNotification.success('Endereço alterado com sucesso!');
        this.router.navigate(['/endereco']);
      }, err => this.poNotification.error('Erro na alteração.'));
    } else {
      this.formService.postNewEndereco(JSON.stringify(this.enderecoValues)).subscribe(() => {
        this.poNotification.success('Endereço incluído com sucesso!');
        this.router.navigate(['/endereco']);
      }, err => this.poNotification.error('Erro na inclusão.'));
    }
  }

  cancel() {
    this.router.navigate(['/endereco']);
  }
}
