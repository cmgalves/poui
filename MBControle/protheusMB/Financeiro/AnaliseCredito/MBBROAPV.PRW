#include "FWMVCDEF.CH"
#include "topconn.ch"
#include "tbiconn.ch"
#include "Totvs.ch"
#include "rwmake.ch"

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  U_MBBROAPV ºAutor  ³     Bruno Zanchin  º Data ³ 30/07/22    º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Montagem da tela para aprovação de pedidos de venda        º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/

User Function MBBROAPV()
	local lMarcar     := .F.
	private cArqTrb   := ""
	private cAliasTrb := "TRBVEN"
	Private oMark     := nil
	Private aRotina   := Menudef() //Se for criar menus via MenuDef

	FwMsgRun(NIL, {|| montaTabTemp() }, "Processando", "Montando tabela temporario com as informações")

	//Criando o MarkBrow
	oMark := FWMarkBrowse():New()

	oMark:SetAlias(cAliasTrb)
	oMark:SetFieldMark("OK")
	oMark:SetSemaphore(.T.)
	oMark:SetDescription('Seleção de Pedidos')
	oMark:SetTemporary()
	oMark:SetUseFilter(.t.)

	//Setando Legenda
	//oMark:AddLegend( "ZZ1->ZZ1_COD <= '000005'", "GREEN",	"Menor ou igual a 5" )
	//oMark:AddLegend( "ZZ1->ZZ1_COD >  '000005'", "RED",	"Maior que 5" )

	oMark:SetColumns(addFildObj("NUM"		        ,"Numero"		,06,"@!"					,0,006,0))
	oMark:SetColumns(addFildObj("CLIENTE"			,"Cliente"		,06,"@!"					,0,006,0))
	oMark:SetColumns(addFildObj("LOJACLI"			,"Loja"			,02,"@!"					,0,002,0))
	oMark:SetColumns(addFildObj("EMISSAO"		    ,"Emissao"		,08,""				       	,0,008,0))
	oMark:SetColumns(addFildObj("NOME"			    ,"Nome"			,60,"@!"					,0,060,0))
	oMark:SetColumns(addFildObj("ZTOTPED"			,"Total"		,12,"@E 9,999,999.9999"     ,0,012,4))


	oMark:bAllMark := { || InvertMark(oMark:Mark(),lMarcar := !lMarcar ), oMark:Refresh(.T.)  }

	oMark:AddFilter("NUM","",.T.,.F.)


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
	//Public cDtDe	:= Space(10)
	//Public cDtAte	:= Space(10)
	Public dDtDe	:= STOD("")
	Public dDtAte	:= STOD("")

	//Criação das opções
	ADD OPTION aRotina TITLE 'Aprovar Pedido'  ACTION 'FwMsgRun(NIL, {|| U_AprovPed() }, "Processando", "Aprovando pedidos, aguarde...")'     OPERATION 2 ACCESS 0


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

	Local aArray	:= {}
	Local cQuery    := ""
	private cAliasQry := ""

	cAliasQry := GetNextAlias()

	cQuery := "SELECT C5_NUM, C5_CLIENTE, C5_LOJACLI, C5_EMISSAO, A1_NOME, C5_ZTOTPED "
	cQuery += "	FROM  "+RetSqlName("SC5")+ " SC5 "
	cQuery += " LEFT JOIN  "+RetSqlName("SA1")+ " SA1 "
	cQuery += " ON A1_COD = C5_CLIENTE AND A1_LOJA = C5_LOJACLI AND SA1.D_E_L_E_T_ = '' "
	cQuery += " WHERE SC5.D_E_L_E_T_ = '' AND C5_ZSTATUS = '40' AND C5_NOTA = '' "
	cQuery += " ORDER BY C5_NUM "

	cQuery := ChangeQuery(cQuery)

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry)

	TcSetField(cAliasQry,"C5_EMISSAO","D",8,0)

	While (cAliasQry)->(!Eof())

		Aadd(aArray,{(cAliasQry)->C5_NUM, (cAliasQry)->C5_CLIENTE, (cAliasQry)->C5_LOJACLI, (cAliasQry)->C5_EMISSAO, (cAliasQry)->A1_NOME , (cAliasQry)->C5_ZTOTPED })

		(cAliasQry)->(dbSkip())
	EndDo

	(cAliasQry)->(dbCloseArea())

