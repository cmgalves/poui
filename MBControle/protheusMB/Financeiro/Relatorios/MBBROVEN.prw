#include "FWMVCDEF.ch"
#include "topconn.ch"
#include "tbiconn.ch"
#include "Totvs.ch"
#include "rwmake.ch"
#Define ENTER  Chr(10) + Chr (13)
/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  ³MBBROVEN  ºAutor  ³ Rafael Moraes Rosa º Data ³ 30/07/22    º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Montagem da tela para geracao do Relatorio de Comissoes    º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/

User Function MBBROVEN()
	local lMarcar     := .F.
	private cArqTrb   := ""
	private cAliasTrb := "TRBVEN"
	Private oMark     := nil
	Private aRotina   := Menudef() //Se for criar menus via MenuDef
	Private cMsg1 := ""
	Private cMsg2  := ""
	Private cMsg3  := ""
	Private dDtDe := Date()
	Private dDtAte := Date()

	InfDtProc()

	nTipo := Aviso("Opção de Rotina", "Selecione a Operação desejada", { "Conferência Comissões", "Emissão de Relatório Comissões" }, 2)

	If nTipo == 1
		U_MbPnlCmis()
		Return()
	EndIf

	FwMsgRun(NIL, {|| montaTabTemp() }, "Processando", "Buscando informações para comissões...")

	//Criando o MarkBrow
	oMark := FWMarkBrowse():New()

	oMark:SetAlias(cAliasTrb)
	oMark:SetFieldMark("OK")
	oMark:SetSemaphore(.T.)
	oMark:SetDescription('Seleção de Vendedores')
	oMark:SetTemporary()
	oMark:SetUseFilter(.t.)

	//Setando Legenda
	//oMark:AddLegend( "ZZ1->ZZ1_COD <= '000005'", "GREEN",	"Menor ou igual a 5" )
	//oMark:AddLegend( "ZZ1->ZZ1_COD >  '000005'", "RED",	"Maior que 5" )

	oMark:SetColumns(addFildObj("VEND" ,"Vendedor" ,01,"@!" ,1,010,0))
	oMark:SetColumns(addFildObj("NOME" ,"Nome" ,01,"@!" ,1,050,0))
	oMark:SetColumns(addFildObj("COMIS01" ,"Comissão Nacionais" ,01,"@E 999,999.99" ,1,020,0))
	oMark:SetColumns(addFildObj("COMIS02" ,"Comissão Importados" ,01,"@E 999,999.99" ,1,020,0))
	oMark:SetColumns(addFildObj("COMISTOT" ,"Comissão Total" ,01,"@E 999,999.99" ,1,020,0))
	oMark:SetColumns(addFildObj("STATUS" ,"Status" ,01,"@!" ,1,020,0))

	//oMark:AddButton("Legenda" , { || FwMsgRun(NIL, {|| procvend() }, "Processando", "Montando tabela temporario com as informações") },,,, .F., 2 )

	oMark:bAllMark := { || U_BrwInvert(), oMark:Refresh(.T.)  }

	oMark:AddFilter("VEND","",.T.,.F.)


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
	ADD OPTION aRotina TITLE 'Imprimir Comissoes'  ACTION 'FwMsgRun(NIL, {|| U_InfData() }, "Processando", "Gerando o pdf")'     OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE 'Enviar Comissoes por E-mail'  ACTION 'FwMsgRun(NIL, {|| U_InfDataEmail() }, "Processando", "Enviando pdf")'     OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE 'Inverter Seleção'  ACTION 'FwMsgRun(NIL, {|| U_BrwInvert() }, "Processando", "Atualizando Seleção")'     OPERATION 2 ACCESS 0
	ADD OPTION aRotina TITLE 'Pesquisar'    ACTION 'FwMsgRun(NIL, {|| u_pesqtable() }, "Processando", "Pesquisar")'        OPERATION 2 ACCESS 0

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

    Local aArray    := {}
    Local cQuery    := ""
    Local cAliasQry := ""

    cAliasQry := GetNextAlias()

    cQuery := "SELECT SA3.A3_COD, SA3.A3_NOME , CASE WHEN A3_MSBLQL='1' THEN 'BLOQUEADO' ELSE 'LIBERADO' END STATUS, "
    
    // --- INÍCIO DA ALTERAÇÃO: Trava para NCC em vendedores de Liquidez ---
    
    // COMIS01 (Filial 01)
    cquery += "ISNULL((SELECT ROUND(SUM(CASE WHEN E3_FILIAL = '01' THEN E3_COMIS ELSE 0 END ),2) FROM " + RetSqlName("SE3") + " SE3 "
    cquery += "WHERE E3_FILIAL ='01' AND E3_DATA = '        ' AND E3_EMISSAO BETWEEN '"+dtos(dDtDe)+"' AND '"+dTos(dDtAte)+"' "
    cquery += "AND SE3.D_E_L_E_T_= ' ' AND E3_VEND = A3_COD "
    cquery += "AND NOT (SE3.E3_TIPO = 'NCC' AND SA3.A3_ALBAIXA > 0 AND SA3.A3_ALEMISS = 0)),0) COMIS01, "
    
    // COMIS02 (Filial 02)
    cquery += "ISNULL((SELECT ROUND(SUM(CASE WHEN E3_FILIAL = '02' THEN E3_COMIS ELSE 0 END ),2) FROM " + RetSqlName("SE3") + " SE3 "
    cquery += "WHERE E3_FILIAL ='02' AND E3_DATA = '        ' AND E3_EMISSAO BETWEEN '"+dtos(dDtDe)+"' AND '"+dTos(dDtAte)+"' "
    cquery += "AND SE3.D_E_L_E_T_= ' ' AND E3_VEND = A3_COD "
    cquery += "AND NOT (SE3.E3_TIPO = 'NCC' AND SA3.A3_ALBAIXA > 0 AND SA3.A3_ALEMISS = 0)),0) COMIS02, "
    
    // COMISTOT (Total)
    cquery += "ISNULL((SELECT ROUND(SUM( E3_COMIS ),2) FROM " + RetSqlName("SE3") + " SE3 "
    cquery += "WHERE E3_FILIAL >='01' AND E3_DATA = '        ' AND E3_EMISSAO BETWEEN '"+dtos(dDtDe)+"' AND '"+dTos(dDtAte)+"' "
    cquery += "AND SE3.D_E_L_E_T_= ' ' AND E3_VEND = A3_COD "
    cquery += "AND NOT (SE3.E3_TIPO = 'NCC' AND SA3.A3_ALBAIXA > 0 AND SA3.A3_ALEMISS = 0)),0) COMISTOT "
    
    // --- FIM DA ALTERAÇÃO ---

    cQuery += " FROM  "+RetSqlName("SA3")+ " SA3 "
    cQuery += "WHERE SA3.D_E_L_E_T_ = ' ' "
    
    cQuery += "ORDER BY A3_COD"

    cQuery := ChangeQuery(cQuery)

    dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry)

    TcSetField(cAliasQry,"E3_EMISSAO","D",8,0)

    While (cAliasQry)->(!Eof())

        If (cAliasQry)->COMISTOT<>0 .Or. Trim((cAliasQry)->STATUS) == "LIBERADO"
            Aadd(aArray,{(cAliasQry)->A3_COD, (cAliasQry)->A3_NOME, (cAliasQry)->COMIS01, (cAliasQry)->COMIS02, (cAliasQry)->COMISTOT,(cAliasQry)->STATUS  })
        EndIF

        (cAliasQry)->(dbSkip())
    EndDo

    (cAliasQry)->(dbCloseArea())

