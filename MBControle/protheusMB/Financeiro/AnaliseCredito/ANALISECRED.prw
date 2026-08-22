#Include "Protheus.ch"
#Include "TopConn.ch"

#Define ENTER Chr(13) + Chr (10)

/*/{Protheus.doc} ANALISECRED
Função Analise de creditos especifico Plasticos MB
@author Bruno Z
/*/

User Function ANALISECRED(cGetNum,lStart,lForceSerasa)

	Private cGrpVen := ""
	Private oDlgForm
	Private oGrpForm
	Private oGetForm
	Private oGrpAco
	Private oBtnExec

	Private nJanLarg := 400
	Private nJanAltu := 120
	Private nJanMeio := ((nJanLarg)/2)/2
	Private nTamBtn  := 048
	Private nLimitCre := 0
	Private lSerasa	:= .F.
	Private cClient := ""
	Private cLojaCli := ""
	Private nValPed   := 0
	Private cReturn := ""
	Private lRet := .T.
	Private lLimit := .F.
	Private aReturn := {}
	Private nTotPed := 0
	Private nTitVenc := 0
	Private nValPedAberto := 0
	Private nValTitAberto := 0
	Private nSldVencto	:= 0

	Default cGetNum := SPACE(TamSx3("C5_NUM")[1])
	Default lStart := .F.
	Default lForceSerasa := .F.
	Conout('[Debug] - AnaliseCredito '+SC5->C5_NUM)

	If FunName() =="RPC"
		cFilPv := SC5->C5_FILIAL
	Else
		cFilPv := FWxFilial('SC5')
	EndIf

	If empty(cGetNum)
		DEFINE MSDIALOG oDlgForm TITLE "Informe o numero do pedido para avaliação de crédito" FROM 000, 000  TO nJanAltu, nJanLarg COLORS 0, 16777215 PIXEL

		@ 003, 003  GROUP oGrpForm TO 30, (nJanLarg/2)-1        PROMPT "Pedido: " OF oDlgForm COLOR 0, 16777215 PIXEL
		@ 010, 006  MSGET oGetForm VAR cGetNum SIZE (nJanLarg/2)-9, 013 OF oDlgForm COLORS 0, 16777215 PIXEL

		@ (nJanAltu/2)-30, 003 GROUP oGrpAco TO (nJanAltu/2)-3, (nJanLarg/2)-1 PROMPT "Ações: " OF oDlgForm COLOR 0, 16777215 PIXEL
		@ (nJanAltu/2)-24, nJanMeio - (nTamBtn/2) BUTTON oBtnExec PROMPT "Avaliar" SIZE nTamBtn, 018 OF oDlgForm ACTION(getInfo(cGetNum,lStart,lForceSerasa)) PIXEL

		ACTIVATE MSDIALOG oDlgForm CENTERED
	else
		getInfo(cGetNum,lStart,lForceSerasa)
	EndIf

	DbSelectArea('SC5')
	SC5->(DbSetOrder(1))

	If SC5->(DbSeek( cFilPv + cGetNum))
		Reclock("SC5",.F.)
		SC5->C5_ZSERASA := aReturn[2]
		MSUNLOCK()
		GravaRet(cGetNum,aReturn[2])
	EndIf

		If !lStart
		MostraErro()
		/*nLimitCre := 0
		lSerasa	:= .F.
		cClient := ""
		cLojaCli := ""
		nValPed   := 0
		cReturn := ""
		lRet := .T.
		lLimit := .F.
		aReturn := {}
		nTotPed := 0
		cGrpVen := ""
		nTitVenc := 0
		nValPedAberto := 0
		nValTitAberto := 0
		nSldVencto	:= 0*/
	EndIf
Conout('[Debug] - AnaliseCredito Retorno '+SC5->C5_NUM)
Return aReturn

Static Function getInfo(cNumPed,lStart,lForceSerasa)

	lSerasa	:= .F.
	zTotPed(cNumPed,lForceSerasa)

	aReturn:= {}
	AADD( aReturn, lRet )
	AADD( aReturn, cReturn )
	If !lStart
		oDlgForm:end()
	EndIf

Return

