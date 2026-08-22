#include "Totvs.ch"
#include "FWMVCDEF.CH"
#include "topconn.ch"
#include "tbiconn.ch"

// relatorio a ser chamado U_OPMB(cOP)

/*/{Protheus.doc} PMBROT01
  (long_description)
  @type  Static Function
  @author user
  @since 15/04/2021
  @version version
  @param param_name, param_type, param_descr
  @return return_var, return_type, return_description
  @example
  (examples)
  @see (links_or_references)
  /*/
User Function PMBROT01()
	local lMarcar     := .F.
	private cArqTrb   := ""
	private cAliasTrb := "TRBOP"
	Private oMark     := nil
	Private aRotina   := Menudef() //Se for criar menus via MenuDef

	FwMsgRun(NIL, {|| montaTabTemp() }, "Processando", "Montando tabela temporario com as informações")

	//Criando o MarkBrow
	oMark := FWMarkBrowse():New()

	oMark:SetAlias(cAliasTrb)
	oMark:SetFieldMark("OK")
	oMark:SetSemaphore(.T.)
	oMark:SetDescription('Seleção de Ordem de Producao')
	oMark:SetTemporary()
	oMark:SetUseFilter(.t.)

	//Setando Legenda
	//oMark:AddLegend( "ZZ1->ZZ1_COD <= '000005'", "GREEN",	"Menor ou igual a 5" )
	//oMark:AddLegend( "ZZ1->ZZ1_COD >  '000005'", "RED",	"Maior que 5" )

	oMark:SetColumns(addFildObj("OP"            ,"Op"             ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("PROD"          ,"Produto"        ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("REFDESCRIC"    ,"Descricao"      ,03,"@!"					,0,050,0))
	oMark:SetColumns(addFildObj("ARM"           ,"Armazem"        ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("EMISSAO"       ,"Emissao"        ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("QTDE"          ,"Quantidade"     ,03,"@E 999,999,999.99"	,0,010,0))
	oMark:SetColumns(addFildObj("ENTREGUE"      ,"Entregue"       ,03,"@E 999,999,999.99"	,0,010,0))
	oMark:SetColumns(addFildObj("SALDO"         ,"Saldo"          ,03,"@E 999,999,999.99"	,0,010,0))
	oMark:SetColumns(addFildObj("ESTOQUE"       ,"Estoque"        ,03,"@E 999,999,999.99"	,0,010,0))
	oMark:SetColumns(addFildObj("UM"            ,"Um"             ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("GRUPO"         ,"Grupo"          ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("TIPO"          ,"Tipo"           ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("CONTA"         ,"Conta"          ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("SLDANTEC"      ,"Sld. Antec"     ,03,"@E 999,999,999.99"	,0,010,0))
	oMark:SetColumns(addFildObj("AREAMONTAG"    ,"Area Montagem"  ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("RECURSO"       ,"Recurso"        ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("CAVIDADES"     ,"Cavidades"      ,03,"@E 9999999"			,0,010,0))
	oMark:SetColumns(addFildObj("CICLOPADRA"    ,"CiCloPadrao"    ,03,"@E 9999999"			,0,010,0))
	oMark:SetColumns(addFildObj("PESOBRUTO"     ,"PEso Bruto"     ,03,"@E 9999.999"			,0,010,0))
	oMark:SetColumns(addFildObj("SITUACAO"      ,"Situação"       ,03,"@E 9999.999"			,0,010,0))
	oMark:SetColumns(addFildObj("REFOBS"        ,"Obs"            ,03,"@!"					,0,050,0))
	oMark:SetColumns(addFildObj("PACOTES"       ,"Pacotes"        ,03,"@E 9999.999"			,0,010,0))

	//oMark:AddButton("Legenda" , { || FwMsgRun(NIL, {|| procop() }, "Processando", "Montando tabela temporario com as informações") },,,, .F., 2 )

	oMark:bAllMark := { || InvertMark(oMark:Mark(),lMarcar := !lMarcar ), oMark:Refresh(.T.)  }

	oMark:AddFilter("OP","",.T.,.F.)


	//Ativando a janela
	oMark:Activate()

	oMark:oBrowse:Setfocus() //Seta o foco na grade

	//Limpar o arquivo temporário
	If !Empty(cArqTrb)
		Ferase(cArqTrb+GetDBExtension())
		Ferase(cArqTrb+OrdBagExt())
		cArqTrb := ""
		(cAliasTrb)->(DbCloseArea())
	Endif

Return


Static Function MenuDef()
	Local aRotina := {}

	//Criação das opções
	ADD OPTION aRotina TITLE 'Imprimir OP'  ACTION 'FwMsgRun(NIL, {|| u_procop() }, "Processando", "Gerando o pdf")'     OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE 'Pesquisar'    ACTION 'FwMsgRun(NIL, {|| u_pestable() }, "Processando", "Pesquisar")'        OPERATION 2 ACCESS 0

Return aRotina

//Static Function ModelDef()
//Return FWLoadModel('zModel1')

//Static Function ViewDef()
//Return FWLoadView('zModel1')

/*/{Protheus.doc} addFildObj
  (long_description)
  @type  Static Function
  @author user
  @since 15/04/2021
  @version version
  @param param_name, param_type, param_descr
  @return return_var, return_type, return_description
  @example
  (examples)
  @see (links_or_references)
  /*/
Static Function addFildObj(cCampo,cTitulo,nArrData,cPicture,nAlign,nSize,nDecimal)
	Local aColumn
	Local bData       := {||}
	Default nAlign    := 1
	Default nSize     := 20
	Default nDecimal  := 0
	Default nArrData  := 0

	If nArrData > 0
		bData := &("{||" + cCampo +"}") //&("{||oBrowse:DataArray[oBrowse:At(),"+STR(nArrData)+"]}")
	EndIf

    /* Array da coluna
    [n][01] Título da coluna
    [n][02] Code-Block de carga dos dados
    [n][03] Tipo de dados
    [n][04] Máscara
    [n][05] Alinhamento (0=Centralizado, 1=Esquerda ou 2=Direita)
    [n][06] Tamanho
    [n][07] Decimal
    [n][08] Indica se permite a edição
    [n][09] Code-Block de validação da coluna após a edição
    [n][10] Indica se exibe imagem
    [n][11] Code-Block de execução do duplo clique
    [n][12] Variável a ser utilizada na edição (ReadVar)
    [n][13] Code-Block de execução do clique no header
    [n][14] Indica se a coluna está deletada
    [n][15] Indica se a coluna será exibida nos detalhes do Browse
    [n][16] Opções de carga dos dados (Ex: 1=Sim, 2=Não)
    */
	aColumn := {cTitulo,bData,,cPicture,nAlign,nSize,nDecimal,.F.,{||.T.},.F.,{||.T.},NIL,{||.T.},.F.,.F.,{}}
Return {aColumn}

/*/{Protheus.doc} InvertMark
  Função para marcar/desmarcar todos os registros do grid
  @type  Static Function
  @author user
  @since 15/04/2021
  @version version
  @param param_name, param_type, param_descr
  @return return_var, return_type, return_description
  @example
  (examples)
  @see (links_or_references)
  /*/
//
Static Function InvertMark(cMarca,lMarcar)

	dbSelectArea(cAliasTrb)
	(cAliasTrb)->( dbGoTop() )

	While !(cAliasTrb)->( Eof() )
		RecLock( (cAliasTrb), .F. )
		(cAliasTrb)->SELECT := IIf( lMarcar, cMarca, '  ' )
		MsUnlock()
		(cAliasTrb)->( dbSkip() )
	EndDo

Return .T.

/*/{Protheus.doc} montaQuery
  (long_description)
  @type  Static Function
  @author user
  @since 15/04/2021
  @version version
  @param param_name, param_type, param_descr
  @return return_var, return_type, return_description
  @example
  (examples)
  @see (links_or_references)
  /*/
Static Function montaQuery()
	local cQuery  := ""
	local cAlias  := getNextAlias()
	local aRet    := {}
	local aTemp   := {}

	cQuery  := "SELECT distinct" + CRLF
	cQuery  += "	0 SELEC, " + CRLF
	cQuery  += "	rtrim(C2_NUM) + rtrim(C2_ITEM) + rtrim(C2_SEQUEN) OP, " + CRLF
	cQuery  += "	rtrim(C2_PRODUTO) PROD, " + CRLF
	cQuery  += "	rtrim(C2_LOCAL) ARM, " + CRLF
	cQuery  += "	CONVERT(VARCHAR(10), CAST(C2_EMISSAO AS DATETIME), 103) EMISSAO, " + CRLF
	cQuery  += "	C2_QUANT QTDE, " + CRLF
	cQuery  += "	C2_QUJE ENTREGUE," + CRLF
	cQuery  += "	CASE WHEN C2_QUANT < C2_QUJE THEN 0 ELSE " + CRLF
	cQuery  += "	C2_QUANT - C2_QUJE END SALDO," + CRLF
	cQuery  += "	B2_QATU ESTOQUE, " + CRLF
	cQuery  += "	C2_UM UM, " + CRLF
	cQuery  += "	B1_GRUPO GRUPO," + CRLF
	cQuery  += "	B1_TIPO TIPO, " + CRLF
	cQuery  += "	rtrim(B1_CONTA) CONTA, " + CRLF
	cQuery  += "	ISNULL(ANTEC, 0) SLDANTEC, " + CRLF
	cQuery  += "	CASE B1_ZZMONTA" + CRLF
	cQuery  += "		WHEN '1' THEN 'Producao'" + CRLF
	cQuery  += "		WHEN '2' THEN 'Embalagem'" + CRLF
	cQuery  += "		WHEN '3' THEN 'Area PI'" + CRLF
	cQuery  += "		ELSE 'SEM DEF'" + CRLF
	cQuery  += "	END areaMontagem, " + CRLF
	cQuery  += "	isnull(recurso, '') recurso," + CRLF
	cQuery  += "	isnull(cav, 0) cavidades, " + CRLF
	cQuery  += "	isnull(ciclo, 0) cicloPadrao," + CRLF
	cQuery  += "	rtrim(B1_DESC) refDescricao, " + CRLF
	cQuery  += "	B1_PESBRU pesoBruto," + CRLF
	cQuery  += "	0 situacao," + CRLF
	cQuery  += "	rtrim(C2_OBS) refObs," + CRLF
	cQuery  += "	B1_CONV  pacotes" + CRLF
	cQuery  += "FROM" + CRLF
	cQuery  += "	ERPPROD..SC2010 A WITH (NOLOCK) INNER JOIN" + CRLF
	cQuery  += "	ERPPROD..SB2010 B WITH (NOLOCK) ON" + CRLF
	cQuery  += "	C2_PRODUTO = B2_COD AND" + CRLF
	cQuery  += "	C2_LOCAL = B2_LOCAL INNER JOIN" + CRLF
	cQuery  += "	ERPPROD..SB1010 C WITH (NOLOCK) ON" + CRLF
	cQuery  += "	C2_PRODUTO = B1_COD LEFT JOIN" + CRLF
	cQuery  += "	(" + CRLF
	cQuery  += "		SELECT " + CRLF
	cQuery  += "			D3_OP OPS, SUM(D3_ZANTECI) ANTEC " + CRLF
	cQuery  += "		FROM " + CRLF
	cQuery  += "			ERPPROD..SD3010 WITH (NOLOCK)  " + CRLF
	cQuery  += "		WHERE " + CRLF
	cQuery  += "			D3_ZANTECI > 0 AND" + CRLF
	cQuery  += "			D3_TM = '013' AND" + CRLF
	cQuery  += "			D_E_L_E_T_ = '' " + CRLF
	cQuery  += "		GROUP BY" + CRLF
	cQuery  += "			D3_OP" + CRLF
	cQuery  += "	)D ON" + CRLF
	cQuery  += "	rtrim(C2_NUM) + rtrim(C2_ITEM) + rtrim(C2_SEQUEN) = OPS left JOIN" + CRLF
	cQuery  += "	PCFactory..vw_PcpMaquinasOP E ON" + CRLF
	cQuery  += "	rtrim(C2_NUM) + rtrim(C2_ITEM) + rtrim(C2_SEQUEN) = op COLLATE Latin1_General_BIN left join" + CRLF
	cQuery  += "	PCFactory..vw_PcpMaquinasOPCiclo F on" + CRLF
	cQuery  += "	recurso = rec and" + CRLF
	cQuery  += "	rtrim(C2_PRODUTO) = ref  COLLATE Latin1_General_BIN" + CRLF
	cQuery  += "WHERE " + CRLF
	cQuery  += "	C2_DATRF = '' AND " + CRLF
	cQuery  += "	A.D_E_L_E_T_ = '' AND " + CRLF
	cQuery  += "	B.D_E_L_E_T_ = '' AND " + CRLF
	cQuery  += "	C.D_E_L_E_T_ = '' AND " + CRLF
	cQuery  += "	C2_FILIAL = '01' AND " + CRLF
	cQuery  += "	B2_FILIAL = '01' AND " + CRLF
	cQuery  += "	B1_FILIAL = '01'" + CRLF
	//cQuery  += "	order by rtrim(C2_NUM) + rtrim(C2_ITEM) + rtrim(C2_SEQUEN) desc"
	cQuery  += "	order by OP desc"
	MemoWrite("c:\TEMP\PMBROT01.txt", cQuery)
	TCQUERY cQuery NEW ALIAS (cAlias)

	While (cAlias)->(!Eof())

		aTemp := {}
		AAdd(aTemp,(cAlias)->OP           ) //01
		AAdd(aTemp,(cAlias)->PROD         ) //02
		AAdd(aTemp,(cAlias)->ARM          ) //03
		AAdd(aTemp,(cAlias)->EMISSAO      ) //04
		AAdd(aTemp,(cAlias)->QTDE         ) //05
		AAdd(aTemp,(cAlias)->ENTREGUE     ) //06
		AAdd(aTemp,(cAlias)->SALDO        ) //07
		AAdd(aTemp,(cAlias)->ESTOQUE      ) //08
		AAdd(aTemp,(cAlias)->UM           ) //09
		AAdd(aTemp,(cAlias)->GRUPO        ) //10
		AAdd(aTemp,(cAlias)->TIPO         ) //11
		AAdd(aTemp,(cAlias)->CONTA        ) //12
		AAdd(aTemp,(cAlias)->SLDANTEC     ) //13
		AAdd(aTemp,(cAlias)->areaMontag   ) //14
		AAdd(aTemp,(cAlias)->recurso      ) //15
		AAdd(aTemp,(cAlias)->cavidades    ) //16
		AAdd(aTemp,(cAlias)->cicloPadra   ) //17
		AAdd(aTemp,(cAlias)->refDescric   ) //18
		AAdd(aTemp,(cAlias)->pesoBruto    ) //19
		AAdd(aTemp,(cAlias)->situacao     ) //20
		AAdd(aTemp,(cAlias)->refObs       ) //21
		AAdd(aTemp,(cAlias)->pacotes      ) //22

		aAdd(aRet, aTemp)

		(cAlias)->(DbSkip())
	End

	(cAlias)->(DbCloseArea())

	//aSort(aRet, , , {|x, y| x[4] < y[4]})

Return(aRet)

/*/{Protheus.doc} montaTabTemp
  (long_description)
  @type  Static Function
  @author user
  @since 15/04/2021
  @version version
  @param param_name, param_type, param_descr
  @return return_var, return_type, return_description
  @example
  (examples)
  @see (links_or_references)
  /*/
Static Function montaTabTemp()
	local aDados  := {}
	local nX      := 0
	local aCampos := {}

	//Criar a tabela temporária
	AAdd(aCampos,{"OK"            ,"C",002,0})
	AAdd(aCampos,{"OP"            ,"C",015,0})
	AAdd(aCampos,{"PROD"          ,"C",015,0})
	AAdd(aCampos,{"ARM"           ,"C",015,0})
	AAdd(aCampos,{"EMISSAO"       ,"C",015,0})
	AAdd(aCampos,{"QTDE"          ,"N",012,2})
	AAdd(aCampos,{"ENTREGUE"      ,"N",012,2})
	AAdd(aCampos,{"SALDO"         ,"N",012,2})
	AAdd(aCampos,{"ESTOQUE"       ,"N",012,2})
	AAdd(aCampos,{"UM"            ,"C",015,0})
	AAdd(aCampos,{"GRUPO"         ,"C",015,0})
	AAdd(aCampos,{"TIPO"          ,"C",015,0})
	AAdd(aCampos,{"CONTA"         ,"C",015,0})
	AAdd(aCampos,{"SLDANTEC"      ,"N",015,2})
	AAdd(aCampos,{"AREAMONTAG"    ,"C",015,0})
	AAdd(aCampos,{"RECURSO"       ,"C",015,0})
	AAdd(aCampos,{"CAVIDADES"     ,"N",015,2})
	AAdd(aCampos,{"CICLOPADRA"    ,"N",015,2})
	AAdd(aCampos,{"REFDESCRIC"    ,"C",015,0})
	AAdd(aCampos,{"PESOBRUTO"     ,"N",015,6})
	AAdd(aCampos,{"SITUACAO"      ,"N",015,2})
	AAdd(aCampos,{"REFOBS"        ,"C",015,0})
	AAdd(aCampos,{"PACOTES"       ,"N",015,2})
	AAdd(aCampos,{"INDICE"        ,"C",015,0})

	//Se o alias estiver aberto, fechar para evitar erros com alias aberto
	If (Select(cAliasTrb) <> 0)
		dbSelectArea(cAliasTrb)
		(cAliasTrb)->(dbCloseArea ())
	Endif

	//A função CriaTrab() retorna o nome de um arquivo de trabalho que ainda não existe e dependendo dos parâmetros passados, pode criar um novo arquivo de trabalho.
	cArqTrb   := CriaTrab(aCampos,.T.)

	//Criar indices
	cIndice1 := Alltrim(CriaTrab(,.F.))
	//cIndice1 := Left(cIndice1,5) + Right(cIndice1,2) + "A"

//Se indice existir excluir
	If File(cIndice1+OrdBagExt())
		FErase(cIndice1+OrdBagExt())
	EndIf

	dbUseArea(.T.,,cArqTrb,cAliasTrb,Nil,.F.)

	//A função IndRegua cria um índice temporário para o alias especificado, podendo ou não ter um filtro
	//IndRegua(cAliasTrb, cIndice1, "OP",,, "OP")
	IndRegua(cAliasTrb, cIndice1, "INDICE",,, "OP")

	//Fecha todos os índices da área de trabalho corrente.
	dbClearIndex()

	//Criando indice 1
	dbSetIndex(cIndice1+OrdBagExt())

	aDados := montaQuery()

	For nX := 1 to Len(aDados)
		RecLock(cAliasTrb,.T.)
		(cAliasTrb)->OK           := SPACE(2)
		(cAliasTrb)->OP           := aDados[nX][01]
		(cAliasTrb)->PROD         := aDados[nX][02]
		(cAliasTrb)->ARM          := aDados[nX][03]
		(cAliasTrb)->EMISSAO      := aDados[nX][04]
		(cAliasTrb)->QTDE         := aDados[nX][05]
		(cAliasTrb)->ENTREGUE     := aDados[nX][06]
		(cAliasTrb)->SALDO        := aDados[nX][07]
		(cAliasTrb)->ESTOQUE      := aDados[nX][08]
		(cAliasTrb)->UM           := aDados[nX][09]
		(cAliasTrb)->GRUPO        := aDados[nX][10]
		(cAliasTrb)->TIPO         := aDados[nX][11]
		(cAliasTrb)->CONTA        := aDados[nX][12]
		(cAliasTrb)->SLDANTEC     := aDados[nX][13]
		(cAliasTrb)->AREAMONTAG   := aDados[nX][14]
		(cAliasTrb)->RECURSO      := aDados[nX][15]
		(cAliasTrb)->CAVIDADES    := aDados[nX][16]
		(cAliasTrb)->CICLOPADRA   := aDados[nX][17]
		(cAliasTrb)->REFDESCRIC   := aDados[nX][18]
		(cAliasTrb)->PESOBRUTO    := aDados[nX][19]
		(cAliasTrb)->SITUACAO     := aDados[nX][20]
		(cAliasTrb)->REFOBS       := aDados[nX][21]
		(cAliasTrb)->PACOTES      := aDados[nX][22]
		(cAliasTrb)->INDICE       := StrZero(nX,15)
		(cAliasTrb)->(MsUnLock())
	next nX

Return

/*/{Protheus.doc} procop
  (long_description)
  @type  Static Function
  @author user
  @since 15/04/2021
  @version version
  @param param_name, param_type, param_descr
  @return return_var, return_type, return_description
  @example
  (examples)
  @see (links_or_references)
  /*/
User function procop()
	local nCont := 0
	local cOP   := ""

	(cAliasTrb)->( DbSetOrder(1) )
	(cAliasTrb)->( DbGoTop() )

	While !(cAliasTrb)->(Eof())

		If !Empty((cAliasTrb)->OK) //verifica se foi marcado
			cOP := Substr((cAliasTrb)->OP,1,11)
			nCont++

			U_OPMB(cOP,(cAliasTrb)->CAVIDADES,(cAliasTrb)->CICLOPADRA, (cAliasTrb)->RECURSO)
		Endif

		(cAliasTrb)->( dbSkip() )
	EndDo

	if nCont == 0
		Alert("Nenhum item foi selecionado, verifique")
		return
	Endif

Return

/*/{Protheus.doc} pesquisar
	(long_description)
	@type  Static Function
	@author user
	@since 13/07/2021
	@version version
	@param param_name, param_type, param_descr
	@return return_var, return_type, return_description
	@example
	(examples)
	@see (links_or_references)
	/*/
User Function pestable()
	local nLinha := 0

	if pergunta()

		cOP := MV_PAR01

		(cAliasTrb)->(DbGoTop())

		While (cAliasTrb)->(!Eof())
			nLinha += 1
			if Alltrim((cAliasTrb)->OP) == cOP
				RecLock(cAliasTrb, .F.)
				(cAliasTrb)->OK := oMark:mark()
				(cAliasTrb)->(MsUnLock())
				oMark:goto(nLinha)
				EXIT
			endif
			(cAliasTrb)->(DbSkip())
		end

		oMark:refresh()
	endif

Return

Static Function pergunta()
	Local aPergs   := {}
	Local cArquivo := Space(11)

	aAdd(aPergs, {1, "Ordem de Producao",     cArquivo, "", ".T.", "",    ".T.", 120, .T.})

return ParamBox(aPergs, "Informe os parâmetros")
