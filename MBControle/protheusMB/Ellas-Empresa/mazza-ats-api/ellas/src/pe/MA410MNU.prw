#include 'protheus.ch'
#include 'parmtype.ch'

user function MA410MNU()

aAdd(aRotina,{ 'Import.ATSVD' ,"FWMsgRun(,{|oSay| u_MAtsImpPed(@oSay) },OemToAnsi('Integração ATSVD'), OemToAnsi('Processando integração de pedidos...'))",0,3,0 ,NIL} )
aAdd(aRotina,{ 'Rel.Fila ATSVD' ,"FWMsgRun(,{|oSay| u_MAtsRepQueue(1) },OemToAnsi('Integração ATSVD'), OemToAnsi('Fila de processamento ATSVD...'))",0,3,0 ,NIL} )
//aAdd(aRotina,{ 'Obter Dados ATSVD' ,"FWMsgRun(,{|oSay| u_MAtsLogPed() },OemToAnsi('Integração ATSVD'), OemToAnsi('Obtendo dados do pedido...'))",0,3,0 ,NIL} )
Return()
