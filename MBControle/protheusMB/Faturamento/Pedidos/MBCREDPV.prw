#include "protheus.ch"
#include "totvs.ch"
#include "topconn.ch"

/*/{Protheus.doc} U_MBCREDPV
    (long_description)
    @type  Function
    @author user
    @since 09/04/2026
    @version version
    @param param_name, param_type, param_descr
    @return return_var, return_type, return_description
    @example
    (examples)
    @see (links_or_references)
    /*/
User Function MBCREDPV()
	Rpcsetenv("01","01")

	Local cQuery   := ""
	Local cAlias   := GetNextAlias()
	Private cFilproc := ""
	Private cNumPed := ""

	cQuery += " SELECT " + CRLF
	cQuery += "     C5_FILIAL AS FILIAL, " + CRLF
	cQuery += "     C5_NUM AS PEDIDO, " + CRLF
	cQuery += "     C5_CLIENTE + '/' + C5_LOJACLI + '-' + C5_ZZNOMFC AS CLIENTE, " + CRLF
	cQuery += "     C5_XEST AS UF, " + CRLF
	cQuery += "     C5_XCIDADE AS CIDADE, " + CRLF
	cQuery += "     C5_CONDPAG + '-' + E4_DESCRI AS CONDPG, " + CRLF
	cQuery += "     C5_TABELA AS TABELA, " + CRLF
	cQuery += "     RTRIM(C5_VEND1) + '-' + A3_NREDUZ AS VEND, " + CRLF
	cQuery += "     A3_XRESPON AS RESPON, " + CRLF
	cQuery += "     C5_XIMPRES AS IMPRES, " + CRLF

	cQuery += "     CASE " + CRLF
	cQuery += "         WHEN C5_FRETEMB = '1' THEN 'CIF-RED' " + CRLF
	cQuery += "         WHEN C5_FRETEMB = '2' THEN 'CIF-CLIENTE' " + CRLF
	cQuery += "         WHEN C5_FRETEMB = '3' THEN 'FOB-RED' " + CRLF
	cQuery += "         WHEN C5_FRETEMB = '4' THEN 'FOB-RETIRA' " + CRLF
	cQuery += "     END AS FRETE, " + CRLF

	cQuery += "     C5_ZZOBPED, C5_ZZOBEXP, C5_ZZDTENT, C5_ZZOBSRG, " + CRLF
	cQuery += "     C5_ZMENSTA, C5_ZZOBCAD, " + CRLF

	cQuery += "     C5_ZTOTPED + C5_XVALIPI + C5_XVALST AS VALOR, " + CRLF
	cQuery += "     C5_ZTOTPED AS VALORLIQ, " + CRLF
	cQuery += "     C5_XSTSOBS AS PORTAL, " + CRLF

	cQuery += "     CASE " + CRLF
	cQuery += "         WHEN C5_NOTA <> '      ' THEN " + CRLF
	cQuery += "             DATEDIFF(DAY, CAST(C5_ZZDTENT AS DATE), CAST(C5_ZDATFAT AS DATE)) " + CRLF
	cQuery += "         ELSE " + CRLF
	cQuery += "             DATEDIFF(DAY, C5_ZZDTENT, GETDATE()) " + CRLF
	cQuery += "     END AS DIASEMP, " + CRLF

	cQuery += "     (SELECT MAX(ZB8_DATA) FROM " + RetSqlName("ZB8") + " ZB8 " + CRLF
	cQuery += "       WHERE ZB8_FILIAL = C5_FILIAL " + CRLF
	cQuery += "         AND ZB8_NUM = C5_NUM " + CRLF
	cQuery += "         AND ZB8_DEST = C5_ZSTATUS " + CRLF
	cQuery += "         AND ZB8.D_E_L_E_T_ = ' ') AS DTSTAT, " + CRLF

	cQuery += "     ISNULL(CAST(CAST(A1_ZOBSFRT AS VARBINARY(8000)) AS VARCHAR(8000)),'') AS OBSFRT, " + CRLF

	cQuery += "     DATEDIFF(DAY, " + CRLF
	cQuery += "        (SELECT MAX(ZB8_DATA) FROM " + RetSqlName("ZB8") + " ZB8 " + CRLF
	cQuery += "          WHERE ZB8_FILIAL = C5_FILIAL " + CRLF
	cQuery += "            AND ZB8_NUM = C5_NUM " + CRLF
	cQuery += "            AND ZB8_DEST = C5_ZSTATUS " + CRLF
	cQuery += "            AND ZB8.D_E_L_E_T_ = ' '), GETDATE()) AS DIASSTA, " + CRLF

	cQuery += "     C5_XSCORE, C5_XRISCOC, C5_XLIMSUG, C5_XDTSERA, " + CRLF
	cQuery += "     C5_XCPSOCI, C5_XPDESC, " + CRLF

	cQuery += "     A1_DTCAD, A1_CLASVEN, A1_LC, " + CRLF
	cQuery += "     A1_COD + A1_LOJA AS KEYSA1, " + CRLF
	cQuery += "     A1_GRPVEN, " + CRLF

	cQuery += "     ISNULL((SELECT A1_ZZCLCOM + '-' + ZZE_NOME FROM " + RetSqlName("ZZE") + " ZZE " + CRLF
	cQuery += "              WHERE ZZE_FILIAL = '  ' AND ZZE_COD = A1_ZZCLCOM),' ') AS CLUBE, " + CRLF

	cQuery += "     ISNULL((SELECT A1_GRPVEN + '-' + ACY_DESCRI FROM " + RetSqlName("ACY") + " ACY " + CRLF
	cQuery += "              WHERE ACY_FILIAL = '  ' AND ACY_GRPVEN = A1_GRPVEN),' ') AS GRUPO, " + CRLF

	cQuery += "     CASE " + CRLF
	cQuery += "         WHEN A1_XTIPCLI = '1' THEN 'PRIME' " + CRLF
	cQuery += "         WHEN A1_XTIPCLI = '2' THEN 'SHINE' " + CRLF
	cQuery += "         WHEN A1_XTIPCLI = '3' THEN 'PURE' " + CRLF
	cQuery += "         WHEN A1_XTIPCLI IN ('4','') THEN 'STANDARD' " + CRLF
	cQuery += "     END AS CLASESP, " + CRLF

	cQuery += "     ISNULL(C5_ZSTATUS + '-' + (SELECT X5_DESCRI FROM " + RetSqlName("SX5") + " SX5 " + CRLF
	cQuery += "              WHERE X5_FILIAL = '  ' AND X5_TABELA = 'Z0' " + CRLF
	cQuery += "                AND SX5.D_E_L_E_T_ = ' ' AND X5_CHAVE = C5_ZSTATUS),' ') AS STATUS, " + CRLF

	cQuery += "     C5_XVENCTO, C5_XPEDEMP, C5_NOTA, C5_SERIE, " + CRLF
	cQuery += "     C5_ZDATFAT AS DATAFAT, C5_XRESULT AS PONTOS, " + CRLF
	cQuery += "     C5_XSITPOL, C5_XSITCRE, C5_XSITCLI, C5_XPOLITC, " + CRLF
	cQuery += "     C5_XDSCEXT, C5_XDESCPO, C5_XDESC, " + CRLF

	cQuery += "     A1_XSITCLI, A1_LC, A1_ULTCOM, " + CRLF

	cQuery += "     (SELECT A3.A3_NOME FROM " + RetSqlName("SA3") + " A3 " + CRLF
	cQuery += "       WHERE A3.A3_FILIAL = '  ' AND A3.A3_COD = SA3.A3_GEREN " + CRLF
	cQuery += "         AND A3.D_E_L_E_T_ = ' ') AS GRV, " + CRLF

	cQuery += "     A1_UDTSIMP, A1_SIMPNAC, A1_ZZDTCON, A1_SUFRAMA, A1_ZZDTSUF " + CRLF

	cQuery += " FROM " + RetSqlName("SC5") + " SC5 " + CRLF
	cQuery += " INNER JOIN " + RetSqlName("SA3") + " SA3 ON SA3.A3_COD = C5_VEND1 AND SA3.D_E_L_E_T_ = ' ' " + CRLF
	cQuery += " INNER JOIN " + RetSqlName("SE4") + " SE4 ON SE4.E4_CODIGO = SC5.C5_CONDPAG AND SE4.D_E_L_E_T_ = ' ' " + CRLF
	cQuery += " INNER JOIN " + RetSqlName("SA1") + " SA1 ON A1_COD = C5_CLIENT AND A1_LOJA = C5_LOJACLI AND SA1.D_E_L_E_T_ = ' ' " + CRLF

	cQuery += " WHERE SC5.C5_FILIAL IN ('01','02') " + CRLF
	cQuery += "   AND C5_ZSTATUS NOT IN ('90') " + CRLF
	cQuery += "   AND SUBSTRING(SC5.C5_XPEDEMP,1,1) NOT IN ('.','*') " + CRLF
	cQuery += "   AND SC5.D_E_L_E_T_ = ' ' " + CRLF
	cQuery += "   AND SC5.C5_NOTA = '      ' " + CRLF
	cQuery += "   AND C5_ZSTATUS = '30' " + CRLF
	cQuery += "   AND SC5.C5_NUM IN ('218774','218775','218776','218777','218778','218784','218793','218800','218825','218828') " + CRLF

	cQuery += " ORDER BY C5_NUM " + CRLF

	// =============================
	// EXECUTA QUERY
	// =============================
	DbUseArea(.T., "TOPCONN", TcGenQry(,,cQuery), cAlias, .F., .T.)

	If (cAlias)->(EOF())
		(cAlias)->(DbCloseArea())
		Return
	EndIf

	// =============================
	// LOOP NOS REGISTROS
	// =============================
	(cAlias)->(DbGoTop())

	While !(cAlias)->(EOF())

		// =============================
		// CHAMA SUA FUN  O
		// =============================
		cFilproc := (cAlias)->FILIAL
		cNumPed := (cAlias)->PEDIDO
		aInfoFin := fConsFin((cAlias)->KEYSA1, (cAlias)->A1_GRPVEN)
		ValidaFluxoPed(cAlias, aInfoFin)

		(cAlias)->(DbSkip())

	EndDo

	// =============================
	// FECHA AREA
	// =============================
	(cAlias)->(DbCloseArea())

	RpcClearEnv()

