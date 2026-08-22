#Include "Protheus.ch"

User Function M410FSQL()

Local aArea := GetArea()
Local cRet := ''
Local cQuery := ""
Local cAlias := GetNextAlias()

If __cUserId == "000427"
    MsgInfo('Filtrados Pedidos Para supervisão Sul (980)')
    Return( " C5_VEND2 ='980   ' " )
EndIf

If __cUserId $ AllTrim(GetMv("MB_FILTPED"))
    nTipo := Aviso("Filtro de Pedidos", "Selecione os Pedidos para visualizacao", { "Todos", "Bloqueados (LB)" }, 2)
    If nTipo == 2
        cRet := " C5_BLQ = '1' .AND. Empty(C5_NOTA) .And. C5_ZSTATUS !='91' " 

        cQuery := "SELECT COUNT(*) PEDIDOS FROM SC5010 SC5 WHERE C5_FILIAL = '01' AND D_E_L_E_T_ = ' ' AND C5_BLQ = '1' AND C5_NOTA = '        ' And C5_ZSTATUS !='91' "
        dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias)
        If !(cAlias)->(Eof())
            nPedidos := (cAlias)->PEDIDOS
        EndIf
        (cAlias)->(dbCloseArea())
        If nPedidos == 0 
            MsgInfo('Sem Pedidos com bloqueio para análise.')
        EndIf

    EndIf
EndIf

RestArea(aArea)

Return(cRet)
