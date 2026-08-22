#INCLUDE 'PROTHEUS.CH'
#INCLUDE 'XMLXFUN.CH'
#INCLUDE 'RWMAKE.CH'
#INCLUDE 'TOPCONN.CH'
#INCLUDE 'TBICONN.CH'

User Function M410STTS()

	Local nOper := PARAMIXB[1]

	/* 3 - Inclusão | 4 - Alteração | 5 - Exclusão | 6 - Cópia | 7 - Devolução de Compras */
	Local aArea	 := GetArea()
	Local tpOper := '01 04 09 12 05'
	Local xaRet  :=	{}

	Local cDestEma := ''

	IF cEmpAnt != '01'
		Return()
	EndIF

	//Wheber - 13/03/2025 -- Tratando para avaliar registros SC9
	VldSC9(SC5->C5_NUM)

	IF !(Alltrim(SC5->C5_ZZTPOPE) $ tpOper)
		Reclock('SC5',.F.)
		SC5->C5_ZZCDBLQ	:=''
		SC5->C5_BLQ 	:= ''

		SC5->(MsUnlock())

		Return
	EndIF

	IF INCLUI .OR. ALTERA
		IF AllTrim(SC5->C5_VEND1) == '133' .OR. AllTrim(SC5->C5_VEND1) == '167' .OR. AllTrim(SC5->C5_VEND1) == '739'

				IF fPed001(SC5->C5_FILIAL + SC5->C5_NUM)
					RecLock('SC5',.F.)		
					Replace SC5->C5_BLQ 	With '1'
					Replace SC5->C5_ZSTATUS With '90'

					MsUnlock('SC5')
					
					DBSelectArea('ZB8')
					RecLock('ZB8',.T.)
					Replace ZB8->ZB8_FILIAL  With xFilial('ZB8')
					Replace ZB8->ZB8_NUM 	 With SC5->C5_NUM
					Replace ZB8->ZB8_DATA 	 With Date()
					Replace ZB8->ZB8_HORA 	 With Time()
					Replace ZB8->ZB8_RESPONS With 'ERP'
					Replace ZB8->ZB8_MSG 	 With 'PEDIDO BLOQUEADO (ANALISE DIRETORIA)'
					Replace ZB8->ZB8_DEST 	 With '90'
					MsUnlock('ZB8')

					cDestEma := 'dir02@plasticosmb.com.br;comercial01@plasticosmb.com.br;tic02@plasticosmb.com.br'

					cMsg := '<p align="center"><font face="arial" size="5">Pedido Bloqueado Automaticamente - Representante (133/167/739)</font></p>'

					cMsg += '<br><table width="100%" height="234" border="0">'
					cMsg += "<tbody>"
					cMsg += "<tr>"

					cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b> Data/Hora Recebimento</b></font></td>'
					cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">' + DTOC(DATE()) + " - " + TIME() + "</font></td></tr>"

					cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b> RC</b></font></td>'
					cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">' + AllTrim(SC5->C5_VEND1) + " - " + RETFIELD("SA3",1,XFILIAL("SA3") + SC5->C5_VEND1,"A3_NOME")+"</font></td></tr>"

					cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b> Cliente</b></font></td>'
					cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">' + SC5->C5_CLIENT + "/" + SC5->C5_LOJACLI + "</font></td></tr>"

					cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b> Razão Social</b></font></td>'
					cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">' + SA1->A1_NOME + "</font></td></tr>"

					cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b> Nome Fantasia</b></font></td>'
					cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">' + SA1->A1_NREDUZ + "</font></td></tr>"

					cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b> Pedido Totvs</b></font></td>'
					cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">' + SC5->C5_NUM + "</font></td></tr>"

					cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b> Status do Pedido</b></font></td>'
					cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">' + SC5->C5_ZSTATUS + " - Bloqueado Análise Diretoria" + "</font></td></tr>" 

					cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b> Desconto Médio</b></font></td>'
					cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">' + StrTran(Transform(SC5->C5_XPERDES, "@E 999.99"), ".", ",") + " %" + "</font></td></tr>" 

					cMsg += '<tr><td bgcolor="#A52A2A" width="144"><font face="arial" color="#FFFFFF"><b> Total do Pedido</b></font></td>'
					cMsg += '<td bgcolor="#F0F0F0" width="508"><font face="arial">' + "R$ " + StrTran(Transform(SC5->C5_ZTOTPED, "@E 999,999,999.99"), ".", ",") + " Reais" + "</font></td></tr></table>" 

					U_MBEnvMail('Bloqueio Automático de Pedido TOTVS - [Pedido ' + SC5->C5_NUM + '] - [Representante ' + AllTrim(SC5->C5_VEND1) + '] ',cDestEma,'',cMsg,'',.F.,'')

				EndIF
		EndIF
	EndIF

	xaRet := TCSPEXEC("sp_cubagemItens", SC5->C5_NUM)

	xfBlqDesc()

	FWMsgRun(, {|| AvlPrazo()     }, "Validando Pedido " + SC5->C5_NUM, "Validando Prazo Médio..")
	FWMsgRun(, {|| U_MbCalComis() }, "Validando Pedido " + SC5->C5_NUM, "Validando Comissoes...")
	FWMsgRun(, {|| RefazCuba()    }, "Validando Pedido " + SC5->C5_NUM, "Calculando Volumes e cubagem...")

	Processa({|| u_xRecalMc(SC5->C5_FILIAL, SC5->C5_NUM)},"Validação de Valores","Revalidando Valores e Margens do pedido...")

	//Refazendo Volumes...
	RecLock('SC5',.F.)
	Replace SC5->C5_VOLUME1 With U_MBCALCVOL(SC5->C5_NUM, SC5->C5_FILIAL)
	//Replace SC5->C5_ZZCUBA With U_MBCALCUB(cProduto,nQuant,lTampa,lVolume)

	cQryComis:= "SELECT ROUND((SUM((C6_VALOR*(C6_COMIS1/100)))/SUM(C6_VALOR))*100,2) COMIS FROM SC6010 SC6 WHERE C6_FILIAL = '"+SC5->C5_FILIAL+"' AND C6_NUM = '"+SC5->C5_NUM+"' AND SC6.D_E_L_E_T_ = ' ' "
	cAliasCom   := MpSysOpenQuery(cQryComis)
	If !(caliasCom)->(Eof())
		SC5->C5_COMIS1 := (cAliascom)->COMIS
	EndIf
	(cAliasCom)->(dbCloseArea())

	MsUnLock('SC5')

	RestArea(aArea)

