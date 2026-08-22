#Include "Protheus.ch"

User Function MbCalcGr()

If Empty(Funname())
    Conout('[MBCALCGR] - Preparando Ambiente')
    MsgRun("Preparando Ambiente...","Calculo de Giros" , { || RPCSetEnv( '01', '01', ,,,, {}) } ) 
Else
    Conout('[MBCALCGR] - Rotina Iniciada pelo '+FunName())
EndIf

//Private aMes := {'202504','202505'}
Private aMes := {SubStr(dtos(date()),1,6)}
Private cMes := ''
Private cQuery := ""
Private cAlias := ""
Private cCampo := ""

Conout('[MBCALCGR] - Processando '+aMes[1])

dbSelectArea('ZZG')

If SubStr(dtos(date()),7)=="01" 
    ZZG->(dbGoTop())
    While !ZZG->(Eof())
        cCampoant := 'ZZG_GIR'+SubStr(dtos(date()-1),5,2)
        RecLock('ZZG',.F.)
        Replace &cCampo With ZZG->ZZG_GIROAT
        Replace ZZG->ZZG_GIROAT With 0
        MsUnlock('ZZG')
        ZZG->(dbSkip())
    EndDo
EndIf

For m := 1 To Len(aMes)
    
    cAlias := ""
    cQuery := "	SELECT FILIAL, PRODUTO, SUM(QTD) QTD FROM ( "
    cquery += "	SELECT D2_FILIAL FILIAL,D2_COD PRODUTO, SUM(D2_QUANT)QTD "
    cquery += "		FROM SD2010 SD2, SF4010 SF4, SB1010 SB1 "
	cquery += "	WHERE D2_FILIAL >= '01' AND SubsTring(D2_EMISSAO,1,6) = '"+aMes[m]+"' "
    cquery += "		AND D2_TES = F4_CODIGO AND F4_FILIAL = D2_FILIAL AND D2_FILIAL = B1_FILIAL AND D2_COD = B1_COD "
	cquery += "	AND D2_TIPO = 'N' AND F4_ESTOQUE = 'S' AND F4_DUPLIC = 'S' "
	cquery += "AND SD2.D_E_L_E_T_ = ' ' AND SB1.D_E_L_E_T_  =' ' AND SF4.D_E_L_E_T_= ' ' "
	cquery += "	AND B1_TIPO IN('PA','RI') "
	cquery += "	GROUP BY D2_FILIAL,D2_COD "
	cquery += "	UNION " 
	cquery += "	SELECT D1_FILIAL FILIAL, D1_COD PRODUTO, SUM(D1_QUANT*-1)QTD "
	cquery += "	FROM SD1010 SD1, SF4010 SF4, SB1010 SB1 "
	cquery += "	WHERE D1_FILIAL >= '01' AND SubsTring(D1_EMISSAO,1,6)= '"+aMes[m]+"' "
	cquery += "	AND D1_TES = F4_CODIGO AND F4_FILIAL = D1_FILIAL AND D1_FILIAL = B1_FILIAL AND D1_COD = B1_COD "
	cquery += "	AND D1_TIPO = 'D' AND F4_ESTOQUE = 'S' AND F4_DUPLIC = 'S' "
	cquery += "	AND SD1.D_E_L_E_T_ = ' ' AND SB1.D_E_L_E_T_  =' ' AND SF4.D_E_L_E_T_= ' ' "
	cquery += "	AND B1_TIPO IN('PA','RI') "
	cquery += "	GROUP BY D1_FILIAL, D1_COD "
	cquery += ")AS RESULT "
	cquery += "GROUP BY FILIAL, PRODUTO"
    cAlias := MpSysOpenQuery(cQuery)
  
    lAtual := aMes[m] == SubStr(dtos(date()),1,6)
    cCampo := If(lAtual,'ZZG_GIROAT','ZZG_GIRO'+SubStr(aMes[m],5))
    
    (dbSelectarea(cAlias))
    While !(calias)->(Eof())
    
        dbSelectArea('ZZG')
        dbSetOrder(1)
        If dbSeek((cAlias)->FILIAL+(cAlias)->PRODUTO)
            RecLock('ZZG',.F.)
        else
            RecLock('ZZG',.T.)
            Conout('[MBCALCGR] - Incluindo produto '+(cAlias)->PRODUTO)
            Replace ZZG->ZZG_FILIAL With (cAlias)->FILIAL
            Replace ZZG->ZZG_COD With (cAlias)->PRODUTO
        endIf
        Replace &cCampo with (cAlias)->QTD
        MsUnlock('ZZG')

        (calias)->(dbSkip())
    EndDo
    (cAlias)->(dbCloseArea())

Next m

Conout('[MBCALCGR] - Finalizada a rotina')
RPCClearEnv()

Return()