Static Function zTotPed(cNumPed,lForceSerasa)
	Local aArea     := GetArea()
	Local aAreaC5   := SC5->(GetArea())
	Local aAreaB1   := SC6->(GetArea())
	Local aAreaC6   := SB1->(GetArea())
	Local cQryIte   := ""
	Local nNritem   := 0



	cQryIte := " SELECT "
	cQryIte += "    C6_ITEM, "
	cQryIte += "    C6_PRODUTO "
	cQryIte += " FROM "
	cQryIte += "    "+RetSQLName('SC6')+" SC6 "
	cQryIte += "    LEFT JOIN "+RetSQLName('SB1')+" SB1 ON ( "
	cQryIte += "        B1_FILIAL = '"+FWxFilial('SB1')+"' "
	cQryIte += "        AND B1_COD = SC6.C6_PRODUTO "
	cQryIte += "        AND SB1.D_E_L_E_T_ = ' ' "
	cQryIte += "    ) "
	cQryIte += " WHERE "
	cQryIte += "    C6_FILIAL = '"+FWxFilial('SC6')+"' "
	cQryIte += "    AND C6_NUM = '"+cNumPed+"' "
	cQryIte += "    AND SC6.D_E_L_E_T_ = ' ' "
	cQryIte += " ORDER BY "
	cQryIte += "    C6_ITEM "
	cQryIte := ChangeQuery(cQryIte)
	TCQuery cQryIte New Alias "QRY_ITE"

	DbSelectArea('SC5')
	SC5->(DbSetOrder(1))
	If SC5->(DbSeek(FWxFilial('SC5') + cNumPed))
		If SC5->C5_CONDPAG <> '001' .and. SC5->C5_CONDPAG <> '188' .and. SC5->C5_CONDPAG <> '999' .AND. C5_ZZTPOPE <> '04'
			cClient := SC5->C5_CLIENTE
			cLojaCli :=  SC5->C5_LOJACLI

			nLimitCre	:= BuscaLimit(cClient,	cLojaCli)

			AutoGrLog(SC5->C5_CLIENTE+" / "+SC5->C5_LOJACLI +" - "+SA1->A1_CGC+" - "+ALLTRIM(SA1->A1_NOME)+" - "+SC5->C5_NUM+" - " +DTOC(SC5->C5_EMISSAO))
			cReturn += SC5->C5_CLIENTE+" / "+SC5->C5_LOJACLI +" - "+SA1->A1_CGC+" - "+ALLTRIM(SA1->A1_NOME)+" - "+SC5->C5_NUM+" - " +DTOC(SC5->C5_EMISSAO) +ENTER
			
			nTitVenc	:= BuscVctoSe1(cClient,	cLojaCli)

			If VendaVist(cClient,	cLojaCli)
				AutoGrLog("Cliente com fundação menor que 1 ano <--- VERIFICAR!!!")
				cReturn += "Cliente com fundação menor que 1 ano <--- VERIFICAR!!!"+ENTER
				lRet := .F.
			else
				AutoGrLog("Cliente com fundação menor que 1 ano - OK")
				cReturn += "Cliente com fundação menor que 1 ano - OK"+ENTER
			EndIf

			If BuscHistSe1(cClient,	cLojaCli)
				lRet := .F.
			EndIf

			MaFisIni(cClient,;                    // 1-Codigo Cliente/Fornecedor
			cLojaCli,;                    // 2-Loja do Cliente/Fornecedor
			IIf(SC5->C5_TIPO$'DB',"F","C"),;               // 3-C:Cliente , F:Fornecedor
			SC5->C5_TIPO,;                                // 4-Tipo da NF
			SC5->C5_TIPOCLI,;                           // 5-Tipo do Cliente/Fornecedor
			MaFisRelImp("MT100",{"SF2","SD2"}),;        // 6-Relacao de Impostos que suportados no arquivo
			,;                                               // 7-Tipo de complemento
			,;                                            // 8-Permite Incluir Impostos no Rodape .T./.F.
			"SB1",;                                        // 9-Alias do Cadastro de Produtos - ("SBI" P/ Front Loja)
			"MATA461")                                    // 10-Nome da rotina que esta utilizando a funcao

			//Pega o total de itens
			QRY_ITE->(DbGoTop())
			While ! QRY_ITE->(EoF())
				nNritem++
				QRY_ITE->(DbSkip())
			EndDo
			//Preenchendo o valor total
			QRY_ITE->(DbGoTop())
			nTotIPI := 0
			While ! QRY_ITE->(EoF())
				//Pega os tratamentos de impostos
				SB1->(DbSeek(FWxFilial("SB1")+QRY_ITE->C6_PRODUTO))
				SC6->(DbSeek(FWxFilial("SC6")+cNumPed+QRY_ITE->C6_ITEM))

				MaFisAdd(    SC6->C6_PRODUTO,;                     // 1-Codigo do Produto                 ( Obrigatorio )
				SC6->C6_TES,;                         // 2-Codigo do TES                     ( Opcional )
				SC6->C6_QTDVEN,;                      // 3-Quantidade                     ( Obrigatorio )
				SC6->C6_PRCVEN,;                      // 4-Preco Unitario                 ( Obrigatorio )
				SC6->C6_VALDESC,;                    // 5 desconto
				SC6->C6_NFORI,;                     // 6-Numero da NF Original             ( Devolucao/Benef )
				SC6->C6_SERIORI,;                    // 7-Serie da NF Original             ( Devolucao/Benef )
				0,;                                    // 8-RecNo da NF Original no arq SD1/SD2
				SC5->C5_FRETE/nNritem,;                // 9-Valor do Frete do Item         ( Opcional )
				SC5->C5_DESPESA/nNritem,;            // 10-Valor da Despesa do item         ( Opcional )
				SC5->C5_SEGURO/nNritem,;            // 11-Valor do Seguro do item         ( Opcional )
				0,;                                    // 12-Valor do Frete Autonomo         ( Opcional )
				SC6->C6_VALOR,;                     // 13-Valor da Mercadoria             ( Obrigatorio )
				0,;                                    // 14-Valor da Embalagem             ( Opcional )
				0,;                                     // 15-RecNo do SB1
				0)                                     // 16-RecNo do SF4

				//nItem++
				QRY_ITE->(DbSkip())
			EndDo

			//Pegando totais
			nTotIPI   := MaFisRet(,'NF_VALIPI')
			nTotICM   := MaFisRet(,'NF_VALICM')
			nTotNF    := MaFisRet(,'NF_TOTAL')
			nTotFrete := MaFisRet(,'NF_FRETE')
			nTotISS   := MaFisRet(,'NF_VALISS')

			QRY_ITE->(DbCloseArea())
			MaFisEnd()

			//Atualiza o retorno
			nValPed := nTotNF //+ nTotIPI + nTotFrete + nTotISS
			//busca pedidos em aberto
			nValPedAberto := BuscaPedAb(cClient, cLojaCli)

			nValTitAberto := BuscSldSe1(cClient, cLojaCli)

			nTotPed	:= nValPed + nValPedAberto + nValTitAberto
			If nLimitCre < nTotPed
				AutoGrLog("Limite de credito atingido <--- VERIFICAR!!!")
				cReturn += "Limite de credito atingido <--- VERIFICAR!!!"+ENTER
				If lRet
					lLimit := .T.
					lRet:= .F.
				EndIf
			else
				AutoGrLog("Limite de credito atingido - OK")
				cReturn += "Limite de credito atingido - OK"+ENTER
			EndIf

			nUltCompra	:= BuscaUltComp(cClient,	cLojaCli)


			RestArea(aAreaC6)
			RestArea(aAreaB1)
			RestArea(aAreaC5)
			RestArea(aArea)

			If lSerasa .or. (lLimit .and. empty(cGrpVen)) .or. (lForceSerasa .and. empty(cGrpVen))
				DbSelectArea("SZQ")
				SZQ->(DbSetOrder(3))
				If SZQ->(DbSeek(FWxFilial("SZQ")+substr(alltrim(SA1->A1_CGC),1,8)))
					If lForceSerasa 
						If MsgYesNo("Já existe uma consulta ao SERASA para esse cliente, deseja forçar uma nova consulta? ")
							RecLock("SZQ",.F.)  
							SZQ->(dbDelete())  
							SZQ->(MsUnlock())
							U_PostSerasa(cClient, cLojaCli,SA1->A1_CGC)
							RetInfoSerasa(2,substr(alltrim(SA1->A1_CGC),1,8))
						Else 
							RetInfoSerasa(2,substr(alltrim(SA1->A1_CGC),1,8))
						EndIf
					Else
						If QtdDias(cClient)
							RetInfoSerasa(1,substr(alltrim(SA1->A1_CGC),1,8))
						Else
							RecLock("SZQ",.F.)  
							SZQ->(dbDelete())  
							SZQ->(MsUnlock())
							U_PostSerasa(cClient, cLojaCli,SA1->A1_CGC)
							RetInfoSerasa(2,substr(alltrim(SA1->A1_CGC),1,8))
						EndIf
					EndIf
				Else
					U_PostSerasa(cClient, cLojaCli,SA1->A1_CGC)
					RetInfoSerasa(2,substr(alltrim(SA1->A1_CGC),1,8))
				EndIf
			EndIf

			iF !lRet
				AutoGrLog("		Pedido de vendas BLOQUEADO <--- VERIFICAR!!!")
				cReturn += "Pedido de vendas BLOQUEADO <--- VERIFICAR!!!" +ENTER
			ELSE
				AutoGrLog("		Pedido de vendas LIBERADO - OK!!!")
				cReturn += "Pedido de vendas LIBERADO - OK!!!	" +ENTER
			EndIf
		else
			AutoGrLog("Condição de pagamento ou tipo de operação não entra em analise")
			cReturn+= 'Condição de pagamento ou tipo de operação não entra em analise'
			lRet:=.f.
			QRY_ITE->(DbCloseArea())
		EndIf
	Else
		AutoGrLog("Pedido de vendas não encontrado!!")
		cReturn+= 'Pedido de vendas não encontrado!!'
		lRet:=.f.
		QRY_ITE->(DbCloseArea())
	EndIf


