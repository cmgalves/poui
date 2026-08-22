#include 'protheus.ch'
#include 'RPTDEF.ch'

user function SPDNFDANF()
    local cNota      := ParamIXB[1]
    local cSerie     := ParamIXB[2]
    local cChaveNfe  := ParamIXB[3]
	//local cIdEnt	 := ParamIXB[4]
    local cClieFor   := "" // ParamIXB[5]
    local cLoja		 := "" // ParamIXB[6]
    local nIdOrder
    local nStatus   := 5 // Em Separacao

    local oATSVD    := MazzaAts():New()
    local oJson     := JsonObject():New()

    GetIdATS( cNota, cSerie, @cClieFor, @cLoja, @nIdOrder )

    if nIdOrder > 0
        /*cDataNfe := FwTimeStamp(1, SF2->F2_DAUTNFE, SF2->F2_HAUTNFE)
        cDataNfe := Stuff(cDataNfe, 13, 0, ":")
        cDataNfe := Stuff(cDataNfe, 11, 0, ":")
        cDataNfe := Stuff(cDataNfe, 09, 0, " ")
        cDataNfe := Stuff(cDataNfe, 07, 0, "-")
        cDataNfe := Stuff(cDataNfe, 05, 0, "-")*/
        
        oJson['idOrder']            := nIdOrder
        Do Case 
            Case empty(SF2->F2_XEMBARQ)
                nStatus := 5
            Case SF2->F2_XEMBARQ == "T"
                nStatus := 6
            Case SF2->F2_XEMBARQ == "R"
                nStatus := 7
        EndCase
        if nStatus > 0
            oJson['status']             := nStatus
        endif
        oATSVD:setStatusOrder(oJson)
        
        // nao posso enviar o status junto com as informacoes da nf
        FreeObj(oJson)    
        oJson     := JsonObject():New()
        oJson['idOrder']            := nIdOrder
        oJson['invoiceNumber']      := val(alltrim(cNota))
        oJson['invoiceSerie']       := alltrim(cSerie)
        oJson['invoiceDate']        := FwTimeStamp(3, SF2->F2_DAUTNFE, alltrim(SF2->F2_HAUTNFE)+":00")
        oJson['invoiceAccessKey']   := cChaveNfe

        oATSVD:setStatusOrder(oJson)

    endif

    FreeObj(oATSVD)
    FreeObj(oJson)

return nil


Static Function GetIdATS( cNota, cSerie, cClieFor, cLoja, nIdOrder )
    local cAlias := GetNextAlias()
    
    DEFAULT  nIdOrder := 0

    beginSQL Alias cAlias
        select C5_ZIDATS, C5_CLIENTE, C5_LOJACLI
        from %table:SC5%
        where %notdel%
        and C5_FILIAL = %xFilial:SC5%
        and C5_NOTA = %exp:cNota%
        and C5_SERIE = %exp:cSerie%
    endSQL

    if (cAlias)->(!eof())
        nIdOrder := (cAlias)->C5_ZIDATS
        cClieFor := (cAlias)->C5_CLIENTE
        cLoja    := (cAlias)->C5_LOJACLI
    endif

    (cAlias)->(dbCloseArea())

return