return()


static function xfBlqDesc()
	local xnMaxDesc	:=	0
	local xcObs		:=	''
	local xcSts		:=	''

	dbSelectArea('PAC')
	PAC->(DbSetOrder(1)) //PAC_FILIAL, PAC_TABELA, PAC_CHAVE, R_E_C_N_O_, D_E_L_E_T_

	dbSelectArea('SA3')
	SA3->(DbSetOrder(1)) //PAC_FILIAL, PAC_TABELA, PAC_CHAVE, R_E_C_N_O_, D_E_L_E_T_

	dbSelectArea('SA1')
	SA1->(DbSetOrder(1)) //A1_FILIAL, A1_COD, A1_LOJA, R_E_C_N_O_, D_E_L_E_T_

	PAC->(dbSeek(xFilial('PAC') + '16' + RIGHT(alltrim(SC5->C5_XCIDADE),2)))

	do while !PAC->(EOF()) .AND. RIGHT(alltrim(SC5->C5_XCIDADE),2) == alltrim(PAC->PAC_CHAVE)
		if SC5->C5_FRETEMB $ alltrim(PAC->PAC_TXT02)
			xnMaxDesc	:=	val(AllTrim(PAC->PAC_TXT03))
			exit
		endif
		PAC->(dbskip())
	enddo

	Reclock("SC5",.F.)

	if ALLTRIM(SC5->C5_VEND1) == '133'
		SC5->C5_ZZCDBLQ	:=	'04'
		SC5->C5_BLQ := '4'
		xcObs	:=	'Bloq Pedidos Gabi'
		xcSts	:=	'8'
	elseif ALLTRIM(SC5->C5_VEND1) == '315' .AND. C5_XRESULT < 12
		SC5->C5_ZZCDBLQ	:=	'04'
		SC5->C5_BLQ := '4'
		xcObs	:=	'Bloq Pedidos Gervasi'
		xcSts	:=	'8'
	elseif ALLTRIM(SC5->C5_TIPO) == 'B'
		SC5->C5_ZZCDBLQ	:=	'00'
		SC5->C5_BLQ := ' '
		SC5->C5_LIBEROK := 'S'
	else
		if SC5->C5_ZZTPOPE == '04'
			SC5->C5_ZZCDBLQ	:=	'03'
			SC5->C5_BLQ := '3'
			xcObs	:=	'Bloq Bonificacao'
			xcSts	:=	'B'
		else
			SA3->(dbSeek(xFilial('SA3') + SC5->C5_VEND1))

			if SC5->C5_XPERDES  >= xnMaxDesc .OR. SA3->A3_XDESCON < SC5->C5_XPERDES
				SC5->C5_ZZCDBLQ	:=	'04'
				SC5->C5_BLQ := '4'
				xcObs	:=	'Desconto Maior que Permitido'
				xcSts	:=	'8'
			else
				SC5->C5_ZZCDBLQ	:=	'00'
				SC5->C5_BLQ := ''
				xcObs	:=	'Abertura, Automatico Protheus'
				xcSts	:=	'0'
			endif
		endif
	endif
	// endif
	SC5->C5_XCARGA := ''
	SC5->(MsUnlock())

	if xcSts $ '8|B|'
		xaRet := TCSPEXEC("sp_Inclui_Status_Pedido", SC5->C5_NUM, xcSts, 'Z', 'prtheu', xcObs, 'OK')
	elseif xcSts == '0'
		xaRet := TCSPEXEC("sp_Inclui_Status_Pedido", SC5->C5_NUM, xcSts, 'Z', 'prtheu', xcObs, 'OK')
	else
		xaRet := TCSPEXEC("sp_Inclui_Status_Pedido", SC5->C5_NUM, SC5->C5_XSTATUS, 'y', 'PROTHE', xcObs, 'OK')
	endif
	TCRefresh( 'PA3' )