Return(aArray)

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
	AAdd(aCampos,{"NUM"           ,"C",006,0})
	AAdd(aCampos,{"CLIENTE"       ,"C",006,0})
	AAdd(aCampos,{"LOJACLI"       ,"C",002,0})
	AAdd(aCampos,{"EMISSAO"       ,"D",008,0})
	AAdd(aCampos,{"NOME"          ,"C",060,0})
	AAdd(aCampos,{"ZTOTPED"       ,"N",012,4})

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
	IndRegua(cAliasTrb, cIndice1, "NUM",,, "NUM")

	//Fecha todos os índices da área de trabalho corrente.
	dbClearIndex()

	//Criando indice 1
	dbSetIndex(cIndice1+OrdBagExt())

	aDados := montaQuery()

	For nX := 1 to Len(aDados)
		RecLock(cAliasTrb,.T.)
		(cAliasTrb)->OK          := SPACE(2)
		(cAliasTrb)->NUM         := aDados[nX][01]
		(cAliasTrb)->CLIENTE     := aDados[nX][02]
		(cAliasTrb)->LOJACLI     := aDados[nX][03]
		(cAliasTrb)->EMISSAO     := aDados[nX][04]
		(cAliasTrb)->NOME        := aDados[nX][05]
		(cAliasTrb)->ZTOTPED     := aDados[nX][06]

	next nX

Return

User function AprovPed()
	local nCont		:= 0
	local cNum		:= ""
	Local cCliente 		:= ""

	(cAliasTrb)->( DbSetOrder(1) )
	(cAliasTrb)->( DbGoTop() )



	While !(cAliasTrb)->(Eof())

		If !Empty((cAliasTrb)->OK) //verifica se foi marcado
			cNum := (cAliasTrb)->NUM
			cCliente := (cAliasTrb)->CLIENTE
			cLoja := (cAliasTrb)->LOJA
			nCont++

			lTitVenc := BuscVctoSe1(cCliente,cLoja)
			nTitAbert := BuscSldSe1(cCliente,cLoja)
		Endif

		(cAliasTrb)->( dbSkip() )
	EndDo

	if nCont == 0
		Alert("Nenhum item foi selecionado, verifique")
		return
	else
		Alert(cNum + " - " +cCliente)
	Endif

Return

Static Function BuscVctoSe1(cCodigo, cLoja)
	Local cQuery 	:= ""
	Local cAliasSe1	:= GetNextAlias()
	Local lVencto := .F.



	// Busca Saldo 12 Meses
	cQuery 	:= ""
	cAliasSe1	:= GetNextAlias()

	cQuery := "SELECT " + CRLF
	cQuery += "		SUM(E1_VALOR) AS E1_VALOR " + CRLF
	cQuery += "FROM " + RetSqlTab("SE1") + " " + CRLF
	cQuery += "WHERE 1=1 " + CRLF
	cQuery += "		AND " + RetSqlFil("SE1") + " " + CRLF
	cQuery += "		AND E1_CLIENTE = '" + cCodigo + "' " + CRLF
	cQuery += "		AND E1_LOJA = '" + cLoja + "' " + CRLF
	cQuery += "		AND E1_SALDO > 0 " + CRLF
	cQuery += "		AND E1_VENCTO >'" + DTOS(dDataBase) + "' " + CRLF
	cQuery += "	    AND " + RetSqlDel("SE1") + " " + CRLF

	TcQuery cQuery NEW Alias &cAliasSe1
	(cAliasSe1)->(DbGoTop())

	If (cAliasSe1)->(!Eof())
		nSldVencto := (cAliasSe1)->E1_VALOR
	Endif

	If nSldVencto > 0
		lVencto := .T.
	EndIf
	(cAliasSe1)->(DbCloseArea())

Return lVencto

Static Function BuscSldSe1(cCodigo, cLoja)
	Local cQuery 	:= ""
	Local cAliasSe1	:= GetNextAlias()
	Local nSaldo 	:= 0

	cQuery 	:= ""
	cAliasSe1	:= GetNextAlias()

	cQuery := "SELECT " + CRLF
	cQuery += "		SUM(E1_VALOR) AS E1_VALOR " + CRLF
	cQuery += "FROM " + RetSqlTab("SE1") + " " + CRLF
	cQuery += "WHERE 1=1 " + CRLF
	cQuery += "		AND " + RetSqlFil("SE1") + " " + CRLF
	cQuery += "		AND E1_CLIENTE = '" + cCodigo + "' " + CRLF
	cQuery += "		AND E1_LOJA = '" + cLoja + "' " + CRLF
	cQuery += "		AND E1_SALDO > 0 " + CRLF
	cQuery += "	    AND " + RetSqlDel("SE1") + " " + CRLF

	TcQuery cQuery NEW Alias &cAliasSe1
	(cAliasSe1)->(DbGoTop())

	If (cAliasSe1)->(!Eof())
		nSaldo += (cAliasSe1)->E1_VALOR
	Endif

	(cAliasSe1)->(DbCloseArea())

Return nSaldo
