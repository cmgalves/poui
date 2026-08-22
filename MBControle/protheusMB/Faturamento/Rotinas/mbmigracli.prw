#include "FWMVCDEF.CH"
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

User Function MBMigraCli()

	local lMarcar     := .F.
	private cArqTrb   := ""
	private cAliasTrb := "TRBVEN"
	Private oMark     := nil
	Private aRotina   := Menudef() //Se for criar menus via MenuDef

	FwMsgRun(NIL, {|| montaTabTemp() }, "Processando", "Buscando informações para manutenção...")

	//Criando o MarkBrow
	oMark := FWMarkBrowse():New()

	oMark:SetAlias(cAliasTrb)
	oMark:SetFieldMark("OK")
	//oMark:SetSemaphore(.T.)
	oMark:SetDescription('Seleção de Clientes')
	oMark:SetTemporary()
	oMark:SetUseFilter(.f.)

	//Setando Legenda
	//oMark:AddLegend( "ZZ1->ZZ1_COD <= '000005'", "GREEN",	"Menor ou igual a 5" )
	//oMark:AddLegend( "ZZ1->ZZ1_COD >  '000005'", "RED",	"Maior que 5" )

	oMark:SetColumns(addFildObj("CLIENTE" ,"Cliente" ,01,"@!" ,1,010,0))
	oMark:SetColumns(addFildObj("NOME" ,"Nome" ,01,"@!" ,1,030,0))
    oMark:SetColumns(addFildObj("GRUPO" ,"Grupo" ,01,"@!" ,1,020,0))
    oMark:SetColumns(addFildObj("VEND" ,"Vendedor Atual" ,01,"@!" ,1,050,0))
    oMark:SetColumns(addFildObj("EST" ,"Est" ,01,"@!" ,1,004,0))
    oMark:SetColumns(addFildObj("MUNIC" ,"Cidade" ,01,"@!" ,1,050,0))
    oMark:SetColumns(addFildObj("CNPJ" ,"CNPJ" ,01,"@!" ,1,020,0))
    oMark:SetColumns(addFildObj("TELEFONE" ,"Telefone" ,01,"@!" ,1,020,0))
    oMark:SetColumns(addFildObj("SITCLI" ,"Status" ,01,"@!" ,1,015,0))
    oMark:SetColumns(addFildObj("ULTCOM" ,"Ultima Compra" ,01,"@!" ,1,015,0))
    oMark:SetColumns(addFildObj("VLRULT" ,"Vlr. Ultima Compra" ,01,"@E 999,999,999.99" ,1,012,2))
    oMark:SetColumns(addFildObj("ULTPED" ,"Ultimo Pedido" ,01,"@!" ,1,06,0))
    //oMark:SetColumns(addFildObj("VEND" ,"Vendedor" ,01,"@!" ,1,050,0))


	//oMark:AddButton("Legenda" , { || FwMsgRun(NIL, {|| procvend() }, "Processando", "Montando tabela temporario com as informações") },,,, .F., 2 )

	oMark:bAllMark := { || InvertMark(oMark:Mark(),lMarcar := !lMarcar ), oMark:Refresh(.T.)  }
    bTodos := {|| oMark:AllMark()}
	oMark:AddFilter("VEND","",.T.,.F.)
    //oMark:SetAllMark(bTodos)
    oMark:SetAllMark({|| MsgRun('Marcando...','Seleção.....',{||SetMrkAll()})})
    oMark:AllMark()
	//Ativando a janela
	oMark:Activate()
    lMkr := .F.

	oMark:oBrowse:Setfocus() //Seta o foco na grade

	//Limpar o arquivo temporário
	/*If !Empty(cArqTrb)
		Ferase(cArqTrb+GetDBExtension())
		Ferase(cArqTrb+OrdBagExt())
		cArqTrb := ""
		(cAliasTrb)->(DbCloseArea())
	Endif*/

Return


Static Function SetMrkAll()

Local aArea := GetArea()

dbSelectArea(cAliasTrb)	
(cAliasTrb)->(dbGoTop())
While !(cAliasTrb)->(Eof())
	/*RecLock(cAliasTrb,.F.)
    (cAliasTrb)->OK := If((cAliasTrb)->OK == '  ' ,GetMark(),'  ')
    MsUnLock(cAliasTrb)*/
	(cAliasTrb)->(DbSkip())
    oMark:MarkRec()
EndDo

RestArea(aArea)
oMark:Refresh()

Return()

