#Include "RwMake.ch"
#Include "PROTHEUS.ch"
User Function MA650EMP()
Local aArea         := GetArea()
Local _cOP          := SD4->D4_OP
Local _cProdPai     := Posicione('SC2', 1, xFilial('SC2') + SD4->D4_OP, 'C2_PRODUTO')
Local _nQtdOP       := 0
Local _cTipoPai     := Posicione("SB1",1,xFilial("SB1")+_cProdPai,"SB1->B1_TIPO")
Local _cTipoComp    := ""
Local _QB           := Posicione("SB1",1,xFilial("SB1")+_cProdPai,"SB1->B1_QB")
Local _nI           := 0
Local _nEmpPI       := 0
Local _nEmpMP       := 0
Local _nEmpEM       := 0
Local _nQtdMP       := 0
Local _nQtdPI       := 0
Local _nQtdEM       := 0
Local _nQtdMO       := 0
Local xcMens	:=	''
Local xcAsst	:=	'Empenho Divergente'
Local xcMail	:=	'denilson@plasticosmb.com.br'
Local xcCco		:=	''
Local xcPath	:=	''
Local aDel      := 	{}
Local lEnv      := .F.
Local lPerda    := .F.
PRIVATE nEstru      := 0 //Variavél utilizada pela função Estrut
If !SUBSTR(_cProdPai,1,4)$"MSAT"
    DbSelectArea("SC2")
    DbsetOrder(1)
    DbSeek(xFilial("SC2")+_cOP)
    _nQtdOP := SC2->C2_QUANT
    If _cTipoPai $ "PI,PA"
        For _nI := 1 To Len(aCols)
            IF Acols[_nI][len(acols[_nI])]//Linha Deletada
                aadd(aDel,acols[_nI,nPoscod])
            Else
                _cTipoComp  := Posicione("SB1",1,xFilial("SB1")+acols[_nI,nPoscod],"SB1->B1_TIPO")
                If _cTipoComp == "MP"
                    _nEmpMP += acols[_nI,nPosQuant]
                ElseIf _cTipoComp == "PI"
                    _nEmpPI += acols[_nI,nPosQuant]
                ElseIf _cTipoComp == "EM"
                    _nEmpEM += acols[_nI,nPosQuant]
                EndIf
            EndIf
        Next
    endif

    cQuery := " SELECT * "
    cQuery += " FROM " + RetSqlName("SG1") + " SG1 "
    cQuery += " WHERE SG1.G1_FILIAL = '" + xFilial("SG1") + "' "
    cQuery += " AND G1_COD = '" + _cProdPai + "' "
    cQuery += " AND SG1.D_E_L_E_T_  = ' ' "
    cQuery := ChangeQuery(cQuery)
    dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),"QRYSG1",.T.,.F.)      
    DbSelectArea("QRYSG1")
    DbGoTop()
    Do While QRYSG1->(!Eof())
        DbSelectArea("SB1")
        DbSeek(xFilial("SB1")+QRYSG1->G1_COMP,.F.)
        If SB1->B1_TIPO == "MP"
            If QRYSG1->G1_PERDA > 0
                lPerda := .T.
                _nQtdMP += Round(((((QRYSG1->G1_QUANT/_QB)/(100-QRYSG1->G1_PERDA))*100)*_nQtdOP)/_QB,3)
            Else
                _nQtdMP += Round((QRYSG1->G1_QUANT *_nQtdOP)/_QB,3)
            EndIf
        ElseIf SB1->B1_TIPO =="PI"
            _nQtdPI += Round((QRYSG1->G1_QUANT *_nQtdOP)/_QB,3)
        ElseIf SB1->B1_TIPO =="EM"    
            _nQtdEM += Round((QRYSG1->G1_QUANT *_nQtdOP)/_QB,3)
        ElseIf SB1->B1_TIPO =="MO"    
            _nQtdMO := Round((QRYSG1->G1_QUANT *_nQtdOP)/_QB,3)
        EndIf
        QRYSG1->(DbSkip())
    EndDo
    QRYSG1->(dbCloseArea())
    /*
    _cNomeArq := Estrut2(_cProdPai,1,"ESTRUT")
    DbSelectArea("ESTRUT")
    DbGoTop()
    Do While ESTRUT->(!Eof())
        If ESTRUT->NIVEL <= "000001"
            DbSelectArea("SB1")
            DbSeek(xFilial("SB1")+ESTRUT->COMP,.F.)
            If SB1->B1_TIPO == "MP"
                _nQtdMP += Round(ESTRUT->QUANT *_nQtdOP,4)
            ElseIf SB1->B1_TIPO =="PI"
                _nQtdPI += Round(ESTRUT->QUANT *_nQtdOP,4)
            ElseIf SB1->B1_TIPO =="EM"    
                _nQtdEM += Round(ESTRUT->QUANT *_nQtdOP,4)
            ElseIf SB1->B1_TIPO =="MO"    
                _nQtdMO := Round(ESTRUT->QUANT *_nQtdOP,4)
            EndIf
        EndIf
        DbSelectArea("ESTRUT")
        DbSkip()
    EndDo
    FimEstrut2(Nil,_cNomeArq)
    If Select("ESTRUT") > 0
        DbSelectArea("ESTRUT")
        DbCloseArea("ESTRUT")
    EndIf
    */
    xcMens	:=	'<html><head> '
    xcMens	+=	'<meta http-equiv="Content-Language" content="pt-br"> '
    xcMens	+=	'<meta http-equiv="Content-Type" content="text/html; charset=windows-1252"> '
    xcMens	+=	'<title>Empenho divergente</title> '
    xcMens	+=	'</head><body>
    xcMens	+=	'<div style="color: rgb(34, 34, 34); font-family: arial, sans-serif; font-size: 13px; font-style: normal; font-variant: normal; font-weight: normal; letter-spacing: normal; line-height: normal; orphans: auto; text-indent: 0px; text-transform: none; white-space: normal; widows: auto; word-spacing: 0px; -webkit-text-stroke-width: 0px; background-color: rgb(255, 255, 255); text-align: center;"> '
    xcMens	+=	'	<p style="text-align: left;">Ordem de Produção '+_cOP+' com empenho divergente da Estrutura.</p> '
    xcMens	+=	'	<p style="text-align: left;">Qtde MP estrutura: '+Transform(_nQtdMP,"999,999,999.9999")+' Empenho: '+Transform(_nEmpMP,"999,999,999.9999")+'.</p> '
    xcMens	+=	'	<p style="text-align: left;">Qtde PI estrutura: '+Transform(_nQtdPI,"999,999,999.9999")+' Empenho: '+Transform(_nEmpPI,"999,999,999.9999")+'.</p> '
    xcMens	+=	'	<p style="text-align: left;">Qtde EM estrutura: '+Transform(_nQtdEM,"999,999,999.9999")+' Empenho: '+Transform(_nEmpEM,"999,999,999.9999")+'.</p> '
    xcMens	+=	'	<p>&nbsp;</p> '
    If _cTipoPai == "PI"
        xcMens	+=	'	<p style="text-align: left;">Qtde MP X MOD na estrutura: '+Transform(_nQtdMP,"999,999,999.9999")+' MO: '+Transform(_nQtdMO,"999,999,999.9999")+'.</p> '
    EndIf
    xcMens	+=	'	<p>&nbsp;</p> '
    For _nI:=1 To Len(aDel)
        xcMens	+=	'	<p style="text-align: left;">Item Deletado: '+aDel[_nI]+'.</p> '
        xcMens	+=	'	<p>&nbsp;</p> '
    Next
    xcMens	+=	'	<p style="text-align: left;">Atenciosamente, &nbsp;</p> '
    xcMens	+=	'	<p style="text-align: left;">Departamento PCP &nbsp;</p> '
    xcMens	+=	'<p style="text-align: left"> '
    xcMens	+=	'<img border="0" src="http://plasticosmb.com.br/2009/img/mb.gif"></p> '
    xcMens	+=	'</body></html> '

    If Round(_nEmpMP,2) <> Round(_nQtdMP,2) .and. (_nEmpMP - _nQtdMP) > 1
        lEnv := .T.
    ElseIf Round(_nEmpPI,2) <> Round(_nQtdPI,2) .and. (_nEmpPI - _nQtdPI) > 1
        lEnv := .T.
    ElseIf Round(_nEmpEM,2) <> Round(_nQtdEM,2) .and. (_nEmpEM - _nQtdEM) > 1
        lEnv := .T.
    ElseIf Len(aDel)>0
        lEnv := .T.
    Elseif _cTipoPai == "PI" .and. _nEmpMP <> _nQtdMO .and. !lPerda
        lEnv := .T.
    EndIf
    If lEnv
        U_MBEnvMail(xcAsst,xcMail,xcCco,xcMens,xcPath)
    EndIf
    _nEmpPI       := 0
    _nEmpMP       := 0
    _nEmpEM       := 0
    _nQtdMP       := 0
    _nQtdPI       := 0
    _nQtdEM       := 0
    _nQtdMO       := 0
endif
RestArea(aArea)
Return