Return

Static Function fConsFin(cKeySa1, cGrupoCli)
	Local cQuery := ""
	Local cAlias := GetNextAlias()
	Local aRet := {0,0}

	cQuery += "SELECT "
	cQuery += " SUM(CASE WHEN E1_VENCREA <= '"+Dtos(Date()-4)+"' THEN E1_SALDO+E1_SDACRES ELSE 0 END) ATRASOS, "
	cQuery += "SUM(CASE WHEN E1_VENCREA > '"+Dtos(Date()-4)+"' THEN E1_SALDO+E1_SDACRES ELSE 0 END) ABERTOS "
	cQuery += "FROM SE1010 SE1 WITH (NOLOCK) ,FRV010 FRV WITH (NOLOCK), SA1010 SA1 WITH (NOLOCK) WHERE SE1.E1_FILIAL  = '01' "
	cQuery += "AND A1_FILIAL = '  ' AND A1_COD+A1_LOJA ='"+cKeySa1+"'  "
	cQuery += "AND SE1.E1_CLIENTE= A1_COD "
	cQuery += "AND SE1.E1_LOJA= A1_LOJA AND "
	cQuery += "SE1.E1_EMISSAO<='"+Dtos(Date())+"' "
	cQuery += "AND SE1.E1_PREFIXO>='   ' "
	cQuery += "AND SE1.E1_PREFIXO<='ZZZ' "
	cQuery += "AND SE1.E1_SALDO+E1_SDACRES > 0 "
	cQuery += "AND SE1.D_E_L_E_T_<> '*' "
	cQuery += "AND SA1.D_E_L_E_T_ <> '*' "
	cQuery += "AND FRV.D_E_L_E_T_ <> '*' "
	cQuery += "AND FRV.FRV_FILIAL = '  ' "
	cQuery += "AND FRV.FRV_CODIGO = SE1.E1_SITUACA  "
	cQuery += "AND FRV.FRV_CODIGO = SE1.E1_SITUACA  "
	cQuery += "AND FRV.D_E_L_E_T_<>'*' AND SE1.E1_TIPO NOT IN ('AB-','CF-','CS-','FU-','I2-','IM-','IN-','IR-','IS-','PI-','FC-','FE-','NCC')  "

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),(cAlias),.T.,.T.)
	If !(cAlias)->(Eof())
		aRet[1] := (cAlias)->ABERTOS
		aRet[2] := (cAlias)->ATRASOS
	EndIf
	(cAlias)->(dbCloseArea())