Static Function MenuDef()
	Local aRotina := {}
	//Public cDtDe	:= Space(10)
	//Public cDtAte	:= Space(10)
	Public dDtDe	:= STOD("")
	Public dDtAte	:= STOD("")

	//Criação das opções
	
    ADD OPTION aRotina TITLE 'Migrar Carteira'  ACTION 'FwMsgRun(NIL, {|| U_InfMigra() }, "Processando", "Migrando Carteira...")'     OPERATION 2 ACCESS 0
    ADD OPTION aRotina TITLE 'Relatório de Controle'  ACTION 'FwMsgRun(NIL, {|| U_MbrZZB01() }, "Processando", "Gerando Relatorio")'     OPERATION 2 ACCESS 0
    
    //ADD OPTION aRotina TITLE 'Selecionar Todos'  ACTION 'FwMsgRun(NIL, {|| U_MGCLITODOS() }, "Processando", "Selecionando Todos")'     OPERATION 2 ACCESS 0
    //ADD OPTION aRotina TITLE 'Inverter Seleção'  ACTION 'FwMsgRun(NIL, {|| U_MGCLIINV() }, "Processando", "Invertendo Seleção")'     OPERATION 2 ACCESS 0
	//ADD OPTION aRotina TITLE 'Imprimir Carteira'  ACTION 'FwMsgRun(NIL, {|| U_InfExp() }, "Processando", "Enviando pdf")'     OPERATION 2 ACCESS 0
	///ADD OPTION aRotina TITLE 'Pesquisar'    ACTION 'FwMsgRun(NIL, {|| u_pesqtable() }, "Processando", "Pesquisar")'        OPERATION 2 ACCESS 0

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
	Local cAliasQry := ""

	cAliasQry := GetNextAlias()
    cVendedor := Space(6)
    cUf := '  '
    cMun := '      '
    cGrpCli := '      '
    aRet := {}
    aPergs := {}
    aStatus := {'TODOS','ATIVO','BLOQUEADO','INATIVO','LEAD','SEMI-INATIVO'}

    aAdd( aPergs ,{ 1 , "Cód. Vendedor", cVendedor, "@!",'.T.', "SA3" ,'.T.',06,.F.} )   
    aAdd( aPergs ,{ 1 , "UF", cUf, "@!",'.T.', "12" ,'.T.',02,.F.} )   
    aAdd( aPergs ,{ 1 , "Municipio", cMun, "@!",'.T.', "CC2" ,'.T.',06,.F.} )   
    aAdd( aPergs ,{ 1 , "Grupo de Cliente", cGrpCli, "@!",'.T.', "ACY" ,'.T.',06,.F.} )   
    aAdd( aPergs ,{ 1 , "Cliente", cGrpCli, "@!",'.T.', "SA1" ,'.T.',06,.F.} )   
    aAdd( aPergs ,{ 2,  "Status"          ,1       ,aStatus    ,90     ,""      ,.F.})
    
    If ParamBox(aPergs ,"Migração de Carteiras", aRet)

        cQuery := "SELECT A1_COD+A1_LOJA CLIENTE, A1_NOME NOME, A1_EST EST, A1_MUN MUNIC, A1_XSITCLI SITUA, "
        cQuery += "CASE WHEN A1_GRPVEN ='      ' THEN '  ' ELSE "
        cQuery += "A1_GRPVEN+' - '+ISNULL((SELECT ACY_DESCRI FROM ACY010 WHERE ACY_FILIAL = '  ' AND ACY_GRPVEN = A1_GRPVEN AND D_E_L_E_T_= ' '),' ') END GRUPO, "

        cQuery += " '('+rtrim(A1_DDD)+') '+A1_TEL TELEFONE, "
        cQuery += "Case "
	    cQuery += "When SUBSTRING(A1_CGC,14,1) = ''  "
        cQuery += " then cast(SUBSTRING(A1_CGC,1,3) + '.' + SUBSTRING(A1_CGC,4,3) + '.' + SUBSTRING(A1_CGC,7,3) + '-' + SUBSTRING(A1_CGC,10,2) AS varchar(14)) "
        cquery += " When SUBSTRING(A1_CGC,14,1) <> '' "
        cQuery += " then cast(SUBSTRING(A1_CGC,1,2) + '.' + SUBSTRING(A1_CGC,3,3) + '.' + SUBSTRING(A1_CGC,6,3) + '/' + SUBSTRING(A1_CGC,9,4) + '-' + SUBSTRING(A1_CGC,13,2) AS varchar(18)) "
        cQuery += "End CNPJ, "
        cQuery += "( SELECT TOP 1 C5_EMISSAO FROM SC5010 WHERE C5_FILIAL = '01' AND C5_CLIENT= A1_COD AND C5_LOJACLI = A1_LOJA AND D_E_L_E_T_ = ' ' ORDER BY C5_EMISSAO DESC)ULTCOM, "
        cQuery += "( SELECT TOP 1 F2_VALBRUT FROM SF2010 WHERE F2_FILIAL = '01' AND F2_CLIENT= A1_COD AND F2_LOJA = A1_LOJA AND D_E_L_E_T_ = ' ' ORDER BY F2_EMISSAO DESC)VLRULT,"
        cQuery += "( SELECT TOP 1 C5_NUM FROM SC5010 WHERE C5_FILIAL = '01' AND C5_CLIENT= A1_COD AND C5_LOJACLI = A1_LOJA AND D_E_L_E_T_ = ' ' ORDER BY C5_EMISSAO DESC)ULTPED, "
        
        cQuery += "TRIM(A1_VEND)+' - '+(SELECT A3_NOME FROM SA3010 WHERE A3_FILIAL = '  ' AND A3_COD= A1_VEND AND D_E_L_E_T_ = ' ') VENDEDOR "
        cQuery += "FROM SA1010 SA1 "
        cQuery += "WHERE A1_FILIAL = '  ' "
        
        If !Empty(aRet[1])
            cQuery += " AND A1_VEND = '"+alltrim(aRet[1])+"' "
        EndIf

        If !Empty(aRet[2])
            cQuery += " AND A1_EST = '"+aRet[2]+"' "
        EndIf

        If !Empty(aRet[3])
            cQuery += " AND A1_CODMUN = '"+aRet[3]+"' "
        EndIf

        If !Empty(aRet[4])
            cQuery += " AND A1_GRPVEN = '"+aRet[4]+"' "
        EndIf

        If !Empty(aRet[5])
            cQuery += " AND A1_COD = '"+aRet[5]+"' "
        EndIf

        If ValType(aRet[6])!='N'
            If !Empty(aRet[6]) .Or. aret[6] !='TODOS'
                cQuery += " AND rtrim(A1_XSITCLI) = '"+aRet[6]+"' "
            EndIf
        EndIf
        cQuery += " AND D_E_L_E_T_= ' ' ORDER BY A1_GRPVEN, A1_COD, A1_LOJA "
        cQuery := ChangeQuery(cQuery)

        dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAliasQry)

        

        While (cAliasQry)->(!Eof())

            Aadd(aArray,{(cAliasQry)->CLIENTE, (cAliasQry)->NOME, (cAliasQry)->GRUPO, (cAliasQry)->VENDEDOR, (cAliasQry)->EST, (caliasQry)->MUNIC, (cAliasQry)->SITUA, (cAliasQry)->ULTCOM, (cAliasQry)->VLRULT, (cAliasQry)->ULTPED, (cAliasQry)->CNPJ, (cAliasQry)->TELEFONE })

            (cAliasQry)->(dbSkip())
        EndDo

        (cAliasQry)->(dbCloseArea())

        MsgInfo(Transform(Len(aArray),'@E 999,999')+' Clientes Selecionados.')

    EndIf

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
	aadd(aCampos, {"OK"      , "C", 002, 0})
	aadd(aCampos, {"CLIENTE" , "C", 008, 0})
	aadd(aCampos, {"NOME"    , "C", 030, 0})
    aadd(aCampos, {"EST"    , "C", 02, 0})
    aadd(aCampos, {"MUNIC"    , "C", 025, 0})
    aadd(aCampos, {"GRUPO"   , "C", 020, 0})
    aAdd(aCampos, {"CNPJ"    , "C", 020, 0})
    aAdd(aCampos, {"TELEFONE", "C", 020, 0})
    aadd(aCampos, {"SITCLI"  , "C", 015, 0})
    aadd(aCampos, {"ULTCOM"  , "C", 015, 0})
    aadd(aCampos, {"VLRULT" , "N", 012, 2})
    aadd(aCampos, {"ULTPED"  , "C", 006, 0})
    aadd(aCampos, {"VEND"    , "C", 020, 0})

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
		(cAliasTrb)->OK       := '  '
		(cAliasTrb)->CLIENTE  := aDados[nX][01]
		(cAliasTrb)->NOME     := aDados[nX][02]
        (cAliasTrb)->GRUPO    := aDados[nX][03]
        (cAliasTrb)->VEND     := aDados[nX][04]
        (cAliasTrb)->EST      := aDados[nX][05]
        (cAliasTrb)->MUNIC    := aDados[nX][06]
        (cAliasTrb)->SITCLI   := aDados[nx][07]
        (cAliasTrb)->ULTCOM   := dToc(sTod(aDados[nx][08] ) )
        (cAliasTrb)->VLRULT  := aDados[nx][09]
        (cAliasTrb)->ULTPED   := aDados[nx][10]
        (cAliasTrb)->CNPJ     := aDados[nx][11]
        (cAliasTrb)->TELEFONE     := aDados[nx][12]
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
/*User function procvend(_dDtDe,_DtAte)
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
*/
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
/*User Function pesqtable()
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

Return*/


