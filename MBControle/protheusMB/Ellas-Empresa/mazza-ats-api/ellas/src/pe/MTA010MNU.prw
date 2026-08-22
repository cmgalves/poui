#INCLUDE "PROTHEUS.CH"
#INCLUDE "FWMVCDEF.CH"

User Function MTA010MNU
    if cEmpAnt == '06'
        aAdd(aRotina,{"Export.ATSVD",;
                        "FWMsgRun( , {|oSay| u_MAtsExpProd(@oSay)}, OemToAnsi('Integração ATSVD'), OemToAnsi('Processando integração de produtos...'))",;
                        MODEL_OPERATION_VIEW,;
                        0})
        aAdd(aRotina,{"Atu.Sld.Estoq.ATSVD",;
                        "FWMsgRun( , {|oSay| u_MAtsUpdEst(@oSay)}, OemToAnsi('Integração ATSVD'), OemToAnsi('Atualizando saldos em estoque ...'))",;
                        MODEL_OPERATION_VIEW,;
                        0})
    endif
Return