Return(aRet)
Static Function ValidaFluxoPed(_cAlias, aInfoFin)

	Local cCliente  := SubStr((_cAlias)->CLIENTE,1,6)
	Local cLoja     := SubStr((_cAlias)->CLIENTE,8,2)
	Local cGrupo    := ""

	Local lTemGrupo := .F.
	Local lAtivo    := Upper(AllTrim((_cAlias)->A1_XSITCLI)) == "ATIVO"

	Local nValPed        := (_cAlias)->VALOR
	Local nValPedAberto  := 0
	Local nValTitAberto  := 0
	Local nLimite        := 0
	Local nTotal         := 0

	dbSelectArea('SA1')
	dbSetOrder(1)
	dbSeek(xFilial('SA1')+cCliente+cLoja)
	cGrupo := SA1->A1_GRPVEN
	lTemGrupo := !Empty(cGrupo)


	// ===============================
	// ?? PAGAMENTO ANTECIPADO
	// ===============================
	If SubStr(AllTrim((_cAlias)->CONDPG),1,3) == "001"
		SetStatus((_cAlias)->PEDIDO, "10", "Pagamento antecipado")
		Return .T.
	EndIf

	MBREGAZIX(cCliente,cLoja)

	// ===============================
	// ?? CLIENTE SEM GRUPO
	// ===============================
	If !lTemGrupo

		If lAtivo

			If aInfoFin[2] > 0
				SetStatus((_cAlias)->PEDIDO, "40", "T tulo vencido")
				Return .T.
			EndIf

			If ValAtrasoPed(cCliente, cLoja)
				SetStatus((_cAlias)->PEDIDO, "40", "Atraso > 10 dias")
				Return .T.
			EndIf

			// ===============================
			// ?? LIMITE
			// ===============================
			nValPedAberto := BuscaPedAbGrupo("", (_cAlias)->PEDIDO,cCliente, cLoja)
			nValTitAberto := BuscSldSe1Grupo("",cCliente,cLoja)
			nLimite       := BuscaLimit(cCliente, cLoja)

			nTotal := nValPed + nValPedAberto + nValTitAberto

			If nTotal > nLimite
				SetStatus((_cAlias)->PEDIDO, "40", "Limite excedido")
			Else
				SetStatus((_cAlias)->PEDIDO, "60", "Aprovado")
			EndIf

			Return .T.

		Else

			If Empty((_cAlias)->A1_ULTCOM) .Or. ;
					stod((_cAlias)->A1_ULTCOM) < dDatabase - 90

				U_DEVSERFUN(cCliente, cLoja, "")
				SetStatus((_cAlias)->PEDIDO, "40", "Serasa - Cliente inativo")
				Return .T.
			Else
				SetStatus((_cAlias)->PEDIDO, "40", "Cliente inativo - compra anterior superior a 90 dias")
				Return .T.
			EndIf

		EndIf


	Else
		// ===============================
		// ?? CLIENTE COM GRUPO
		// ===============================

		If ValGrupoMesmaRaiz(cGrupo, SA1->A1_CGC)

			// ===============================
			// ?? GRUPO ATIVO?
			// ===============================
			If !ValGrupoAtivo(cGrupo)
				U_DEVSERFUN(cCliente, cLoja, "")
				SetStatus((_cAlias)->PEDIDO, "40", "Grupo inativo (sem movimenta  o 90 dias)")
				Return .T.
			EndIf

			// ===============================
			// ?? T TULOS VENCIDOS (GRUPO)
			// ===============================
			If ValTitVencGrupo(cGrupo)
				U_DEVSERFUN(cCliente, cLoja, "")
				SetStatus((_cAlias)->PEDIDO, "40", "Grupo com t tulos vencidos")
				Return .T.
			EndIf

			// ===============================
			// ?? ATRASO > 10 DIAS (GRUPO)
			// ===============================
			If ValAtrasoGrupo(cGrupo)
				U_DEVSERFUN(cCliente, cLoja, "")
				SetStatus((_cAlias)->PEDIDO, "40", "Grupo com atraso > 10 dias")
				Return .T.
			EndIf

			// ===============================
			// ?? LIMITE
			// ===============================
			nValPedAberto := BuscaPedAbGrupo(cGrupo, (_cAlias)->PEDIDO)
			nValTitAberto := BuscSldSe1Grupo(cGrupo)
			nLimite       := BuscaLimit(cCliente, cLoja)

			nTotal := nValPed + nValPedAberto + nValTitAberto

			If nTotal > nLimite
				U_DEVSERFUN(cCliente, cLoja, "")
				SetStatus((_cAlias)->PEDIDO, "40", "Limite grupo excedido")
			Else
				SetStatus((_cAlias)->PEDIDO, "60", "Aprovado (grupo)")
			EndIf

			Return .T.

		Else

			If lAtivo

				If ValTitVencGrupo(cGrupo)
					U_DEVSERFUN(cCliente, cLoja, "")
					SetStatus((_cAlias)->PEDIDO, "40", "Serasa - Grupo com t tulos vencidos")
					Return .T.
				EndIf

				If ValAtrasoGrupo(cGrupo)
					U_DEVSERFUN(cCliente, cLoja, "")
					SetStatus((_cAlias)->PEDIDO, "40", "Serasa - Atraso grupo > 10 dias")
					Return .T.
				EndIf

				// ?? REGRA QUE FALTAVA (j  corrigida)
				nValPedAberto := BuscaPedAbGrupo(cGrupo, (_cAlias)->PEDIDO,"","")
				nValTitAberto := BuscSldSe1Grupo(cGrupo,"","")
				nLimite       := BuscaLimit(cCliente, cLoja)
				nTotal := nValPed + nValPedAberto + nValTitAberto

				If nTotal > nLimite
					SetStatus((_cAlias)->PEDIDO, "40", "Limite excedido (raiz diferente)")
				Else
					SetStatus((_cAlias)->PEDIDO, "60", "Aprovado")
				EndIf

				Return .T.

			Else

				U_DEVSERFUN(cCliente, cLoja, "")
				SetStatus((_cAlias)->PEDIDO, "40", "Serasa - Grupo raiz diferente")
				Return .T.

			EndIf

		EndIf

	EndIf

