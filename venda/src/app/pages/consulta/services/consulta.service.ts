import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao servi�o
})
export class ConsultaService {

  constructor(private httpClient: HttpClient, private poNotification: PoNotificationService
  ) { }

  getColumns_Emp(): Array<PoTableColumn> {
    return [
      { property: 'M0_CODIGO', label: 'Cod. Empresa', type: 'string' },
      { property: 'M0_NOME', label: 'Empresa', type: 'string' },
    ];
  }
  getColumns_Fil(): Array<PoTableColumn> {
    return [
      { property: 'EMPFIL', label: 'Emp-Fil', type: 'string' },
      { property: 'M0_CODIGO', label: 'Cod. Empresa', type: 'string' },
      { property: 'M0_NOME', label: 'Empresa', type: 'string' },
      { property: 'M0_CODFIL', label: 'Cod. Filial', type: 'string' },
      { property: 'M0_FILIAL', label: 'Filial', type: 'string' },
    ];
  }
  getColunas(): Array<PoTableColumn> {
    return [
      { property: 'EMPRESA', label: 'empresa', type: 'string' },
      { property: 'FILIAL', label: 'filial', type: 'string' },
      { property: 'PREFIXO', label: 'prefixo', type: 'string' },
      { property: 'TITULO', label: 'titulo', type: 'string' },
      { property: 'PARCELA', label: 'parcela', type: 'string' },
      { property: 'TIPO', label: 'tipo', type: 'string' },
      { property: 'BORDERO', label: 'bordero', type: 'string' },
      { property: 'DTBORDERO', label: 'dtBordero', type: 'string' },
      { property: 'EMISSAO', label: 'emissao', type: 'string' },
      { property: 'VENCIMENTO', label: 'vencimento', type: 'string' },
      { property: 'BANCO', label: 'banco', type: 'string' },
      { property: 'AGENCIA', label: 'agencia', type: 'string' },
      { property: 'CONTA', label: 'conta', type: 'string' },
      { property: 'CODCLIENTE', label: 'codCliente', type: 'string' },
      { property: 'LOJA', label: 'loja', type: 'string' },
      { property: 'NOME', label: 'nome', type: 'string' },
      { property: 'VALOR', label: 'valor', type: 'string' },
      { property: 'SITUACAO', label: 'situacao', type: 'string' },
      { property: 'BAIXA', label: 'baixa', type: 'string' },
      { property: 'SALDO', label: 'saldo', type: 'string' },
      { property: 'REGISTRADO', label: 'registrado', type: 'string' },


    ];
  }


  getColumns(): Array<PoTableColumn> {
    return [
      {
        property: 'STATUSOS', label: 'Status OS', type: 'label',
        labels: [
          { value: 'C', color: 'color-08', label: 'Cancelada', textColor: 'white', },
          { value: 'A', color: 'color-10', label: 'Aberta', textColor: 'white', },
          { value: 'F', color: 'color-07', label: 'Fechada', textColor: 'white' },
          { value: 'P', color: 'color-01', label: 'Pendente', textColor: 'white' },
          { value: 'SEMLEGENDA', color: 'color-05', label: 'S/L', textColor: 'black' }
        ]
      },

      {
        property: 'STATUS', label: 'Status Insumo', type: 'label',
        labels: [
          { value: 'ComInsumo', color: 'color-09', textColor: 'white', label: 'Com Insumo' },
          { value: 'SemInsumo', color: 'color-07', textColor: 'white', label: 'Sem Insumo' },
          { value: 'AtrasadacomInsumo', color: 'color-08', textColor: 'white', label: 'Atrasada com Insumo' },
          { value: 'AtrasadasemInsumo', color: 'color-03', textColor: 'white', label: 'Atrasada sem Insumo' },
        ]
      },
      { property: 'TJ_ORDEM', label: 'Ordem', type: 'string' },
      { property: 'TJ_PLANO', label: 'Plano', type: 'string' },
      { property: 'DTORIGI', label: 'Data Origem', type: 'string' },
      { property: 'TJ_XHORAOS', label: 'Hora OS', type: 'string' },
      { property: 'TJ_CODBEM', label: 'Código Bem', type: 'string' },
      { property: 'TJ_SERVICO', label: 'Serviço', type: 'string' },
      { property: 'TJ_CCUSTO', label: 'Centro de Custo', type: 'string' },
      { property: 'TJ_CODAREA', label: 'Código Ýrea', type: 'string' },
      { property: 'TJ_POSCONT', label: 'Posição Contábil', type: 'string' },
      { property: 'TOTAL_MAO_OBRA', label: 'Total Mão de Obra', type: 'string' },
      { property: 'DTULTMA', label: 'Data Última Manutenção', type: 'string' },
      { property: 'TJ_COULTMA', label: 'Código Última Manutenção', type: 'string' },
      { property: 'DTPRINI', label: 'Data Início Prevista', type: 'string' },
      { property: 'TJ_HOPRINI', label: 'Hora Início Prevista', type: 'string' },
      { property: 'DTPRFIM', label: 'Data Fim Prevista', type: 'string' },
      { property: 'TJ_HOPRFIM', label: 'Hora Fim Prevista', type: 'string' },
      { property: 'TJ_TERMINO', label: 'Término', type: 'string' },
      { property: 'TJ_USUARIO', label: 'Usuário', type: 'string' },
      { property: 'TJ_SITUACA', label: 'Situação', type: 'string' },
      { property: 'TJ_SOLICI', label: 'Solicitante', type: 'string' },
      { property: 'TJ_XFILOS', label: 'Filial OS', type: 'string' },
      { property: 'TJ_XCONTAD', label: 'Contador', type: 'string' },
      { property: 'TJ_XSOLIC', label: 'Solicitção', type: 'string' },


    ];
  }