Return

Static Function BuscaLimit(cCli,cLojaCli)

	DbselectArea("SA1")
	DbSetOrder(1)
	DbSeek(xFilial("SA1")+cCli+cLojaCli)
	iF !Empty(SA1->A1_GRPVEN)
		cGrpVen	:= alltrim(SA1->A1_GRPVEN)
		nLimitCre	:= Posicione( "ACY" , 1, xFilial("ACY") + SA1->A1_GRPVEN, "ACY_XLIMIT")
	Else
		nLimitCre	:= SA1->A1_LC
	EndIf

	//Limite do grupo pegar da tabela de grupo de cliente ACY


Return nLimitCre

Static Function BuscaUltComp(cCli,cLojaCli)
	Local nUltCompra := 0

	DbselectArea("SA1")
	DbSetOrder(1)
	DbSeek(xFilial("SA1")+cCli+cLojaCli)
	nUltCompra := dDatabase - SA1->A1_ULTCOM
	iF empty(SA1->A1_GRPVEN)
		If nUltCompra > 90
			AutoGrLog("Cliente não compra a mais de 90 dias <--- VERIFICAR!!!")
			cReturn += "Cliente não compra a mais de 90 dias <--- VERIFICAR!!!"+ENTER
			If lRet
				lSerasa	:= .t.
			EndIf
			//lRet := .F.
		else
			AutoGrLog("Cliente não compra a mais de 90 dias - OK")
			cReturn += "Cliente não compra a mais de 90 dias - OK"+ENTER
		EndIf
	else
		If Buscavend(SA1->A1_GRPVEN)
			AutoGrLog("Grupo de cliente não compra a mais de 90 dias - OK")
			cReturn += "Grupo de cliente não compra a mais de 90 dias - OK"+ENTER
		else
			AutoGrLog("Grupo de cliente não compra a mais de 90 dias <--- VERIFICAR!!!")
			cReturn += "Grupo de cliente não compra a mais de 90 dias <--- VERIFICAR!!!"+ENTER
			lRet := .F.
		EndIf

	EndIf


Return nUltCompra

Static Function BuscSldSe1(cCodigo, cLoja)
	Local cQuery 	:= ""
	Local cAliasSe1	:= GetNextAlias()
	Local nSaldo 	:= 0

	cQuery 	:= ""
	cAliasSe1	:= GetNextAlias()

	//Tratar na query quando for GRUPO, tem que pegar todos do Grupo de venda A1_GRPVEN

	If Empty(cGrpVen)
		cQuery := "SELECT " + CRLF
		cQuery += "		SUM(E1_SALDO) AS E1_VALOR " + CRLF
		cQuery += "FROM " + RetSqlTab("SE1") + " " + CRLF
		cQuery += "WHERE 1=1 " + CRLF
		//cQuery += "		AND " + RetSqlFil("SE1") + " " + CRLF
		cQuery += "		AND E1_CLIENTE = '" + cCodigo + "' " + CRLF
		cQuery += "		AND E1_LOJA = '" + cLoja + "' " + CRLF
		cQuery += "		AND E1_SALDO > 0 " + CRLF
		cQuery += "		AND E1_TIPO = 'NF' " + CRLF
		cQuery += "	    AND " + RetSqlDel("SE1") + " " + CRLF
	Else
		cQuery := "SELECT " + CRLF
		cQuery += "		SUM(E1_SALDO) AS E1_VALOR " + CRLF
		cQuery += "FROM " + RetSqlTab("SE1") + " " + CRLF
		cQuery += "INNER JOIN " + RetSqlTab("SA1") + " " + CRLF
		cQuery += "ON SA1.A1_COD = E1_CLIENTE AND SA1.A1_LOJA = SE1.E1_LOJA "+ CRLF
		cQuery += "AND " + RetSqlDel("SA1") + " " + CRLF
		cQuery += "WHERE 1=1 " + CRLF
		cQuery += "		AND A1_GRPVEN = '" + SA1->A1_GRPVEN + "' " + CRLF
		cQuery += "		AND E1_SALDO > 0 " + CRLF
		cQuery += "		AND E1_TIPO = 'NF' " + CRLF
		cQuery += "	    AND " + RetSqlDel("SE1") + " " + CRLF
	EndIf

	TcQuery cQuery NEW Alias &cAliasSe1
	(cAliasSe1)->(DbGoTop())

	If (cAliasSe1)->(!Eof())
		nSaldo += (cAliasSe1)->E1_VALOR
	Endif

	(cAliasSe1)->(DbCloseArea())