Return .F.

Static Function ValLimite(_cClient,_cLoja)

	Local aArea   := GetArea()
	Local _nLmt   := 0
	Local _nPedCli := 0
	Local _nSalCred := 0

	dbSelectArea('SA1')
	dbSetOrder(1)
	dbSeek(xFilial('SA1') + _cClient + _cLoja)

	_nPedCli  := BuscaPedAbGrupo(cGrupo, (_cAlias)->PEDIDO,_cClient, _cLoja)
	_nSalCred := U_RetSalCred(SA1->A1_COD,SA1->A1_LOJA)[2]

	_nLmt := SA1->A1_LC - ( _nSalCred + _nPedCli )

	RestArea(aArea)

Return (_nLmt < 0)

Static Function ValAtrasoPed(cCod, cLoja)

	Local cQuery := ""
	Local cAlias := GetNextAlias()
	Local lRet   := .F.
	Local nCont  := 0

	cQuery += "SELECT TOP 3 "
	cQuery += "E1_VENCREA, E1_BAIXA "
	cQuery += "FROM SE1010 SE1 WITH (NOLOCK) "
	cQuery += "WHERE SE1.E1_FILIAL = '01' "
	cQuery += "AND SE1.E1_CLIENTE = '"+cCod+"' "
	cQuery += "AND SE1.E1_LOJA = '"+cLoja+"' "
	cQuery += "AND SE1.E1_SALDO = 0 "
	cQuery += "AND SE1.D_E_L_E_T_ <> '*' "
	cQuery += "AND SE1.E1_TIPO NOT IN ('AB-','CF-','CS-','FU-','I2-','IM-','IN-','IR-','IS-','PI-','FC-','FE-','NCC')  "
	cQuery += "ORDER BY E1_EMISSAO DESC "

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),(cAlias),.T.,.T.)

	While !(cAlias)->(EOF()) .And. nCont < 3

		// diferen a em dias
		If ( stod((cAlias)->E1_BAIXA) - stod((cAlias)->E1_VENCREA) ) > 10
			lRet := .T.
			Exit
		EndIf

		nCont++
		(cAlias)->(dbSkip())

	EndDo

	(cAlias)->(dbCloseArea())