Return(aArray)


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
/****************************************************************************************************
Static Function montaQuery()

	Local aArray	:= {}
	Local cQuery    := ""
	Local cAliasQry := ""

	cAliasQry := GetNextAlias()

	cQuery := "SELECT SA3.A3_COD, SA3.A3_NOME , CASE WHEN A3_MSBLQL='1' THEN 'BLOQUEADO' ELSE 'LIBERADO' END STATUS, "
	cquery += "ISNULL((SELECT ROUND(SUM(CASE WHEN E3_FILIAL = '01' THEN E3_COMIS ELSE 0 END ),2) FROM SE3010 SE3 WHERE E3_FILIAL ='01' AND E3_DATA = '         ' AND E3_EMISSAO BETWEEN '"+dtos(dDtDe)+"' AND '"+dTos(dDtAte)+"' AND SE3.D_E_L_E_T_= ' ' AND E3_VEND = A3_COD),0)COMIS01,"
	cquery += "ISNULL((SELECT ROUND(SUM(CASE WHEN E3_FILIAL = '02' THEN E3_COMIS ELSE 0 END ),2) FROM SE3010 SE3 WHERE E3_FILIAL ='02' AND E3_DATA = '         ' AND E3_EMISSAO BETWEEN '"+dtos(dDtDe)+"' AND '"+dTos(dDtAte)+"' AND SE3.D_E_L_E_T_= ' ' AND E3_VEND = A3_COD),0)COMIS02,"
	cquery += "ISNULL((SELECT ROUND(SUM( E3_COMIS ),2) FROM SE3010 SE3 WHERE E3_FILIAL >='01' AND E3_DATA = '         ' AND E3_EMISSAO BETWEEN '"+dtos(dDtDe)+"' AND '"+dTos(dDtAte)+"' AND SE3.D_E_L_E_T_= ' ' AND E3_VEND = A3_COD),0)COMISTOT"
	cQuery += "	FROM  "+RetSqlName("SA3")+ " SA3 "
	//cQuery += "WHERE SA3.D_E_L_E_T_ = '' AND SA3.A3_MSBLQL <> '1' "
	cQuery += "WHERE SA3.D_E_L_E_T_ = '' "
	
	cQuery += "ORDER BY A3_COD"

	cQuery := ChangeQuery(cQuery)

	dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry)

	TcSetField(cAliasQry,"E3_EMISSAO","D",8,0)

	While (cAliasQry)->(!Eof())

		If (cAliasQry)->COMISTOT<>0 .Or. Trim((cAliasQry)->STATUS) == "LIBERADO"
			Aadd(aArray,{(cAliasQry)->A3_COD, (cAliasQry)->A3_NOME, (cAliasQry)->COMIS01, (cAliasQry)->COMIS02, (cAliasQry)->COMISTOT,(cAliasQry)->STATUS  })
		EndIF

		(cAliasQry)->(dbSkip())
	EndDo

	(cAliasQry)->(dbCloseArea())

Return(aArray)
/****************************************************************************************************/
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
	AAdd(aCampos,{"VEND"           ,"C",003,0})
	AAdd(aCampos,{"NOME"           ,"C",041,1})
	AAdd(aCampos,{"COMIS01"          ,"N",041,1})
	AAdd(aCampos,{"COMIS02"          ,"N",041,1})
	AAdd(aCampos,{"COMISTOT"          ,"N",041,1})
	AAdd(aCampos,{"STATUS"          ,"C",010,1})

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
	IndRegua(cAliasTrb, cIndice1, "VEND",,, "VEND")

	//Fecha todos os índices da área de trabalho corrente.
	dbClearIndex()

	//Criando indice 1
	dbSetIndex(cIndice1+OrdBagExt())

	aDados := montaQuery()

	For nX := 1 to Len(aDados)
		RecLock(cAliasTrb,.T.)
		(cAliasTrb)->OK       := SPACE(2)
		(cAliasTrb)->VEND     := aDados[nX][01]
		(cAliasTrb)->NOME     := aDados[nX][02]
		(cAliasTrb)->COMIS01  := aDados[nX][03]
		(cAliasTrb)->COMIS02  := aDados[nX][04]
		(cAliasTrb)->COMISTOT := aDados[nX][05]
		(cAliasTrb)->STATUS   := aDados[nX][06]
		//(cAliasTrb)->INDICE       := StrZero(nX,03)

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
User function procvend(_dDtDe,_DtAte)
	local nCont		:= 0
	local cVend		:= ""

	(cAliasTrb)->( DbSetOrder(1) )
	(cAliasTrb)->( DbGoTop() )

	IF Empty(dDtDe) .OR. Empty(dDtAte)

		MSGALERT("Periodo invalido")
		Return

	ELSE

		Close(oDlgX)

		While !(cAliasTrb)->(Eof())

			If !Empty((cAliasTrb)->OK) //verifica se foi marcado
				cVend := (cAliasTrb)->VEND
				nCont++

				U_MBRELCOMIS(cVend,dDtDe,dDtAte,.T.)
			Endif

			(cAliasTrb)->( dbSkip() )
		EndDo

		if nCont == 0
			Alert("Nenhum item foi selecionado, verifique")
			return
		Endif

	ENDIF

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
User Function pesqtable()
	local nLinha := 0

	IF pergunta()

		cVend := MV_PAR01

		(cAliasTrb)->(DbGoTop())

		While (cAliasTrb)->(!Eof())
			nLinha += 1
			if Alltrim((cAliasTrb)->VEND) == cVend
				RecLock(cAliasTrb, .F.)
				(cAliasTrb)->OK := oMark:mark()
				(cAliasTrb)->(MsUnLock())
				oMark:goto(nLinha)
				EXIT
			endif
			(cAliasTrb)->(DbSkip())
		END

		oMark:refresh()
	ENDIF