Return nSaldo

Static Function BuscVctoSe1(cCodigo, cLoja)
	Local cQuery 	:= ""
	Local cAliasSe1	:= GetNextAlias()


	cQuery 	:= ""
	cAliasSe1	:= GetNextAlias()

	If Empty(SA1->A1_GRPVEN)

		cQuery := "SELECT " + CRLF
		cQuery += "		SUM(E1_VALOR) AS E1_VALOR " + CRLF
		cQuery += "FROM " + RetSqlTab("SE1") + " " + CRLF
		cQuery += "WHERE 1=1 " + CRLF
		//cQuery += "		AND " + RetSqlFil("SE1") + " " + CRLF
		cQuery += "		AND E1_CLIENTE = '" + cCodigo + "' " + CRLF
		cQuery += "		AND E1_LOJA = '" + cLoja + "' " + CRLF
		cQuery += "		AND E1_SALDO > 0 " + CRLF
		cQuery += "		AND E1_TIPO = 'NF' " + CRLF
		cQuery += "		AND E1_VENCREA <'" + DTOS(dDataBase) + "' " + CRLF
		cQuery += "	    AND " + RetSqlDel("SE1") + " " + CRLF

	Else

		cQuery := "SELECT " + CRLF
		cQuery += "		SUM(E1_VALOR) AS E1_VALOR " + CRLF
		cQuery += "FROM " + RetSqlTab("SE1") + " " + CRLF
		cQuery += "INNER JOIN " + RetSqlTab("SA1") + " " + CRLF
		cQuery += "ON SA1.A1_COD = E1_CLIENTE AND SA1.A1_LOJA = SE1.E1_LOJA "+ CRLF
		cQuery += "AND " + RetSqlDel("SA1") + " " + CRLF
		cQuery += "WHERE 1=1 " + CRLF
		cQuery += "		AND " + RetSqlFil("SE1") + " " + CRLF
		cQuery += "		AND A1_GRPVEN = '" + SA1->A1_GRPVEN + "' " + CRLF
		cQuery += "		AND E1_SALDO > 0 " + CRLF
		cQuery += "		AND E1_TIPO = 'NF' " + CRLF
		cQuery += "		AND E1_VENCREA <'" + DTOS(dDataBase) + "' " + CRLF
		cQuery += "	    AND " + RetSqlDel("SE1") + " " + CRLF

	EndIf

	TcQuery cQuery NEW Alias &cAliasSe1
	(cAliasSe1)->(DbGoTop())

	If (cAliasSe1)->(!Eof())
		nSldVencto := (cAliasSe1)->E1_VALOR
	Endif

	(cAliasSe1)->(DbCloseArea())

	If nSldVencto > 0
		AutoGrLog("Titulos Vencidos <--- VERIFICAR!!!")
		cReturn += "Titulos Vencidos <--- VERIFICAR!!!"+ENTER
		lRet := .F.
	ELSE
		AutoGrLog("Titulos Vencidos - OK")
		cReturn += "Titulos Vencidos - OK"+ENTER
	EndIf

Return nSldVencto


Static Function VendaVist(cCodigo, cLoja)
	Local nDias	:= 0
	Local lVendVista	:= .F.

	DbselectArea("SA1")
	DbSetOrder(1)
	DbSeek(xFilial("SA1")+cCodigo+cLoja)
	nDias		:= dDatabase - SA1->A1_DTNASC

	If nDias < 365
		lVendVista	:= .T.
	EndIf

Return lVendVista