Return lRet

Static Function ValGrupoMesmaRaiz(cGrupo, cCnpjCli)

	Local cAlias := GetNextAlias()
	Local cQuery := ""
	Local cRaizCli := SubStr(cCnpjCli,1,8)
	Local lOk := .T.

	cQuery += "SELECT TOP 1 A1_CGC "
	cQuery += "FROM SA1010 SA1 WITH (NOLOCK) "
	cQuery += "WHERE A1_FILIAL = '  ' "
	cQuery += "AND A1_GRPVEN = '"+cGrupo+"' "
	cQuery += "AND SUBSTRING(A1_CGC,1,8) <> '"+cRaizCli+"' "
	cQuery += "AND D_E_L_E_T_ <> '*' "

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),(cAlias),.T.,.T.)

	// se encontrou algum diferente ? j  invalida
	If !(cAlias)->(EOF())
		lOk := .F.
	EndIf

	(cAlias)->(dbCloseArea())

Return lOk

Static Function ValTitVencGrupo(cGrupo)

	Local cAlias := GetNextAlias()
	Local cQuery := ""
	Local nSldVencto := 0

	cQuery := "SELECT " + CRLF
	cQuery += "	SUM(E1_VALOR) AS E1_VALOR " + CRLF
	cQuery += "FROM " + RetSqlTab("SE1")  + CRLF
	cQuery += "INNER JOIN " + RetSqlTab("SA1")  + CRLF
	cQuery += "	ON SA1.A1_COD = SE1.E1_CLIENTE " + CRLF
	cQuery += "	AND SA1.A1_LOJA = SE1.E1_LOJA " + CRLF
	cQuery += "	AND " + RetSqlDel("SA1") + " " + CRLF
	cQuery += "WHERE 1=1 " + CRLF
	cQuery += "	AND " + RetSqlFil("SE1") + " " + CRLF
	cQuery += "	AND SA1.A1_GRPVEN = '" + cGrupo + "' " + CRLF
	cQuery += "	AND SE1.E1_SALDO > 0 " + CRLF
	cQuery += "	AND SE1.E1_TIPO = 'NF' " + CRLF
	cQuery += "	AND SE1.E1_VENCREA < '" + DTOS(dDataBase) + "' " + CRLF
	cQuery += "	AND " + RetSqlDel("SE1") + " " + CRLF

	TcQuery cQuery NEW Alias &cAlias

	(cAlias)->(DbGoTop())

	If !(cAlias)->(Eof())
		nSldVencto := (cAlias)->E1_VALOR
	EndIf

	(cAlias)->(DbCloseArea())

	If nSldVencto > 0
		// opcional
		// AutoGrLog("Titulos Vencidos <--- VERIFICAR!!!")
		Return .T.
	EndIf