Static Function pergunta()
	Local aPergs   := {}
	Local cArquivo := Space(3)

	aAdd(aPergs, {1, "Vendedores",     cArquivo, "", ".T.", "",    ".T.", 120, .T.})

return ParamBox(aPergs, "Informe os parâmetros")


User Function InfMigra()

cVendedor := Space(6)
aPergs := {}
aRet := {}
lRet := .F.
Local nMigra := 0

dbSelectArea('ZBG')
dbSetOrder(1)
If dbSeek(xFilial("ZBG")+__cUserID)
    If ZBG->ZBG_ALTVND != "S"
        MsgInfo('Acesso Bloqueado.','Controle de Acesso MB')
        Return(.F.)
    EndIf
Else
    MsgInfo('Acesso Bloqueado.','Controle de Acesso MB')
    Return(.F.)
EndIf

aAdd( aPergs ,{ 1 , "Cód. Vendedor", cVendedor, "@!",'.T.', "SA3" ,'.T.',06,.F.} )   
aAdd( aPergs ,{11 , "Informe o motivo","",".T.",".T.",.T.})

If ParamBox(aPergs ,"Migração de Carteiras - RC Destino", aRet)
    
    dbSelectArea(cAliasTrb)
    (cAliasTrb)->(dbGoTop())
    While !(cAliasTrb)->(Eof())
        
        If oMark:Ismark()
            dbSelectArea('SA1')
            dbSetOrder(1)
            If dbSeek(xFilial('SA1')+(cAliasTRB)->CLIENTE) 
                
                RecLock('ZZB',.T.)
                Replace ZZB->ZZB_CODCLI With SubStr((cAliasTRB)->CLIENTE,1,6) 
                Replace ZZB->ZZB_LOJCLI With SubStr((cAliasTRB)->CLIENTE,7,2) 
                Replace ZZB->ZZB_VENDAN With SA1->A1_VEND
                Replace ZZB->ZZB_VENDAT With aRet[1]
                Replace ZZB->ZZB_DTALT With Date()
                Replace ZZB->ZZB_HRALT With Time()
                Replace ZZB->ZZB_CODUSR With RetCodUsr()
                Replace ZZB->ZZB_NOMUSR With FwGetUserName(RetCodUsr())
                Replace ZZB->ZZB_JUSTIFI With aRet[2]
                MsUnlock('ZZB')

                RecLock('SA1',.f.)
                Replace SA1->A1_VEND With aRet[1]
                MsUnLock('SA1')
                nMigra++
            EndIf
        EndIf
        
        (cAliasTrb)->(dbSkip())
    Enddo