Static Function BuscHistSe1(cCodigo, cLoja)
	Local cQuery 	:= ""
	Local cAliasSe1	:= GetNextAlias()
	Local nCont	:= 0
	//Local nSldHist := 0
	Local lHistSe1 := .F.


	cQuery 	:= ""
	cAliasSe1	:= GetNextAlias()

	If Empty(SA1->A1_GRPVEN)

		cQuery := "SELECT " + CRLF
		cQuery += "		DISTINCT TOP 3   E1_EMISSAO,E1_NUM, E1_CLIENTE ,E1_LOJA, " + CRLF
		cQuery += " case when DATEDIFF(day,Convert(date,E1_VENCREA),Convert(date,E1_BAIXA)) < 10 "
		cQuery += " then 'ok' "
		cQuery += " else 'block' "
		cQuery += " end AS HIST "
		cQuery += "FROM " + RetSqlTab("SE1") + " " + CRLF
		cQuery += "WHERE 1=1 " + CRLF
		//cQuery += "		AND " + RetSqlFil("SE1") + " " + CRLF
		cQuery += "		AND E1_CLIENTE = '" + cCodigo + "' " + CRLF
		cQuery += "		AND E1_LOJA = '" + cLoja + "' " + CRLF
		cQuery += "		AND E1_SALDO = 0 " + CRLF
		cQuery += "		AND E1_TIPO = 'NF' " + CRLF
		cQuery += "	    AND " + RetSqlDel("SE1") + " " + CRLF

		cQuery += " GROUP BY   E1_EMISSAO,E1_NUM,E1_CLIENTE,E1_LOJA,DATEDIFF(day,Convert(date,E1_VENCREA),Convert(date,E1_BAIXA))	 " + CRLF
		cQuery += " ORDER BY E1_EMISSAO DESC " + CRLF

	Else

		cQuery := "SELECT " + CRLF
		cQuery += "		DISTINCT TOP 3   E1_EMISSAO,E1_NUM, E1_CLIENTE ,E1_LOJA, " + CRLF
		cQuery += " case when DATEDIFF(day,Convert(date,E1_VENCREA),Convert(date,E1_BAIXA)) < 10 "
		cQuery += " then 'ok' "
		cQuery += " else 'block' "
		cQuery += " end AS HIST "
		cQuery += "FROM " + RetSqlTab("SE1") + " " + CRLF
		cQuery += "INNER JOIN " + RetSqlTab("SA1") + " " + CRLF
		cQuery += "ON SA1.A1_COD = E1_CLIENTE AND SA1.A1_LOJA = SE1.E1_LOJA "+ CRLF
		cQuery += "AND " + RetSqlDel("SA1") + " " + CRLF
		cQuery += "WHERE 1=1 " + CRLF
		cQuery += "		AND " + RetSqlFil("SE1") + " " + CRLF
		cQuery += "		AND A1_GRPVEN = '" + SA1->A1_GRPVEN + "' " + CRLF
		cQuery += "		AND E1_SALDO = 0 " + CRLF
		cQuery += "		AND E1_TIPO = 'NF' " + CRLF
		cQuery += "	    AND " + RetSqlDel("SE1") + " " + CRLF
		
		cQuery += " GROUP BY   E1_EMISSAO,E1_NUM,E1_CLIENTE,E1_LOJA,DATEDIFF(day,Convert(date,E1_VENCREA),Convert(date,E1_BAIXA)) " + CRLF
		cQuery += " ORDER BY E1_EMISSAO DESC " + CRLF

	EndIf

	TcQuery cQuery NEW Alias &cAliasSe1
	(cAliasSe1)->(DbGoTop())

	while (cAliasSe1)->(!Eof())
		iF (cAliasSe1)->HIST == 'block'
			nCont ++
			(cAliasSe1)->(DbSkip())
		EndIF
		(cAliasSe1)->(DbSkip())
	enddo

	(cAliasSe1)->(DbCloseArea())

	If nCont > 0
		AutoGrLog("Atraso maior que 10 dias nos ultimos pagamentos <--- VERIFICAR!!!")
		lHistSe1 := .T.
		cReturn += "Atraso maior que 10 dias nos ultimos pagamentos <--- VERIFICAR!!!"+ENTER
	ELSE
		AutoGrLog("Atraso maior que 10 dias nos ultimos pagamentos - OK")
		cReturn += "Atraso maior que 10 dias nos ultimos pagamentos - OK"+ENTER
	EndIf

Return lHistSe1

Static Function BuscaPedAb(cCodigo, cLoja)
	Local cQuery 	:= ""
	Local cAliasSC6	:= GetNextAlias()
	Local nSaldo 	:= 0

	cQuery 	:= ""
	cAliasSC6	:= GetNextAlias()

	//Tratar na query quando for GRUPO, tem que pegar todos do Grupo de venda A1_GRPVEN
	If Empty(cGrpVen)
		cQuery := "SELECT sum(C6_VALOR) AS VALOR_TOTAL " + CRLF
		cQuery += "FROM " + RetSqlTab("SC6") + " " + CRLF
		cQuery += "INNER JOIN  " + RetSqlTab("SF4") + " " + CRLF
		cQuery += " ON SF4.F4_CODIGO = SC6.C6_TES AND SF4.F4_FILIAL = SC6.C6_FILIAL " //Wheber 18/03/2025 - Incluido filial no Join pois com abertura da nova empresa, estava duplicando os valores em aberto
		cQuery += "	    AND " + RetSqlDel("SF4") + " " + CRLF
		cQuery += "WHERE 1=1 " + CRLF
		//cQuery += "		AND " + RetSqlFil("SC6") + " " + CRLF
		cQuery += "		AND C6_CLI = '" + cCodigo + "' " + CRLF
		cQuery += "		AND C6_LOJA = '" + cLoja + "' " + CRLF
		cQuery += "		AND C6_BLQ	= '' " + CRLF
		cQuery += "	    AND " + RetSqlDel("SC6") + " " + CRLF
		cQuery += " 	AND C6_NOTA = ''" + CRLF
		cQuery += " 	AND SF4.F4_DUPLIC = 'S' " + CRLF
		cQuery += "		AND C6_NUM <> '" + SC5->C5_NUM + "' " + CRLF
	Else
		cQuery := "SELECT sum(C6_VALOR) AS VALOR_TOTAL " + CRLF
		cQuery += "FROM " + RetSqlTab("SC6") + " " + CRLF
		cQuery += "INNER JOIN  " + RetSqlTab("SF4") + " " + CRLF
		cQuery += " ON SF4.F4_CODIGO = SC6.C6_TES "
		cQuery += "	    AND " + RetSqlDel("SF4") + " " + CRLF
		cQuery += "INNER JOIN  " + RetSqlTab("SA1") + " " + CRLF
		cQuery += " ON A1_COD = C6_CLI AND A1_LOJA = C6_LOJA "
		cQuery += "	    AND " + RetSqlDel("SA1") + " " + CRLF
		cQuery += "WHERE 1=1 " + CRLF
		cQuery += "		AND " + RetSqlFil("SC6") + " " + CRLF
		cQuery += "		AND A1_GRPVEN = '" + cGrpVen + "' " + CRLF
		cQuery += "		AND C6_BLQ	= '' " + CRLF
		cQuery += "	    AND " + RetSqlDel("SC6") + " " + CRLF
		cQuery += " 	AND C6_NOTA = ''" + CRLF
		cQuery += " 	AND SF4.F4_DUPLIC = 'S' " + CRLF
		cQuery += "		AND C6_NUM <> '" + SC5->C5_NUM + "' " + CRLF
	EndIf

	TcQuery cQuery NEW Alias &cAliasSC6
	(cAliasSC6)->(DbGoTop())

	If (cAliasSC6)->(!Eof())
		nSaldo += (cAliasSC6)->VALOR_TOTAL
	Endif

	(cAliasSC6)->(DbCloseArea())