Return .F.

Static Function ValAtrasoGrupo(cGrupo)

	Local cAlias := GetNextAlias()
	Local cQuery := ""
	Local lRet   := .F.
	Local nCont  := 0

	cQuery += "SELECT TOP 3 E1_VENCREA, E1_BAIXA " + CRLF
	cQuery += "FROM " + RetSqlTab("SE1") + CRLF
	cQuery += "INNER JOIN " + RetSqlTab("SA1") + CRLF
	cQuery += " ON SA1.A1_COD = SE1.E1_CLIENTE " + CRLF
	cQuery += " AND SA1.A1_LOJA = SE1.E1_LOJA " + CRLF
	cQuery += "WHERE " + RetSqlFil("SE1") + CRLF
	cQuery += " AND SA1.A1_GRPVEN = '"+cGrupo+"' " + CRLF
	cQuery += " AND SE1.E1_SALDO = 0 " + CRLF
	cQuery += " AND " + RetSqlDel("SE1") + CRLF
	cQuery += " AND " + RetSqlDel("SA1") + CRLF
	cQuery += "ORDER BY SE1.E1_EMISSAO DESC " + CRLF

	TcQuery cQuery NEW Alias &cAlias

	(cAlias)->(DbGoTop())

	While !(cAlias)->(EOF()) .And. nCont < 3

		If !Empty((cAlias)->E1_BAIXA)

			If ( StoD((cAlias)->E1_BAIXA) - StoD((cAlias)->E1_VENCREA) ) > 10
				lRet := .T.
				Exit
			EndIf

		EndIf

		nCont++
		(cAlias)->(dbSkip())

	EndDo

	(cAlias)->(dbCloseArea())

Return lRet

Static Function BuscaPedAbGrupo(cGrpVen, cNumPed, cCod, cLoja)

	Local cQuery     := ""
	Local cAliasSC6 := GetNextAlias()
	Local nSaldo     := 0

	cQuery := "SELECT SUM(SC6.C6_VALOR) AS VALOR_TOTAL " + CRLF
	cQuery += "FROM " + RetSqlTab("SC6") + CRLF

	cQuery += "INNER JOIN " + RetSqlTab("SF4")  + CRLF
	cQuery += " ON SF4.F4_CODIGO = SC6.C6_TES "
	cQuery += " AND SF4.F4_FILIAL = SC6.C6_FILIAL "
	cQuery += " AND " + RetSqlDel("SF4") + " " + CRLF

	cQuery += "INNER JOIN " + RetSqlTab("SA1") + CRLF
	cQuery += " ON SA1.A1_COD = SC6.C6_CLI "
	cQuery += " AND SA1.A1_LOJA = SC6.C6_LOJA "
	cQuery += " AND " + RetSqlDel("SA1") + " " + CRLF

	cQuery += "WHERE 1=1 " + CRLF
	cQuery += " AND " + RetSqlFil("SC6") + " " + CRLF
	cQuery += " AND SC6.C6_BLQ = '' " + CRLF
	cQuery += " AND SC6.C6_NOTA = '' " + CRLF
	cQuery += " AND SF4.F4_DUPLIC = 'S' " + CRLF
	cQuery += " AND SC6.C6_NUM <> '" + cNumPed + "' " + CRLF
	cQuery += " AND " + RetSqlDel("SC6") + " " + CRLF

	// ===============================
	// ?? FILTRO DIN MICO
	// ===============================
	If !Empty(cGrpVen)
		cQuery += " AND SA1.A1_GRPVEN = '" + cGrpVen + "' " + CRLF
	Else
		cQuery += " AND SC6.C6_CLI  = '" + cCod  + "' " + CRLF
		cQuery += " AND SC6.C6_LOJA = '" + cLoja + "' " + CRLF
	EndIf

	TcQuery cQuery NEW Alias &cAliasSC6
	(cAliasSC6)->(DbGoTop())

	If !(cAliasSC6)->(Eof()) .And. !Empty((cAliasSC6)->VALOR_TOTAL)
		nSaldo := (cAliasSC6)->VALOR_TOTAL
	EndIf

	(cAliasSC6)->(DbCloseArea())