Else
    MsgInfo('Operação Cancelada')
EndIf

If nMigra > 0 
    MsgInfo(Transform(nMigra,'@E 999')+' Clientes migrados de carteira.')
Else
    MsgInfo('Nenhum Cliente selecionado para migração')
EndIf

oMark:Refresh(.t.)
oMark:DeActivate()

Return()

User Function InfExp()

	/*@ 00,00 TO 155,200 DIALOG oDlgX TITLE "Periodo"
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
    */
Return

Static Function sendMail(cDirEmail,cFilePrint,_cVend)

Local cPara    := ""
Local cMsg     := ""
Local cAssunto := "COMISSOES DE VENDAS"

Local cCopia   := "fin01@plasticosmb.com.br,dir02@plasticosmb.com.br"

DbSelectArea("SA3")
DbSetOrder(1)
DbSeek(xFilial("SA3")+_cVend)
cPara	:= SA3->A3_EMAIL //"fin01@plasticosmb.com.br"
cMsg 	:= 'Caro RCA. '+Alltrim(SA3->A3_NOME)+ENTER+ENTER+ENTER

cMsg += 'Segue anexo relatório referente as comissões.'+ENTER+ENTER+ENTER

cMsg += 'Abaixo segue informações importantes para o envio da NF.'+ENTER+ENTER+ENTER

