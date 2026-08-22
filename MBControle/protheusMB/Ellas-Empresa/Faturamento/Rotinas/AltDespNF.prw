#include "Totvs.ch"
#include "FWMVCDEF.CH"
#include "topconn.ch"
#include "tbiconn.ch"
#INCLUDE "protheus.ch"
/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  INFDESPNF  ºAutor  ³ Tiago Stocco       º Data ³    27/05/21 º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ INFORMAAR Despacho da nota fiscal nao transmitida		  º±±
±±º          ³                                                            º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³ ELLAS - MB   		                                      º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/

User Function INFDESPNF()

	local lMarcar     := .F.
	private cArqTrb   := ""
	private cAliasTrb := "TRBNF"
	Private oMark     := nil
	Private aRotina   := Menudef() //Se for criar menus via MenuDef

	FwMsgRun(NIL, {|| montaTabTemp() }, "Processando", "Selecionando as informações")

	//Criando o MarkBrow
	oMark := FWMarkBrowse():New()

	oMark:SetAlias(cAliasTrb)
	oMark:SetFieldMark("OK")
	oMark:SetSemaphore(.T.)
	oMark:SetDescription('Seleção da NF')
	oMark:SetTemporary()

	//Setando Legenda
	//oMark:AddLegend( "ZZ1->ZZ1_COD <= '000005'", "GREEN",	"Menor ou igual a 5" )
	//oMark:AddLegend( "ZZ1->ZZ1_COD >  '000005'", "RED",	"Maior que 5" )

	oMark:SetColumns(addFildObj("NF"            ,"NotaFiscal"     ,09,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("SERIE"         ,"Serie"          ,03,"@!"					,0,010,0))
	oMark:SetColumns(addFildObj("CLIENTE"       ,"Cliente"        ,40,"@!"					,0,050,0))
	oMark:SetColumns(addFildObj("EMISSAO"       ,"Emissao"        ,03,"@!"					,0,010,0))
    oMark:SetColumns(addFildObj("EMBARQUE"      ,"Embarque"       ,40,"@!"					,0,050,0))
    oMark:SetColumns(addFildObj("TRANSPORT"     ,"Transportadora" ,40,"@!"					,0,050,0))
	oMark:bAllMark := { || InvertMark(oMark:Mark(),lMarcar := !lMarcar ), oMark:Refresh(.T.)  }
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
	ADD OPTION aRotina TITLE 'Em.Transporte'  ACTION 'FwMsgRun(NIL, {|| u_procNF1() }, "Processando", "Atualizando NF")'     OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE 'Disp.Retirada'  ACTION 'FwMsgRun(NIL, {|| u_procNF2() }, "Processando", "Atualizando NF")'     OPERATION 2 ACCESS 0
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

	cQuery  := "SELECT F2_DOC," + CRLF
	cQuery  += "	F2_SERIE, " + CRLF
	cQuery  += "	A1_NOME, " + CRLF
	cQuery  += "	CONVERT(VARCHAR(10), CAST(F2_EMISSAO AS DATETIME), 103) EMISSAO, " + CRLF
	cQuery  += "	F2_XEMBARQ, A4_NREDUZ, F2.R_E_C_N_O_ " + CRLF
    cQuery  += "FROM" + CRLF
	cQuery  += "	SF2060 F2 WITH (NOLOCK) INNER JOIN" + CRLF
	cQuery  += "	SA1060 A1 WITH (NOLOCK) ON" + CRLF
	cQuery  += "	F2_CLIENTE = A1_COD AND" + CRLF
	cQuery  += "	F2_LOJA = A1_LOJA AND " + CRLF
	cQuery  += "	A1.D_E_L_E_T_ = '' " + CRLF
    cQuery  += "	LEFT JOIN SA4060 A4 WITH (NOLOCK) ON" + CRLF
	cQuery  += "	F2_TRANSP  = A4_COD AND" + CRLF
    cQuery  += "	A4.D_E_L_E_T_ = '' " + CRLF
	cQuery  += "WHERE " + CRLF
	cQuery  += "	F2.D_E_L_E_T_ = '' " + CRLF
	cQuery  += "	order by F2_DOC "
	TCQUERY cQuery NEW ALIAS (cAlias)

	While (cAlias)->(!Eof())
		aTemp := {}
		AAdd(aTemp,(cAlias)->F2_DOC       ) //01
		AAdd(aTemp,(cAlias)->F2_SERIE     ) //02
		AAdd(aTemp,(cAlias)->A1_NOME      ) //03
		AAdd(aTemp,(cAlias)->EMISSAO      ) //04
		AAdd(aTemp,(cAlias)->F2_XEMBARQ   ) //05
        AAdd(aTemp,(cAlias)->A4_NREDUZ    ) //06
        AAdd(aTemp,(cAlias)->R_E_C_N_O_   ) //07
		aAdd(aRet, aTemp)
		(cAlias)->(DbSkip())
	End
	(cAlias)->(DbCloseArea())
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
	AAdd(aCampos,{"NF"            ,"C",009,0})
	AAdd(aCampos,{"SERIE"         ,"C",003,0})
	AAdd(aCampos,{"CLIENTE"       ,"C",040,0})
	AAdd(aCampos,{"EMISSAO"       ,"C",015,0})
    AAdd(aCampos,{"EMBARQUE"      ,"C",001,0})
    AAdd(aCampos,{"TRANSPORT"     ,"C",030,0})
    AAdd(aCampos,{"RECSF2"        ,"N",010,2})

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
  IndRegua(cAliasTrb, cIndice1, "NF",,, "NF")

  //Fecha todos os índices da área de trabalho corrente.
  dbClearIndex()

  //Criando indice 1
  dbSetIndex(cIndice1+OrdBagExt())

	aDados := montaQuery()

	For nX := 1 to Len(aDados)
		RecLock(cAliasTrb,.T.)
		(cAliasTrb)->OK           := SPACE(2)
		(cAliasTrb)->NF           := aDados[nX][01]
		(cAliasTrb)->SERIE        := aDados[nX][02]
		(cAliasTrb)->CLIENTE      := aDados[nX][03]
		(cAliasTrb)->EMISSAO      := aDados[nX][04]
		(cAliasTrb)->EMBARQUE     := aDados[nX][05]
		(cAliasTrb)->TRANSPORT    := aDados[nX][06]
        (cAliasTrb)->RECSF2       := aDados[nX][07]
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
User function procNF1()
	local nCont := 0
	(cAliasTrb)->( DbSetOrder(1) )
	(cAliasTrb)->( DbGoTop() )

	While !(cAliasTrb)->(Eof())
		If !Empty((cAliasTrb)->OK) //verifica se foi marcado
			
			//DESMARCAR  APÓS PROCESSAR
			RecLock(cAliasTrb,.F.)
			(cAliasTrb)->OK := SPACE(2)
            (cAliasTrb)->(MsUnLock())

			dbSelectArea("SF2")
            dbgoto((cAliasTrb)->RECSF2)
            RecLock("SF2",.f.)
            SF2->F2_XEMBARQ := 'T'
            MsUnLock()
		Endif
        nCont++
		(cAliasTrb)->( dbSkip() )
	EndDo

	if nCont == 0
		Alert("Nenhum item foi selecionado, verifique")
		return
	Endif
Return

User function procNF2()
	local nCont := 0
	
	(cAliasTrb)->( DbSetOrder(1) )
	(cAliasTrb)->( DbGoTop() )

	While !(cAliasTrb)->(Eof())
		If !Empty((cAliasTrb)->OK) //verifica se foi marcado
			//DESMARCAR  APÓS PROCESSAR
			RecLock(cAliasTrb,.F.)
			(cAliasTrb)->OK := SPACE(2)
            (cAliasTrb)->(MsUnLock())

			dbSelectArea("SF2")
            dbgoto((cAliasTrb)->RECSF2)	
            RecLock("SF2",.f.)
            SF2->F2_XEMBARQ := 'R'
            MsUnLock()
		Endif
        nCont++
		(cAliasTrb)->( dbSkip() )
	EndDo
	if nCont == 0
		Alert("Nenhum item foi selecionado, verifique")
		return
	Endif
Return