Return nSaldo

Static Function Buscavend(cGrupo)
	Local lVendas90	:= .t.
	Local cQuery 	:= ""
	Local cAliasSF2	:= GetNextAlias()

	cAliasSF2	:= GetNextAlias()

	cQuery := "select TOP 1 F2_EMISSAO,F2_FILIAL,F2_CLIENTE,F2_CLIENT,F2_DOC,A1_COD  " + CRLF
	cQuery += "FROM " + RetSqlTab("SF2") + " " + CRLF
	cQuery += "INNER JOIN  " + RetSqlTab("SA1") + " " + CRLF
	cQuery += " ON A1_COD = F2_CLIENTE AND A1_LOJA = F2_LOJA  "
	cQuery += "	    AND " + RetSqlDel("SA1") + " " + CRLF
	cQuery += "WHERE 1=1 " + CRLF
	//cQuery += "		AND " + RetSqlFil("SF2") + " " + CRLF
	cQuery += "		AND A1_GRPVEN = '" + cGrupo + "' " + CRLF
	cQuery += "	    AND " + RetSqlDel("SF2") + " " + CRLF
	cQuery += " 	AND F2_TIPO = 'N' " + CRLF
	cQuery += "		ORDER BY F2_EMISSAO DESC " + CRLF

	TcQuery cQuery NEW Alias &cAliasSF2
	(cAliasSF2)->(DbGoTop())

	If (cAliasSF2)->(!Eof())
		While (cAliasSF2)->(!Eof())
			iF dDatabase - sTOD((cAliasSF2)->F2_EMISSAO) > 90
				lVendas90 := .F.
			EndIf
			(cAliasSF2)->(DbSkip())
		EndDo
	else
		lVendas90 := .F.
	Endif

	iF SELECT (cAliasSF2) == 0
		lVendas90 := .F.
	Endif

	(cAliasSF2)->(DbCloseArea())


Return lVendas90