  getColumns_bem(): Array<PoTableColumn> {
    return [
      { property: 'T9_CODBEM', label: 'Cod Bem' },
      { property: 'T9_NOME', label: 'Bem', type: 'string' },
      { property: 'T9_PLACA', label: 'Placa', type: 'string' },
      { property: 'T9_CODTMS', label: 'Cod Tms', type: 'string' },
    ];
  }

  getColumns_BuscaFilial(): Array<PoTableColumn> {
    return [
      { property: 'M0_CODFIL', label: 'Cod. Filial', type: 'string' },
      { property: 'M0_FILIAL', label: 'Filial', type: 'string' }
    ];
  }


  getColumns_BuscaOS(): Array<PoTableColumn> {
    return [
      { property: 'TJ_ORDEM', label: 'Num OS', type: 'string' },
      { property: 'TJ_CODAREA', label: 'Cod Area', type: 'string' },
      { property: 'TJ_XFILOS', label: 'Filial', type: 'string' }
    ];
  }


  getColumns_Familia(): Array<PoTableColumn> {
    return [
      { property: 'T6_CODFAMI', label: 'Cod Familia', type: 'string' },
      { property: 'T6_NOME', label: 'Familia', type: 'string' }
    ];
  }

  getColumns_Modelo(): Array<PoTableColumn> {
    return [
      { property: 'TQR_TIPMOD', label: 'Cod Modelo', type: 'string' },
      { property: 'TQR_DESMOD', label: 'Modelo', type: 'string' }
    ];
  }


  getColumns_Tipo(): Array<PoTableColumn> {
    return [
      { property: 'DUT_TIPVEI', label: 'Cod Tipo', type: 'string' },
      { property: 'DUT_DESCRI', label: 'Tipo Ve�culo', type: 'string' }
    ];
  }

  getColumns_Produto(): Array<PoTableColumn> {
    return [
      { property: 'B1_COD', label: 'Codigo', type: 'string' },
      { property: 'B1_DESC', label: 'Descrição', type: 'string' }
    ];
  }

  getColumns_Usuario(): Array<PoTableColumn> {
    return [
      { property: 'USR_ID', label: 'Codigo', type: 'string' },
      { property: 'USR_CODIGO', label: 'Usuário', type: 'string' },
      { property: 'USR_NOME', label: 'Nome', type: 'string' }

    ];
  }

