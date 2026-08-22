#Include "TOTVS.ch"
#Include "FWMVCDEF.ch"

user function ITEM()
    local aParam := PARAMIXB
    local oATSVD

    if ( aParam != Nil) .and. aParam[2] == 'MODELCOMMITNTTS'  .and. ALLTRIM(SB1->B1_TIPO) == "ME" .AND. ;
        Aviso("Int.Prod.ATSVD", "Produto tipo ME são integrados com a platadorma Mazza ATSVD.",{"Confirmar","Cancelar"},3 ) == 1
        oATSVD    := MazzaAts():New()
        oATSVD:setProduto( SB1->(Recno()) )
        oATSVD:setEstoque( SB1->(Recno()) )

        FreeObj(oATSVD)
    endif 

return .T.