Return


Static Function pergunta()
	Local aPergs   := {}
	Local cArquivo := Space(3)

	aAdd(aPergs, {1, "Vendedores",     cArquivo, "", ".T.", "",    ".T.", 120, .T.})

return ParamBox(aPergs, "Informe os parâmetros")


User Function InfData()

	@ 00,00 TO 155,200 DIALOG oDlgX TITLE "Periodo"
	@ 05,05 TO 050,100 TITLE " Datas "

	//@ 20,008 SAY "Prefixo do Título"
	@ 15,015 SAY "De"
	//@ 15,035 GET cDtDe    PICTURE "@E 99/99/9999"
	@ 15,035 GET dDtDe    Size 50,10 Of oDlgX Pixel
	@ 30,015 SAY "Ate"
	//@ 25,035 GET cDtAte    PICTURE "@E 99/99/9999"
	@ 30,035 GET dDtAte    Size 50,10 Of oDlgX Pixel

	@ 060,070 BMPBUTTON TYPE 01 ACTION U_procvend(dDtDe,dDtAte)
	@ 060,010 BMPBUTTON TYPE 02 ACTION Close(oDlgX)

	ACTIVATE  DIALOG oDlgX CENTER

Return

Static Function InfDtProc()

	@ 00,00 TO 155,200 DIALOG oDlgX TITLE "Periodo"
	@ 05,05 TO 050,100 TITLE " Datas "

	//@ 20,008 SAY "Prefixo do Título"
	@ 15,015 SAY "De"
	//@ 15,035 GET cDtDe    PICTURE "@E 99/99/9999"
	@ 15,035 GET dDtDe    Size 50,10 Of oDlgX Pixel
	@ 30,015 SAY "Ate"
	//@ 25,035 GET cDtAte    PICTURE "@E 99/99/9999"
	@ 30,035 GET dDtAte    Size 50,10 Of oDlgX Pixel

	//@ 060,070 BMPBUTTON TYPE 01 ACTION U_procvend(dDtDe,dDtAte)
	@ 060,070 BMPBUTTON TYPE 01 ACTION oDlgX:End()
	@ 060,010 BMPBUTTON TYPE 02 ACTION Close(oDlgX)

	ACTIVATE  DIALOG oDlgX CENTER