  getColumns_InsumosPrevistos(): Array<PoTableColumn> {
    return [
      { property: 'TL_PLANO', label: 'Plano', type: 'string' },
      { property: 'TL_TAREFA', label: 'Tarefa', type: 'string' },
      { property: 'TL_TIPOREG', label: 'Tipo Registro', type: 'string' },
      { property: 'TL_CODIGO', label: 'Código', type: 'string' },
      { property: 'TL_CUSTO', label: 'Custo', type: 'number', format: '1.3-5' }, // Supondo que seja um valor numérico
      { property: 'TL_DTINICI', label: 'Data Início', type: 'date' }, // Supondo que seja uma data
      { property: 'TL_HOINICI', label: 'Hora Início', type: 'string' }, // Supondo que seja uma hora
      { property: 'TL_DTFIM', label: 'Data Fim', type: 'date' }, // Supondo que seja uma data
      { property: 'TL_HOFIM', label: 'Hora Fim', type: 'string' }, // Supondo que seja uma hora
      { property: 'TL_NOTFIS', label: 'Nota Fiscal', type: 'string' },
      { property: 'TL_SERIE', label: 'Série', type: 'string' },
      { property: 'TL_FORNEC', label: 'Fornecedor', type: 'string' },
      { property: 'TL_LOJA', label: 'Loja', type: 'string' },
      { property: 'TL_NUMSA', label: 'Número SA', type: 'string' },
      { property: 'TL_ITEMSA', label: 'Item SA', type: 'string' }
    ];
  }


  getColumns_InsumosRealizados(): Array<PoTableColumn> {
    return [
      { property: 'TL_PLANO', label: 'Plano', type: 'string' },
      { property: 'TL_TAREFA', label: 'Tarefa', type: 'string' },
      { property: 'TL_TIPOREG', label: 'Tipo Registro', type: 'string' },
      { property: 'TL_CODIGO', label: 'Código', type: 'string' },
      { property: 'TL_CUSTO', label: 'Custo', type: 'number', format: '1.3-5' }, // Supondo que seja um valor numérico
      { property: 'TL_QUANTID', label: 'Quantidade', type: 'number', format: '1.3-5' },
      { property: 'TL_DTINICI', label: 'Data Início', type: 'date' }, // Supondo que seja uma data
      { property: 'TL_HOINICI', label: 'Hora Início', type: 'string' }, // Supondo que seja uma hora
      { property: 'TL_DTFIM', label: 'Data Fim', type: 'date' }, // Supondo que seja uma data
      { property: 'TL_HOFIM', label: 'Hora Fim', type: 'string' }, // Supondo que seja uma hora
      { property: 'TL_NOTFIS', label: 'Nota Fiscal', type: 'string' },
      { property: 'TL_SERIE', label: 'Série', type: 'string' },
      { property: 'TL_FORNEC', label: 'Fornecedor', type: 'string' },
      { property: 'TL_LOJA', label: 'Loja', type: 'string' },
      { property: 'TL_NUMSA', label: 'Número SA', type: 'string' },
      { property: 'TL_ITEMSA', label: 'Item SA', type: 'string' }
    ];
  }


  getColumns_Abastecimento(): Array<PoTableColumn> {
    return [
      { property: 'TQN_FILIAL', label: 'Filial', type: 'string' },
      { property: 'TQN_NABAST', label: 'Num. Abastecimento', type: 'string' },
      { property: 'TQN_PLACA', label: 'Placa', type: 'string' },
      { property: 'TQN_FROTA', label: 'Frota', type: 'string' },
      { property: 'TQN_POSTO', label: 'Posto', type: 'string' }, // Supondo que seja um valor numérico
      { property: 'TQN_CODCOM', label: 'Cod. Combustivel', type: 'string' }, // Supondo que seja uma data
      { property: 'TQN_NOTFIS', label: 'Nota Fiscal', type: 'string' }, // Supondo que seja uma hora
      { property: 'TQN_DTABAS', label: 'Data Abast.', type: 'date' }, // Supondo que seja uma data
      { property: 'TQN_HRABAS', label: 'Hora Abast', type: 'string' }, // Supondo que seja uma hora
      { property: 'TQN_QUANT', label: 'Quandidade', type: 'number', format: '1.3-5' },
      { property: 'TQN_VALUNI', label: 'Vl. Unit', type: 'number', format: '1.3-5' },
      { property: 'TQN_VALTOT', label: 'Vl Total', type: 'number', format: '1.3-5' },
      { property: 'TQN_HODOM', label: 'Hodrometro', type: 'string' },
      { property: 'TQN_CODMOT', label: 'Cod Motorista', type: 'string' },
      { property: 'TQN_USUARI', label: 'Usuario', type: 'string' },
      { property: 'TQN_DTDIGI', label: 'Data Digit.', type: 'date' },
    ];
  }

}