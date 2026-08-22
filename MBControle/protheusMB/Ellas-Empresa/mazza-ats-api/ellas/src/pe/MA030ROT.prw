#INCLUDE "PROTHEUS.CH"
#INCLUDE "FWMVCDEF.CH"
User Function MA030ROT()
Local aRotina := {}
//----------------------------------------------------------------------------------------------------------
// [n][1] - Nome da Funcionalidade
// [n][2] - Função de Usuário
// [n][3] - Operação (1-Pesquisa; 2-Visualização; 3-Inclusão; 4-Alteração; 5-Exclusão)
// [n][4] - Acesso relacionado a rotina, se esta posição não for informada nenhum acesso será validado
//----------------------------------------------------------------------------------------------------------
if cEmpAnt == '06'
    aAdd(aRotina,{"Import.ATSVD","FWMsgRun( , {|| u_MAtsImpCli()}, OemToAnsi('Integração ATSVD'), OemToAnsi('Processando integração...'))",MODEL_OPERATION_VIEW,0})
    aAdd(aRotina,{"Rel.Fila ATSVD","FWMsgRun( , {|| u_MAtsRepQueue(2)}, OemToAnsi('Integração ATSVD'), OemToAnsi('Fila de processamento ATSVD...'))",MODEL_OPERATION_VIEW,0})
endif

Return( aRotina )