cMsg += 'Seguindo estes passos evitamos atrasos quanto ao recebimento dos valores.'+ENTER+ENTER+ENTER

cMsg += 'Prazos e datas:'+ENTER+ENTER+ENTER

cMsg += '	• NF que chegarem até o dia 08 de cada mês, serão pagas no dia 15 ou próximo dia útil do mês;'+ENTER+ENTER
	cMsg += '	• NF que chegarem a partir do dia 09 até o dia 14 de cada mês serão pagas no dia 25 ou próximo dia útil do mês;'+ENTER+ENTER
	cMsg += '	• NF que chegarem após o dia 14 de cada mês, serão pagas no mês subsequente, portanto agilizem o envio.'+ENTER+ENTER+ENTER

cMsg += 'Enviar a nota para o e-mail a baixo'+ENTER+ENTER+ENTER

cMsg += '	• E-mail: fin01@plasticosmb.com.br'+ENTER+ENTER
cMsg += '	• Enviar a NF em PDF, pois alguns links não conseguimos visualizar;'+ENTER+ENTER
cMsg += '	• Cadastrar o e-mail: xml@treespace.com.br  para envio da nota fiscal eletrônica, qualquer outro e-mail podemos não receber a nota e ter atrasos nos pagamentos;'+ENTER+ENTER+ENTER


cMsg += 'Dados:'+ENTER+ENTER+ENTER

cMsg += 'É de suma importância que a NF seja emitida com todas as informações corretas.'+ENTER+ENTER+ENTER

cMsg += '	• CNPJ: 00.570.834/0001-32'+ENTER+ENTER
cMsg += '	• I.E: 519021319117'+ENTER+ENTER         
cMsg += '	• IM:14000003720'+ENTER+ENTER
cMsg += '	• Endereço: Rodovia SP 95 KM 54,9, Sitio São José – Bairro Cascalho, Cx. Postal 72'+ENTER+ENTER
cMsg += '	• Município: Pedreira/SP – CEP: 13.920-000'+ENTER+ENTER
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

cMsg += '19-99568113 – Maria Cristina'+ENTER+ENTER
If File(cDirEmail+cFilePrint)
	U_MBEnvMail(cAssunto,cPara,"",cMsg,cDirEmail+cFilePrint,,cCopia)
Else
	MsgBox(OemtoAnsi("E-Mail não enviado ! erro ao anexar o PDF ") , OemToAnsi("Envio de documentos por E-Mail") , "ALERT")		
EndIf

Return


User Function MgCliTodos()

Local lTodos := .t.
Local nCount := 0

dbSelectArea(cAliasTrb)
(cAliasTrb)->(dbGoTop())
While !(cAliasTrb)->(Eof())
    RecLock(cAliasTrb,.f.)
    Replace (cAliasTrb)->OK With GetMark()
    MsUnlock(cAliasTrb)
    (cAliasTrb)->(dbSkip())
Enddo
oMark:SetAlias(cAliasTrb)
(cAliasTrb)->(dbGoTop())
oMark:Refresh()
oMark:oBrowse:Setfocus() 
Return()

User Function MgCliInv()
dbSelectArea(cAliasTrb)
(cAliasTrb)->(dbGoTop())
While !(cAliasTrb)->(Eof())
    RecLock(cAliasTrb,.f.)
    Replace (cAliasTrb)->OK With if((caliasTrb)->Ok == '  ',GetMark(),'  ')
    MsUnlock(cAliasTrb)
    (cAliasTrb)->(dbSkip())
Enddo
(cAliasTrb)->(dbGoTop())
oMark:SetAlias(cAliasTrb)
oMark:Refresh()
oMark:oBrowse:Setfocus() //Seta o foco na grade
Return()


#Include "Protheus.ch"

User Function MbrZZB01()

Private cAlias :=''
Private aStruc := {}
Private oExcel
Private cArquivo := ''
Private oSay

If Empty(Funname())
    MsgRun("Preparando Ambiente","Visão Macro Importados" , { || RPCSetEnv( '01', '01', ,,,, {}) } )