Return

User Function InfDataEmail()

	@ 00,00 TO 155,200 DIALOG oDlgX TITLE "Periodo"
	@ 05,05 TO 050,100 TITLE " Datas "

	//@ 20,008 SAY "Prefixo do Título"
	@ 15,015 SAY "De"
	//@ 15,035 GET cDtDe    PICTURE "@E 99/99/9999"
	@ 15,035 GET dDtDe    Size 50,10 Of oDlgX Pixel
	@ 30,015 SAY "Ate"
	//@ 25,035 GET cDtAte    PICTURE "@E 99/99/9999"
	@ 30,035 GET dDtAte    Size 50,10 Of oDlgX Pixel

	@ 060,070 BMPBUTTON TYPE 01 ACTION U_procemail(dDtDe,dDtAte)
	@ 060,010 BMPBUTTON TYPE 02 ACTION Close(oDlgX)

	ACTIVATE  DIALOG oDlgX CENTER

Return

User function procemail(_dDtDe,_DtAte)
	local nCont		:= 0
	local cVend		:= ""

	(cAliasTrb)->( DbSetOrder(1) )
	(cAliasTrb)->( DbGoTop() )

	IF Empty(dDtDe) .OR. Empty(dDtAte)

		MSGALERT("Periodo invalido")
		Return

	ELSE

		Close(oDlgX)
		If Select(cAliasTrb) > 0
			AlteraMsg()
		EndIf

		While !(cAliasTrb)->(Eof())
			If !Empty((cAliasTrb)->OK) //verifica se foi marcado
				cVend := (cAliasTrb)->VEND
				nCont++

				MakeDir("c:\temp\"+AllTrim(Str(Year(Date())))+'\')
				MakeDir("c:\temp\"+AllTrim(Str(Year(Date())))+'\'+StrZero(Month(Date()),2)+'\')
				cDirPDF := "c:\temp\"+AllTrim(Str(Year(Date())))+'\'+StrZero(Month(Date()),2)+'\'
				//cDirPDF 	:= "c:\temp\"
				cArquivo 	:= cVend + " (" + DTOS(dDtDe) + " - " + DTOS(dDtAte) + ")"+".pdf"
				cDirEmail	:= "\pdfcomissao\"
				//primeiro vejo se o PDF ja foi gerado no temp da maquina e copia para servidor
				//caso nao exista faço a chamada para gerar o relatorio sem visualizar o pdf
				If FILE(cDirPDF+cArquivo)
					CpyT2S(cDirPDF+cArquivo,cDirEmail)
					sendMail(cDirEmail,cArquivo,cVend)
				else
					U_MBRELCOMIS(cVend,dDtDe,dDtAte,.F.)
					CpyT2S(cDirPDF+cArquivo,cDirEmail)
					sendMail(cDirEmail,cArquivo,cVend)
				EndIf

				//U_MBRELEMAIL(cVend,dDtDe,dDtAte)
			Endif

			(cAliasTrb)->( dbSkip() )
		EndDo

		if nCont == 0
			Alert("Nenhum item foi selecionado, verifique")
			return
		Endif

	ENDIF

Return

Static Function sendMail(cDirEmail,cFilePrint,_cVend)

	Local cPara    := ""
	Local cMsg     := ""
	Local cAssunto := "COMISSOES DE VENDAS"

	Local cCopia   := "controle@plasticosmb.com.br,dir02@plasticosmb.com.br"
	Local cSuper   := "" //Supervisor
	DbSelectArea("SA3")
	DbSetOrder(1)
	DbSeek(xFilial("SA3")+_cVend)

	cPara	:= SA3->A3_EMAIL //"fin01@plasticosmb.com.br"

	cSuper	:= SA3->A3_SUPER
	If AllTrim(cSuper) <> '989' // nao repetir para Lucilene
		DbSelectArea("SA3")
		DbSetOrder(1)
		DbSeek(xFilial("SA3")+cSuper)
		cCopia	:= cCopia+","+SA3->A3_EMAIL
	EndIf

	cMsg := 'Caro RCA. '+Alltrim(SA3->A3_NOME)+ENTER+ENTER+ENTER

	cMsg += 'Segue anexo relatório referente as comissões.'+ENTER+ENTER+ENTER

	cMsg += 'Abaixo segue informações importantes para o envio da NF.'+ENTER+ENTER+ENTER

	cMsg += 'Seguindo estes passos evitamos atrasos quanto ao recebimento dos valores.'+ENTER+ENTER+ENTER

	cMsg += 'Prazos e datas:'+ENTER+ENTER+ENTER

	cMsg += cMsg1+ENTER+ENTER
	cMsg += cMsg2+ENTER+ENTER
	cMsg += cMsg3+ENTER+ENTER+ENTER

	cMsg += 'Enviar a nota para o e-mail abaixo :'+ENTER+ENTER+ENTER

	cMsg += '	• E-mail: xml@treespace.com.br, com cópia para controle@plasticosmb.com.br'+ENTER+ENTER
	cMsg += '	• Enviar a NF em PDF, pois alguns links não conseguimos visualizar;'+ENTER+ENTER
	cMsg += '	• Importante cadastrar o e-mail: xml@treespace.com.br <b>no site da prefeitura</b> para envio da nota fiscal eletrônica, qualquer outro e-mail podemos não receber a nota e ter atrasos nos pagamentos;'+ENTER+ENTER+ENTER

	cMsg += 'Dados:'+ENTER+ENTER+ENTER

	cMsg += 'É de suma importância que a NF seja emitida com todas as informações corretas.'+ENTER+ENTER+ENTER

	cMsg += '	• CNPJ: 00.570.834/0001-32'+ENTER+ENTER
	cMsg += '	• I.E: 519021319117'+ENTER+ENTER
	cMsg += '	• IM:14000003720'+ENTER+ENTER
	//cMsg += '	• Endereço: Rodovia SP 95 KM 54,9, Sitio São José – Bairro Cascalho, Cx. Postal 72'+ENTER+ENTER
	cMsg += '	• Endereço: Rua Miguel Marcelino Boneti, nº 401 - Bairro Cascalho - Atendimento ao Cliente PABX: (19) 3852-9082'+ENTER+ENTER
	cMsg += '	• Município: Pedreira/SP – CEP: 13.920-318'+ENTER+ENTER
	cMsg += '	• Tel.: (19) 3852-9082'+ENTER+ENTER
	cMsg += ' 	• No corpo da nota descrever:  “TIPO DA PRESTAÇÃO DE SERVIÇO DE ACORDO COM SUA ATIVIDADE CNAE (COMISSÃO OU PROMOÇÃO DE VENDAS) referente período informado no relatório “'+ENTER+ENTER+ENTER

	cMsg += 'Atenção:'+ENTER+ENTER+ENTER

	cMsg += '	• Os dados para a emissão da nota contém na 1ª pagina do relatório anexo, O valor da nota é somente a terceira LINHA  “TOTAL NOTA” e destacar o I.R se necessário. '+ENTER+ENTER
	cMsg += '	• Adiantamento e Recibos – R$ - (não há necessidade de mencionar na nota fiscal) Favor enviar o recibo assinado junto com a N.F.'+ENTER+ENTER
	cMsg += '	• Valor total da nota não deve ser deduzido nenhum tipo de encargo, ou seja, o valor deve ser bruto'+ENTER+ENTER
	cMsg += '	• Quando não tiver IR destacado é porque o representante é isento;'+ENTER+ENTER
	cMsg += '	• Representantes com pendência de documentação (comissão anterior) o pagamento será efetuado somente mediante a regularização dos documentos.'+ENTER+ENTER
	cMsg += '	• Mês de competência deve ser o mesmo da data de emissão'+ENTER+ENTER+ENTER

	cMsg += 'Qualquer dúvida entre em contato com:'+ENTER+ENTER

	cMsg += '19-997598856 – Ana Paula'+ENTER+ENTER
	If File(cDirEmail+cFilePrint)
		U_MBEnvMail(cAssunto,cPara,"",cMsg,cDirEmail+cFilePrint,,cCopia)
	Else
		MsgBox(OemtoAnsi("E-Mail não enviado ! erro ao anexar o PDF ") , OemToAnsi("Envio de documentos por E-Mail") , "ALERT")
	EndIf

Return


Static Function AlteraMsg()
	Local aPergs   := {}

	cMsg1 := ALLTRIM(GetMV("MV_ZZMSG01"))
	cMsg2 := ALLTRIM(GetMV("MV_ZZMSG02"))
	cMsg3 := ALLTRIM(GetMV("MV_ZZMSG03"))

	aAdd(aPergs, {1, "MSG 01",  cMsg1, "", ".T.", "", ".T.", 100, .T.})
	aAdd(aPergs, {1, "MSG 02",  cMsg2, "", ".T.", "", ".T.", 100,  .T.})
	aAdd(aPergs, {1, "MSG 03", 	cMsg3, "", ".T.", "", ".T.", 100,  .T.})

	If ParamBox(aPergs, "Informe as mensagens",,,, .F.,3000,2500,,"",.T.,.T.)
		cMsg1 := alltrim(MV_PAR01)
		cMsg2 := alltrim(MV_PAR02)
		cMsg3 := alltrim(MV_PAR03)
		PutMV("MV_ZZMSG01",cMsg1)
		PutMV("MV_ZZMSG02",cMsg2)
		PutMV("MV_ZZMSG03",cMsg3)
	EndIf
return

User function BrwInvert()

Local nReg		:= (cAliasTRB)->(Recno())
Local cMarca	:= oMark:cMark

dbSelectArea(cAliasTrb)
(cAliasTrb)->(dbGoTop())
While !(cAliasTrb)->(Eof())
	RecLock(cAliasTrb,.f.)
	If (cAliasTrb)->OK == cMarca
		(cAliasTrb)->OK := "  "
	Else
		(cAliasTrb)->OK := cMarca
	EndIf
	MsunLock(cAliasTrb)
	(cAliasTrb)->(dbSkip())
Enddo

(cAliasTRB)->(dbGoto(nReg))
oMark:oBrowse:Refresh(.t.)

Return()