Static Function RetInfoSerasa(nOpc,cCgc)

	If nOpc == 2
		/*DbSelectArea("SZQ")
		SZQ->(DbSetOrder(3))
		SZQ->(DbSeek(FWxFilial("SZQ")+cCgc))*/
		lRec := fRecSZQ(cCGC)
	EndIf

	nScore := SZQ->ZQ_SCORE

	AutoGrLog("CONSULTA SERASA:")
	cReturn += "CONSULTA SERASA:"+ENTER

	If !Empty(SZQ->ZQ_OBS10)
		AutoGrLog(alltrim(SZQ->ZQ_OBS10)+"<--- VERIFICAR!!!")
		cReturn += alltrim(SZQ->ZQ_OBS10)+"<--- VERIFICAR!!!"+ENTER
	EndIf

	AutoGrLog("Data consulta: "+Dtoc(SZQ->ZQ_DATA)+" Hora consulta: "+ SZQ->ZQ_HORA)
	cReturn += "Data consulta: "+Dtoc(SZQ->ZQ_DATA)+" Hora consulta: "+ SZQ->ZQ_HORA+ENTER

	AutoGrLog("Data Fundação: " + Dtoc(SZQ->ZQ_DTFUND))
	cReturn += "Data Fundação: " + Dtoc(SZQ->ZQ_DTFUND)+ENTER

	If nTotPed <= 5000 .and. nScore >= 400

		AutoGrLog("Score: " + cValToChar(nScore))
		cReturn += "Score: " + cValToChar(nScore)+ENTER

	elseif nTotPed > 5000 .and. nTotPed <= 10000 .and. nScore >= 500

		AutoGrLog("Score: " + cValToChar(nScore))
		cReturn += "Score: " + cValToChar(nScore)+ENTER

	elseif nTotPed > 10000 .and. nScore >= 600

		AutoGrLog("Score: " + cValToChar(nScore))
		cReturn += "Score: " + cValToChar(nScore)+ENTER

	else
		If nScore == 0
			AutoGrLog("SCORE NAO CALCULADO - INSUFICIENCIA INFORMACOES BASE DE DADOS SERASA EXPERIAN <--- VERIFICAR!!!")
			cReturn += "SCORE NAO CALCULADO - INSUFICIENCIA INFORMACOES BASE DE DADOS SERASA EXPERIAN <--- VERIFICAR!!!"
			lRet := .F.
		Else
			AutoGrLog(IIf (nScore < 15, "Score: Default(" + cValToChar(nScore)+") <--- VERIFICAR!!!","Score: " + cValToChar(nScore)+" <--- VERIFICAR!!!"))
			cReturn += IIf (nScore < 15, "Score: Default(" + cValToChar(nScore)+") <--- VERIFICAR!!!","Score: " + cValToChar(nScore)+" <--- VERIFICAR!!!")
			lRet := .F.
		EndiF

	EndIf


	AutoGrLog("Limite Credito: " + cValToChar(SZQ->ZQ_LIMCRED)+" Valor Capital: " + cValToChar(SZQ->ZQ_VALCAP))
	cReturn += "Limite Credito: " + cValToChar(SZQ->ZQ_LIMCRED)+" Valor Capital: " + cValToChar(SZQ->ZQ_VALCAP)+ENTER

	If !empty(SZQ->ZQ_DTCONTR)
		If dDataBase - SZQ->ZQ_DTCONTR < 365
			AutoGrLog("Alteração Contratual: " + dTOc(SZQ->ZQ_DTCONTR)+" "+"<--- VERIFICAR!!!")
			cReturn += "Alteração Contratual: " + dTOc(SZQ->ZQ_DTCONTR)+" "+"<--- VERIFICAR!!!"+ENTER
			lRet := .F.
		Else
			AutoGrLog("Alteração Contratual: " + dTOc(SZQ->ZQ_DTCONTR)+" - OK")
			cReturn += "Alteração Contratual: " + dTOc(SZQ->ZQ_DTCONTR)+" "+"<--- VERIFICAR!!!"+ENTER
			
		EndIf

	EndIf

	If SZQ->ZQ_HISTPAG < 80 .and. empty(SZQ->ZQ_OBS6)
		AutoGrLog("Historico Pagamento: "+cValToChar(SZQ->ZQ_HISTPAG)+" %" +" "+"<--- VERIFICAR!!!")
		cReturn += "Historico Pagamento: "+cValToChar(SZQ->ZQ_HISTPAG)+" %" +" "+"<--- VERIFICAR!!!"+ENTER
		lRet := .F.
	ElseIf !empty(SZQ->ZQ_OBS6)
		AutoGrLog("Historico Pagamento: " + cValToChar(SZQ->ZQ_OBS6))
		cReturn += "Historico Pagamento: " + cValToChar(SZQ->ZQ_OBS6)+ENTER
	Else
		AutoGrLog("Historico Pagamento: " + cValToChar(SZQ->ZQ_HISTPAG)+" %")
		cReturn += "Historico Pagamento: " + cValToChar(SZQ->ZQ_HISTPAG)+" %"+ENTER
	EndIf

	AutoGrLog(AllTrim(SZQ->ZQ_OBS))
	cReturn += AllTrim(SZQ->ZQ_OBS)+ENTER

	nBlock := SZQ->ZQ_QTREFIN + SZQ->ZQ_QTPEFIN + SZQ->ZQ_QTDIVVE + SZQ->ZQ_QTFALEN
	If nBlock > 0 
		AutoGrLog(cvaltochar(SZQ->ZQ_QTREFIN)+" - Refin: "+ cValToChar(SZQ->ZQ_REFIN) + " | " + cvaltochar(SZQ->ZQ_QTPEFIN)+" - Pefin: "+ cValToChar(SZQ->ZQ_PEFIN) + " | " +cvaltochar(SZQ->ZQ_QTDIVVE)+" - Div.Vencidas: "+ cValToChar(SZQ->ZQ_DIVVENC)+ " | " + "Falência: " +cValToChar(SZQ->ZQ_FALENCI)+"<--- VERIFICAR!!!")
		cReturn += "Refin: "+ cValToChar(SZQ->ZQ_REFIN) + " | " + "Pefin: "+ cValToChar(SZQ->ZQ_PEFIN) + " | " + "Div.Vencidas: "+ cValToChar(SZQ->ZQ_DIVVENC)+ " | " + "Falência: " +cValToChar(SZQ->ZQ_FALENCI)+"<--- VERIFICAR!!!"+ENTER
	else
		AutoGrLog("Refin: "+ cValToChar(SZQ->ZQ_REFIN) + " | " + "Pefin: "+ cValToChar(SZQ->ZQ_PEFIN) + " | " + "Div.Vencidas: "+ cValToChar(SZQ->ZQ_DIVVENC)+ " | " + "Falência: " +cValToChar(SZQ->ZQ_FALENCI))
		cReturn += "Refin: "+ cValToChar(SZQ->ZQ_REFIN) + " | " + "Pefin: "+ cValToChar(SZQ->ZQ_PEFIN) + " | " + "Div.Vencidas: "+ cValToChar(SZQ->ZQ_DIVVENC)+ " | " + "Falência: " +cValToChar(SZQ->ZQ_FALENCI)+ENTER
	EndIf
	nBloc2 := SZQ->ZQ_QTACOED + SZQ->ZQ_QTPROTE + SZQ->ZQ_QTCHEQU + SZQ->ZQ_QTRECHE
	If nBloc2 > 0 
		AutoGrLog("Ações Judiciais: "+ cValToChar(SZQ->ZQ_ACOES) + " | " + cValToChar(SZQ->ZQ_QTPROTE)+" - Protestos: "+ cValToChar(SZQ->ZQ_PROTEST) + " | " + "Cheques: "+ cValToChar(SZQ->ZQ_CHEQUES)+ " | " + "Recheque: " +cValToChar(SZQ->ZQ_RECHEQU)+"<--- VERIFICAR!!!")
		cReturn += "Ações Judiciais: "+ cValToChar(SZQ->ZQ_ACOES) + " | " + "Protestos: "+ cValToChar(SZQ->ZQ_PROTEST) + " | " + "Cheques: "+ cValToChar(SZQ->ZQ_CHEQUES)+ " | " + "Recheque: " +cValToChar(SZQ->ZQ_RECHEQU)+"<--- VERIFICAR!!!"+ENTER
	else
		AutoGrLog("Ações Judiciais: "+ cValToChar(SZQ->ZQ_ACOES) + " | "  + "Protestos: "+ cValToChar(SZQ->ZQ_PROTEST) + " | " + "Cheques: "+ cValToChar(SZQ->ZQ_CHEQUES)+ " | " + "Recheque: " +cValToChar(SZQ->ZQ_RECHEQU))
		cReturn += "Ações Judiciais: "+ cValToChar(SZQ->ZQ_ACOES) + " | " + "Protestos: "+ cValToChar(SZQ->ZQ_PROTEST) + " | " + "Cheques: "+ cValToChar(SZQ->ZQ_CHEQUES)+ " | " + "Recheque: " +cValToChar(SZQ->ZQ_RECHEQU)+ENTER
	EndIf	
	iF nBloc2+nBlock > 0
		lRet := .F.
	eNDiF

	AutoGrLog("JAN: "+ cValToChar(SZQ->ZQ_QTDC01) + " | " + "FEV: "+ cValToChar(SZQ->ZQ_QTDC02) + " | " + "MAR: "+ cValToChar(SZQ->ZQ_QTDC03)+ " | " + "ABR: " +cValToChar(SZQ->ZQ_QTDC04)+ " | " + "MAI: " +cValToChar(SZQ->ZQ_QTDC05)+ " | " + "JUN: " +cValToChar(SZQ->ZQ_QTDC06))
	cReturn += "JAN: "+ cValToChar(SZQ->ZQ_QTDC01) + " | " + "FEV: "+ cValToChar(SZQ->ZQ_QTDC02) + " | " + "MAR: "+ cValToChar(SZQ->ZQ_QTDC03)+ " | " + "ABR: " +cValToChar(SZQ->ZQ_QTDC04)+ " | " + "MAI: " +cValToChar(SZQ->ZQ_QTDC05)+ " | " + "JUN: " +cValToChar(SZQ->ZQ_QTDC06) +ENTER

	AutoGrLog("JUL: "+ cValToChar(SZQ->ZQ_QTDC07) + " | " + "AGO: "+ cValToChar(SZQ->ZQ_QTDC08) + " | " + "SET: "+ cValToChar(SZQ->ZQ_QTDC09)+ " | " + "OUT: " +cValToChar(SZQ->ZQ_QTDC10)+ " | " + "NOV: " +cValToChar(SZQ->ZQ_QTDC11)+ " | " + "DEZ: " +cValToChar(SZQ->ZQ_QTDC12))
	cReturn += "JUL: "+ cValToChar(SZQ->ZQ_QTDC07) + " | " + "AGO: "+ cValToChar(SZQ->ZQ_QTDC08) + " | " + "SET: "+ cValToChar(SZQ->ZQ_QTDC09)+ " | " + "OUT: " +cValToChar(SZQ->ZQ_QTDC10)+ " | " + "NOV: " +cValToChar(SZQ->ZQ_QTDC11)+ " | " + "DEZ: " +cValToChar(SZQ->ZQ_QTDC12) +ENTER
	
	If alltrim(SZQ->ZQ_MSGFIN) == "=== NADA CONSTA ==="
		AutoGrLog(Alltrim(SZQ->ZQ_MSGFIN)+"<--- VERIFICAR!!!")
		cReturn += Alltrim(SZQ->ZQ_MSGFIN)+"<--- VERIFICAR!!!"+ENTER
		lRet := .F.
	EndIf

	AutoGrLog(Alltrim(SZQ->ZQ_OBS1))
	cReturn += Alltrim(SZQ->ZQ_OBS1)+ENTER

	AutoGrLog(Alltrim(SZQ->ZQ_OBS2))
	cReturn += Alltrim(SZQ->ZQ_OBS2)+ENTER

	AutoGrLog(Alltrim(SZQ->ZQ_OBS7))
	cReturn += Alltrim(SZQ->ZQ_OBS7)+ENTER

	AutoGrLog(Alltrim(SZQ->ZQ_OBS3))
	cReturn += Alltrim(SZQ->ZQ_OBS3)+ENTER

	AutoGrLog(Alltrim(SZQ->ZQ_OBS4))
	cReturn += Alltrim(SZQ->ZQ_OBS4)+ENTER

	AutoGrLog(Alltrim(SZQ->ZQ_OBS5))
	cReturn += Alltrim(SZQ->ZQ_OBS5)+ENTER


