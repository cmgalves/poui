#include "FWMVCDEF.CH"
#include "topconn.ch"
#include "tbiconn.ch"
#include "Totvs.ch"
#include "rwmake.ch"

/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  ³MBBROINT  ºAutor  ³     Bruno Zanchin  º Data ³ 30/07/22    º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Montagem da tela para integrar com AZIX                    º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/

User Function MBBROSA2()
	local lMarcar     := .F.
	private cArqTrb   := ""
	private cAliasTrb := "TRBVEN"
	Private oMark     := nil
	Private aRotina   := Menudef() //Se FORN criar menus via MenuDef

	FwMsgRun(NIL, {|| montaTabTemp() }, "Processando", "Montando tabela temporario com as inFORNmações")

	//Criando o MarkBrow
	oMark := FWMarkBrowse():New()

	oMark:SetAlias(cAliasTrb)
	oMark:SetFieldMark("OK")
	oMark:SetSemaphore(.T.)
	oMark:SetDescription('Seleção de Fornecedores')
	oMark:SetTemporary()
	oMark:SetUseFilter(.t.)

	//Setando Legenda
	//oMark:AddLegend( "ZZ1->ZZ1_COD <= '000005'", "GREEN",	"Menor ou igual a 5" )
	//oMark:AddLegend( "ZZ1->ZZ1_COD >  '000005'", "RED",	"Maior que 5" )

	oMark:SetColumns(addFildObj("FORN"		    ,"Fornecedor"		,06,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("NOME"			,"Nome"			,60,"@!"					,0,050,0))
	oMark:SetColumns(addFildObj("CGC"			,"CNPJ"			,15,"@!"					,0,050,0))


	oMark:bAllMark := { || InvertMark(oMark:Mark(),lMarcar := !lMarcar ), oMark:Refresh(.T.)  }

	oMark:AddFilter("FORN","",.T.,.F.)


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
	ADD OPTION aRotina TITLE 'Consulta Receita Federal'  ACTION 'FwMsgRun(NIL, {|| U_Procsa2("1") }, "Processando", "Consultando Receita Federal...")'     OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE 'Consulta Simples Nacional'  ACTION 'FwMsgRun(NIL, {|| U_Procsa2("2") }, "Processando", "Consultando Simples Nacional...")'     OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE 'Consulta Sintegra'  ACTION 'FwMsgRun(NIL, {|| U_Procsa2("3") }, "Processando", "Consultando Sintegra...")'     OPERATION 2 ACCESS 0
	//ADD OPTION aRotina TITLE 'Consulta Suframa'    ACTION 'FwMsgRun(NIL, {|| U_Procsa2("4") }, "Processando", "Consultando Suframa...")'        OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE 'Pesquisar'    ACTION 'FwMsgRun(NIL, {|| u_pes2CNPJ() }, "Processando", "Pesquisar")'    OPERATION 2 ACCESS 0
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
    [n][11] Code-Block de execução do duplo FORNque
    [n][12] Variável a ser utilizada na edição (ReadVar)
    [n][13] Code-Block de execução do FORNque no header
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

	cQuery := "SELECT SA2.A2_COD, SA2.A2_NOME, SA2.A2_CGC, SA2.A2_EST "
	cQuery += "	FROM  "+RetSqlName("SA2")+ " SA2 "
	cQuery += "WHERE SA2.D_E_L_E_T_ = '' AND SA2.A2_MSBLQL <> '1' "
	cQuery += "ORDER BY A2_COD"

	cQuery := ChangeQuery(cQuery)

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry)

	TcSetField(cAliasQry,"E3_EMISSAO","D",8,0)

	While (cAliasQry)->(!Eof())

		Aadd(aArray,{(cAliasQry)->A2_COD, (cAliasQry)->A2_NOME, (cAliasQry)->A2_CGC, (cAliasQry)->A2_EST })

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
	AAdd(aCampos,{"FORN"           ,"C",006,0})
	AAdd(aCampos,{"NOME"           ,"C",060,0})
	AAdd(aCampos,{"CGC"           ,"C",015,0})
	AAdd(aCampos,{"EST"           ,"C",002,0})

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
	IndRegua(cAliasTrb, cIndice1, "FORN",,, "FORN")

	//Fecha todos os índices da área de trabalho corrente.
	dbClearIndex()

	//Criando indice 1
	dbSetIndex(cIndice1+OrdBagExt())

	aDados := montaQuery()

	FOR nX := 1 to Len(aDados)
		RecLock(cAliasTrb,.T.)
		(cAliasTrb)->OK        := SPACE(2)
		(cAliasTrb)->FORN      := aDados[nX][01]
		(cAliasTrb)->NOME  	   := aDados[nX][02]
		(cAliasTrb)->CGC       := aDados[nX][03]
		(cAliasTrb)->EST       := aDados[nX][04]

	next nX

Return

/*/{Protheus.doc} procvend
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
User function Procsa2(cTipo)
	local nCont		:= 0
	local cCNPJ		:= ""
	Local cEst 		:= ""

	(cAliasTrb)->( DbSetOrder(1) )
	(cAliasTrb)->( DbGoTop() )



	While !(cAliasTrb)->(Eof())

		If !Empty((cAliasTrb)->OK) //verifica se foi marcado
			cCNPJ := (cAliasTrb)->CGC
			cEst := (cAliasTrb)->EST
			nCont++

			U_CONSULTSA2(cTipo,cCNPJ,cEst)
		Endif

		(cAliasTrb)->( dbSkip() )
	EndDo

	if nCont == 0
		Alert("Nenhum item foi selecionado, verifique")
		return
	Endif

Return
User Function pes2CNPJ()
	local nLinha := 0

	if pergunta()

		cCNPJ := MV_PAR01

		(cAliasTrb)->(DbGoTop())

		While (cAliasTrb)->(!Eof())
			nLinha += 1
			if Alltrim((cAliasTrb)->CGC) == cCNPJ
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
	Local cArquivo := Space(14)

	aAdd(aPergs, {1, "CNPJ",     cArquivo, "", ".T.", "",    ".T.", 120, .T.})

return ParamBox(aPergs, "Informe os parâmetros")