Return nSaldo

Static Function BuscSldSe1Grupo(cGrpVen, cCod, cLoja)

	Local cQuery     := ""
	Local cAliasSe1 := GetNextAlias()
	Local nSaldo     := 0

	cQuery := "SELECT SUM(SE1.E1_SALDO) AS E1_VALOR " + CRLF
	cQuery += "FROM " + RetSqlTab("SE1") + CRLF

	cQuery += "INNER JOIN " + RetSqlTab("SA1") + CRLF
	cQuery += " ON SA1.A1_COD  = SE1.E1_CLIENTE "
	cQuery += " AND SA1.A1_LOJA = SE1.E1_LOJA "
	cQuery += " AND " + RetSqlDel("SA1") + " " + CRLF

	cQuery += "WHERE 1=1 " + CRLF
	cQuery += " AND " + RetSqlFil("SE1") + " " + CRLF
	cQuery += " AND SE1.E1_SALDO > 0 " + CRLF
	cQuery += " AND SE1.E1_TIPO = 'NF' " + CRLF
	cQuery += " AND " + RetSqlDel("SE1") + " " + CRLF

	// ===============================
	// ?? FILTRO DIN MICO
	// ===============================
	If !Empty(cGrpVen)
		cQuery += " AND SA1.A1_GRPVEN = '" + cGrpVen + "' " + CRLF
	Else
		cQuery += " AND SE1.E1_CLIENTE = '" + cCod  + "' " + CRLF
		cQuery += " AND SE1.E1_LOJA    = '" + cLoja + "' " + CRLF
	EndIf

	TcQuery cQuery NEW Alias &cAliasSe1
	(cAliasSe1)->(DbGoTop())

	If !(cAliasSe1)->(Eof()) .And. !Empty((cAliasSe1)->E1_VALOR)
		nSaldo := (cAliasSe1)->E1_VALOR
	EndIf

	(cAliasSe1)->(DbCloseArea())

Return nSaldo

Static Function ValGrupoAtivo(cGrupo)

	Local cQuery := ""
	Local cAlias := GetNextAlias()
	Local lAtivo := .F.

	cQuery := "SELECT TOP 1 SE1.E1_EMISSAO " + CRLF
	cQuery += "FROM " + RetSqlTab("SE1")  + CRLF
	cQuery += "INNER JOIN " + RetSqlTab("SA1")  + CRLF
	cQuery += " ON SA1.A1_COD = SE1.E1_CLIENTE "
	cQuery += " AND SA1.A1_LOJA = SE1.E1_LOJA "
	cQuery += " AND " + RetSqlDel("SA1") + CRLF

	cQuery += "WHERE 1=1 " + CRLF
	cQuery += " AND " + RetSqlFil("SE1") + CRLF
	cQuery += " AND SA1.A1_GRPVEN = '" + cGrupo + "' " + CRLF
	cQuery += " AND SE1.E1_EMISSAO >= '" + DTOS(dDatabase - 90) + "' " + CRLF
	cQuery += " AND " + RetSqlDel("SE1") + CRLF
	cQuery += " AND SE1.E1_TIPO = 'NF' " + CRLF

	TcQuery cQuery NEW Alias &cAlias

	(cAlias)->(DbGoTop())

	If !(cAlias)->(Eof())
		lAtivo := .T.
	EndIf

	(cAlias)->(DbCloseArea())

Return lAtivo