Return

User function AnaliseForce()
	U_ANALISECRED(,,.T.)
Return

Static Function GravaRet(cNum, cConteudo)

	Local cDir    := "Z:\COMERCIAL\05 ANALISE DE CREDITO\ARQUIVOS TEXTO ANALISE\"
	Local cArq    := "serasa_"+cNum+"_"+Substr(FWTimeStamp(1),1,12)+".txt"
	Local nHandle := FCreate(cDir+cArq)

	If nHandle < 0
	Else
		FWrite(nHandle, cConteudo)


		FClose(nHandle)
	EndIf

Return

User Function TstSerasa()

cCod := '015005'
cLoja := '01'
cCnpj := '28503107000171'

MsgRun("Preparando Ambiente","Teste Serasa" , { || RPCSetEnv( '01', '01', ,,,, {}) } )
//U_PostSerasa(cCod, cLoja, cCnpj)
U_ANALISECRED()

Return()

Static Function QtdDias(cClient)
	Local dDtConsu := ctod("//")
	Local lRet := .t.

	DbSelectArea("SZQ")
	SZQ->(DbSetOrder(3))
	If SZQ->(DbSeek(FWxFilial("SZQ")+substr(alltrim(SA1->A1_CGC),1,8)))
		While SZQ->(!eof()) .and. SZQ->ZQ_CLIENTE == cClient 
			dDtConsu := SZQ->ZQ_DATA
			SZQ->(dbskip())
		EndDo
	ENDIF

	iF dDatabase - dDtConsu > 90
		lRet := .f.
	EndIf

Return

Static Function fRecSZQ(cCGC)

Local lRec := .F.
Local cQuery := ""
Local cAlias := ""

cQuery  := "SELECT TOP 1 R_E_C_N_O_ REC FROM SZQ010 SZQ "
cQuery += "WHERE ZQ_FILIAL >= '01' "
cQuery += "AND ZQ_CPFCNPJ = '"+cCgc+"' AND D_E_L_E_T_ = ' ' ORDER BY ZQ_DATA DESC " 
cAlias := MpSysOpenQuery(cquery)
If !(calias)->(Eof())
	nRec := (calias)->(REC)
	If nRec >0
		dbSelectArea('SZQ')
		SZQ->(dbGoto(nRec))
		lRec := .T.
	EndIf

EndIf

Return(lRec)