return

Static Function RefazCuba()

Local nCubaPv := 0
Local aArea := GetArea()
dbSelectArea('SC6')
dbSetOrder(1)

If dbSeek(SC5->C5_FILIAL+SC5->C5_NUM)
	While !SC6->(Eof()) .And. SC6->C6_FILIAL+SC6->C6_NUM == SC5->C5_FILIAL+SC5->C5_NUM
		nCubaPv += Round(U_MBCALCUB(SC6->C6_PRODUTO,SC6->C6_QTDVEN,.T.),2)
		SC6->(dbSkip())
	EndDo
EndIf

dbSelectArea('SC5')
RecLock('SC5',.F.)
Replace SC5->C5_ZZCUBA With nCubaPv
MsUnlock('SC5')

RestArea(aArea)
Return()

Static Function fPed001(cSeekSC5)

Local lRet := .F.

Local cQuery := ""
Local cAlias := ""
Local aArea := GetArea()

cQuery := "SELECT COUNT(*) REGS FROM SC6010 SC6 WITH (NOLOCK) WHERE C6_FILIAL+C6_NUM ='"+cSeekSC5+"' AND D_E_L_E_T_ = ' ' AND C6_ZTABELA ='001' "
cAlias := MpSysOpenQuery(cQuery) 
If !(calias)->(Eof())
	lRet := (cAlias)->REGS > 0
EndIf
(calias)->(dbCloseArea())
RestArea(aArea)

Return(lRet)

Static Function AvlPrazo()

If lAltPrz
	
	RecLock('SC5',.F.)		
	Replace SC5->C5_BLQ With '1'
	Replace SC5->C5_ZSTATUS With '90'
	MsUnlock('SC5')
    M->C5_BLQ := '1'
    M->C5_ZSTATUS := '90'

EndIf

Return()


Static Function VldSC9(cNumPv)

Local aArea := GetArea()
Local cAlias := GetNextAlias()
Local cQuery := ""
Local cUPDSC9 := ""

 //APAGAR SC9 do pedido que esteja com carga vazia, antes de gerar novamente para evitar duplicidade da SC9 ou de qtde
cUPDSC9 := " UPDATE "+RetSqlName("SC9")+" "
cUPDSC9 += " SET D_E_L_E_T_ = '*', C9_NUMSERI = 'M410STTS', C9_BLINF ='"+FwGetUserName(RetCodUsr())+"' "
cUPDSC9 += " R_E_C_D_E_L_ = R_E_C_N_O_ "
cUPDSC9 += " WHERE "
cUPDSC9 += " C9_FILIAL = '"+xFilial("SC9")+"' "
cUPDSC9 += " AND C9_PEDIDO = '" + cNumPv + "' "
cUPDSC9 += " AND C9_NFISCAL = '' "
cUPDSC9 += " AND C9_CARGA = '' "
cUPDSC9 += " AND D_E_L_E_T_ = '' "

If (TcSqlExec(cUPDSC9) < 0)
    MsgAlert := "Falha no UPD SC9 - TCSQLError(): " + TCSQLError()
EndIf

RestArea(aArea)

Return()