EndIf

cArquivo :=  GetTempPath()+'Historico_Migracao_Clientes_'+Replace(FwGetUserName(RetCodUsr()),' ','')+'_'+DtoS(date())+'_'+Replace(Time(),':','')+'.xml'

FwMsgRun(,{|oSay| GrDados() },"Processando Dados","Aguarde o fim da execução...")

Processa({||ExpPlan()},"Gravando Planilha","Inserindo Dados, aguarde...")

Return()

Static function GrDados()

Local cQuery := ""
Private dDatade := Date()
Private dDataAte := Date()

InfParam()

cQuery += "SELECT ZZB_CODCLI+ZZB_LOJCLI+' '+A1_NOME CLIENTE, "
cQuery += "ZZB_VENDAN+(SELECT A3_NOME FROM SA3010 A WHERE A3_FILIAL = '  ' AND A3_COD = ZZB_VENDAN AND A.D_E_L_E_T_ = ' ')VENDANT, "
cQuery += "ZZB_VENDAT+(SELECT A3_NOME FROM SA3010 A WHERE A3_FILIAL = '  ' AND A3_COD = ZZB_VENDAT AND A.D_E_L_E_T_ = ' ')VENDDEST, "
cQuery += "ZZB_DTALT DATA, ZZB_HRALT, ZZB_CODUSR+' '+ZZB_NOMUSR USUARIO, ZZB_JUSTIF JUSTIF "
cQuery += "FROM ZZB010 ZZB, SA1010 SA1 "
cQuery += "WHERE ZZB_FILIAL = '  ' AND A1_FILIAL = '  ' "
cQuery += "AND ZZB_DTALT BETWEEN '"+dtos(dDataDe)+"' AND '"+dtos(dDataAte)+"' "
cQuery += "AND A1_COD = ZZB_CODCLI AND A1_LOJA = ZZB_LOJCLI "
cQuery += "AND ZZB.D_E_L_E_T_ = ' ' AND SA1.D_E_L_E_T_ =' ' "

cAlias := MpSysOpenQuery(cquery)

aStruc := (cAlias)->(dbStruct())

Return()

Static Function ExpPlan()

lExcel := ApOleClient('MsExcel')

ProcRegua(1)

//Criando o objeto que irá gerar o conteúdo do Excel
oFWMsExcel := FWMsExcelEx():New()

cWorkSheet := "Historico Migração Clientes"
cTable := "Dados"

 //Aba 01
oFWMsExcel:AddworkSheet(cWorkSheet) //Não utilizar número junto com sinal de menos. Ex.: 1-
//Criando a Tabela
oFWMsExcel:AddTable(cWorkSheet,cTable,.F.)


For c:= 1 To Len(aStruc)
    oFWMsExcel:AddColumn(cWorkSheet,cTable,aStruc[c][1],1,If(aStruc[c][2]=="N",2,1) ) //1 = Modo Texto
Next c
DbSelectArea(cAlias)
While !(cAlias)->(Eof())
    aRow := {}
    IncProc('Analisando Regisrtro '+(cAlias)->(FieldGet(1)))
    For l := 1 to Len(aStruc)  
        aAdd(arow,(cAlias)->(FieldGet(l)))
    Next l
    oFWMsExcel:AddRow(cWorkSheet, cTable, aRow)
    (cAlias)->(dbSkip())
    
EndDo
(cAlias)->(dbCloseArea())

oFWMsExcel:Activate()
oFWMsExcel:GetXMLFile(cArquivo)

//Abrindo o excel e abrindo o arquivo xml
If lExcel
    oFWMsExcel := MsExcel():New()           //Abre uma nova conexão com Excel
    oFWMsExcel:WorkBooks:Open(cArquivo)     //Abre uma planilha
    oFWMsExcel:SetVisible(.T.)              //Visualiza a planilha
EndIf
oFWMsExcel:Destroy()   

Return()


Static Function InfParam()
/*----------------------*/
Local aParamBox := {}
Local aRet    	:= {}
AADD(aParamBox,{1,"Data de "			,	ctod("/ /")						,	"",				"",	""			,		"",	40,	.F.	})
AADD(aParamBox,{1,"Data ate "			,	ctod("/ /")						,	"",				"",	""			,		"",	40,	.F.	})

If ParamBox(aParamBox,"",@aRet)
	dDataDe := aRet[1]
    dDataAte := aRet[2]
Else
    Return (.F.)
Endif   

Return(.T.)