Static Function SetStatus(cPedido, cStatus, cObs)

	DbSelectArea("SC5")
	DbSetOrder(1) // normalmente  ndice por FILIAL+NUM
	If DbSeek(cFilproc + cPedido)

		RecLock("SC5", .F.)

		SC5->C5_ZSTATUS := cStatus
		SC5->C5_ZMENSTA := cObs

		MsUnlock()

	Else
		// opcional: log de erro
		ConOut("Pedido nao encontrado: " + cPedido)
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

Static Function MBREGAZIX(cCli,cLojaCli)
	Local dHoje        := ddatabase
	Local dUltAzix     := Ctod("")
	Local dUltSimples  := Ctod("")
	Local aEstadosSuf  := {"AM","RR","AP","AC","RO","TO"}
	Local aArea := GetArea()
	// Flags de controle
	Local lRecReceita  := .F.
	Local lRecSintegra := .F.
	Local lRecSimples  := .F.
	Local lRecSuframa  := .F.

	Local cMsgRet      := ""

	dbSelectArea('SA1')
	dbSetOrder(1)
	If dbSeek(xFilial('SA1') + cCli+cLojaCli)
		// ==================================================
		// REGRA 1 - Receita Federal e Sintegra (3 meses)
		// Campo: A1_ZZDTCON
		// ==================================================
		If !Empty(SA1->A1_ZZDTCON)
			dUltAzix := SA1->A1_ZZDTCON
		EndIf

		If Empty(SA1->A1_ZZDTCON) .Or. (dHoje - dUltAzix) > 90

			ProcRegua(2)
			IncProc("Consultando Receita Federal (Azix)...")
			U_MBCONSULT("1", SA1->A1_CGC, SA1->A1_EST)
			lRecReceita := .T.

			IncProc("Consultando Sintegra (Azix)...")
			U_MBCONSULT("3", SA1->A1_CGC, SA1->A1_EST)
			lRecSintegra := .T.
			ProcRegua(0)

		EndIf

		// ==================================================
		// REGRA 2 - Simples Nacional (1 ano)
		// Campo: A1_UDTSIMP
		// ==================================================

		If !Empty(SA1->A1_UDTSIMP)
			dUltSimples := SA1->A1_UDTSIMP
		EndIf

		If Empty(SA1->A1_UDTSIMP) .Or. (dHoje - dUltSimples) > 365 .or. year(SA1->A1_UDTSIMP) < Year(ddatabase)

			ProcRegua(1)
			IncProc("Consultando Simples Nacional (Azix)...")
			U_MBCONSULT("2", SA1->A1_CGC, SA1->A1_EST)
			lRecSimples := .T.
			ProcRegua(0)

		EndIf

		// ==================================================
		// REGRA 3 - Estados com Suframa
		// Campo: A1_EST
		// ==================================================

		If AScan(aEstadosSuf, AllTrim(SA1->A1_EST)) > 0

			ProcRegua(1)
			IncProc("Consultando Suframa...")
			U_MBCONSULT("4", SA1->A1_CGC, SA1->A1_EST)
			lRecSuframa := .T.
			ProcRegua(0)

		EndIf

		// ==================================================
		// MENSAGEM FINAL AO USU RIO
		// ==================================================

		If lRecReceita
			cMsgRet += "- Receita Federal" + Chr(13)
		EndIf

		If lRecSintegra
			cMsgRet += "- Sintegra" + Chr(13)
		EndIf

		If lRecSimples
			cMsgRet += "- Simples Nacional" + Chr(13)
		EndIf

		If lRecSuframa
			cMsgRet += "- Suframa" + Chr(13)
		EndIf

		If Empty(cMsgRet)
			MsgInfo("Nenhuma consulta foi necess ria para este cliente.", "Valida  o de Consultas")
		Else
			MsgInfo("As seguintes consultas foram realizadas:" + Chr(13) + Chr(13) + cMsgRet, ;
				"Valida  o de Consultas")
		EndIf

	Endif

	If  dHoje - SA1->A1_UDTSIMP <= 365 .and. year(SA1->A1_UDTSIMP) >= Year(ddatabase);
			.and. (dHoje - SA1->A1_ZZDTCON) <= 90

		If SA1->A1_XATSIMP == "N" .OR. SA1->A1_XATSINT == "N"
			SetStatus(cNumPed, "30", "Bloqueado Simples/Sintegra")
		EndIf
        
	Else
		SetStatus(cNumPed, "30", cMsgRet)
	EndIf

	RestArea(aArea)

Return
