#Include "Protheus.ch"

User Function MbBrwZBP()

/*/
+----------------------------------------------------------------+
|   Define Array contendo as Rotinas a executar do programa      +
|   ----------- Elementos contidos por dimensao ------------     +
|   1. Nome a aparecer no cabecalho                              +
|   2. Nome da Rotina associada                                  +
|   3. Usado pela rotina                                         +
|   4. Tipo de Transacao a ser efetuada                          +
|      1 - Pesquisa e Posiciona em um Banco de Dados             +
|      2 - Simplesmente Mostra os Campos                         +
|      3 - Inclui registros no Bancos de Dados                   +
|      4 - Altera o registro corrente                            +
|      5 - Remove o registro corrente do Banco de Dados          +
+----------------------------------------------------------------+
/*/
PRIVATE aRotina :={{ "Pesquisar","AxPesqui", 0 , 1},; //"Pesquisar"
                  {"Visualizar"                   , "U_MBZBPALT", 0, 2},; //"Visualizar"
                  {"Imprimir Solicitacao PCP"     , "U_MbRZBP"   , 0, 2},; //"Visualizar"
                  {"Aprovar"                      , "U_MBZBPALT" , 0, 4}} //"Alterar"

Private aCores :={{ 'Empty(ZBP->ZBP_USRAPV) ' , 'BR_VERMELHO'},;
			                 {'ZBP->ZBP_QTDSOL == ZBP->ZBP_QTDAPV '                         , 'CHECKED'},;
			                 {'ZBP->ZBP_QTDAPV > 0 .AND. ZBP->ZBP_QTDAPV < ZBP->ZBP_QTDSOL ', 'BR_CINZA'},;
			                 {'ZBP->ZBP_QTDAPV == 0 .AND. !Empty(ZBP->ZBP_USRAPV) '         , 'BR_PRETO' }}
		    

 Private cFiltro := ''           
/*
+----------------------------------------------------------------+
|   Define o cabecalho da tela de atualizacoes                   |
+----------------------------------------------------------------+
*/
Private cCadastro := "Solicitacoes PCP MB" 
/*
+----------------------------------------------------------------+
|   Endereca funcao Mbrowse                                      |
+----------------------------------------------------------------+
*/
//mBrowse( 6, 1,22,75,"ZBP" )
mBrowse( 6, 1,22,75,"ZBP",,,,,,aCores,,,,,,,,cFiltro)

Return()

User Function MbZBPAlt()

//**************************************************
// 3,4 Permitem alterar getdados e incluir linhas
// 6 So permite alterar getdados e nao incluir linhas
// Qualquer outro numero so visualiza

PRIVATE nVols     := 0 // quantidade de Volumes
PRIVATE	cVols     := 'CX   ' // Embalagem default CX
PRIVATE	nPeso     := 0 // Peso Bruto
PRIVATE nOpcx  := 3
PRIVATE _nProp := 0
PRIVATE _nUm   := 0
PRIVATE _nNorm := 0
PRIVATE _nEspe := 0

//VlPergPeso() // PERGUNTA DOS PESOS

PRIVATE _sAlias := Alias()
PRIVATE _sRec   := Recno()
Private cNumPCP := ZBP->ZBP_NUM
Private dDtGer := Date()
//SetKey(119,{|| PESQPRD()}) //F8

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Variaveis do Rodape do Modelo 2                              ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

nVols     := 0 // quantidade de Volumes
cVols     := 'CX   ' // Embalagem default CX
nCub      := 0 // Peso Bruto
nPeds     := 0 // Qtde Items
nPes      := 0
nVols     := 0
nTotOrcto := 0 // total do Orcamento

dbSelectArea("Sx3")
dbSetOrder(1)
dbSeek("ZBP")
nUsado:=0
aHeader:={}
While !Eof() .And. (x3_arquivo == "ZBP")
	IF X3USO(x3_usado) .AND. cNivel >= x3_nivel
		nUsado:=nUsado+1
		cNome := AllTrim(X3_CAMPO)
		AADD(aHeader,{ TRIM(x3_titulo), AllTrim(x3_campo), x3_picture,x3_tamanho, x3_decimal, x3_vlduser, x3_usado, x3_tipo, x3_arquivo, x3_context } )
	Endif
    dbSkip()
EndDo
/*PRIVATE	aCols := Array(1,nUsado+1)
dbSelectArea("Sx3")
dbSeek("ZBQ")
nUsado:=0
	While !Eof() .And. ( x3_arquivo == "ZBQ" )
		IF X3USO(x3_usado) .AND. cNivel >= x3_nivel
			IF nOpcx == 3
				nUsado:=nUsado+1
				IF x3_tipo == "C"
					aCOLS[1][nUsado] := SPACE(X3_TAMANHO)
				Elseif x3_tipo == "N"
					aCOLS[1][nUsado] := 0
				Elseif x3_tipo == "D"
					aCOLS[1][nUsado] := dDataBase
				Elseif x3_tipo == "M"
					aCOLS[1][nUsado] := ""
				Else
					aCOLS[1][nUsado] := .F.
				Endif
			Endif
		Endif
		dbSkip()
	EndDo
	aCOLS[ 1 ][ nUsado + 1 ] := .F.
	aColsClean := Acols*/

    //Popula acols 
    dbSelectArea('ZBP')
    dbSetOrder(1)
    ZBP->(dbgoTop())
	aCols := {}
    If dbSeek(xFilial('ZBP')+cNumPCP)
        While !ZBP->(Eof()) .And. ZBP->ZBP_NUM == cNumPCP
            aAux1 :={}

		    For nn1 := 1 to len(aHeader)
			    cCp1 := aHeader[ nn1, 2  ]
				AAdd(aAux1, &cCp1 )    
		    Next
	    	AAdd( aAux1,.f.)
    		AAdd(Acols , aAux1 )
            ZBP->(dbSkip())
        EndDo
    EndIf

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³ Variaveis do Cabecalho do Modelo 2                           ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

	cCarga     := cNumPCP
	dEmissao   := Date()
	//cCliente   := space(40)
	//cEmbalador := space(15)
	
	PRIVATE cTitulo:="Solicitacoes PCP MB"

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³ Array com descricao dos campos do Cabecalho do Modelo 2      ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

	PRIVATE 	aC :={}
	// aC[n,1] = Nome da Variavel Ex.:"cCliente"
	// aC[n,2] = Array com coordenadas do Get [x,y], em Windows estao em PIXEL
	// aC[n,3] = Titulo do Campo
	// aC[n,4] = Picture
	// aC[n,5] = Validacao
	// aC[n,6] = F3
	// aC[n,7] = Se campo e' editavel .t. se nao .f.
	//
	aadd(aC, {"cCarga"  , {15,03 }, "Demanda PCP"  , "@!", , , .f.})
	aadd(aC, {"dEmissao", {15,70 }, "Emissao", "@!", , , .f.})
	
	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³ Array com descricao dos campos do Rodape do Modelo 2         ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

	PRIVATE aR:={}
	// aR[n,1] = Nome da Variavel Ex.:"cCliente"
	// aR[n,2] = Array com coordenadas do Get [x,y], em Windows estao em PIXEL
	// aR[n,3] = Titulo do Campo
	// aR[n,4] = Picture
	// aR[n,5] = Validacao
	// aR[n,6] = F3
	// aR[n,7] = Se campo e' editavel .t. se nao .f.
	//
	//aadd(aR, {"nPeds", {125,03} , "Pedidos", "@E 9,999,999.99", , , .f.})
	//aadd(aR, {"nVols", {125,90} , "Volumes", "@E 99,999.99"   , , , .f.})
	//aadd(aR, {"nCub" , {125,177}, "Cubagem", "@E 99,999.99"   , , , .F.})
	//aadd(aR, {"nPes" , {125,264}, "Peso"   , "@E 999,999.99"   , , , .F.})

	
	////ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³ Array com coordenadas da GetDados no modelo2                 ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

	PRIVATE aCGD := {34,5,120,315}

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³ Validacoes na GetDados da Modelo 2                           ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

	//PRIVATE	cLinhaOk := "ExecBlock('SZKLINOK',.f.,.f.)"
	//PRIVATE	cTudoOk  := "ExecBlock('SZKTUDOK',.f.,.f.)"
    PRIVATE	cLinhaOk := ".T."
	PRIVATE	cTudoOk  := ".T."
	PRIVATE nMax := 999 //numero maximo de linhas

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³ Chamada da Modelo2                                           ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	// lRetMod2 = .t. se confirmou
	// lRetMod2 = .f. se cancelou

	//lRetMod2:=Modelo2( cTitulo,aC,aR,aCGD,nOpcx,cLinhaOk,cTudoOk,,,,nMax)
    lRetMod2 := Modelo2(cTitulo,aC,aR,aCGD,nOpcx,cLinhaOk,cTudoOk,,,,,,,.t.)
/*
	If lRetMod2
		If MsgYesNo('Confirma Gravação ?')
			GrvZbp()
		EndIf
	EndIf
*/
Return()

Static Function GrvZbp()

nPosNum  := Ascan(aHeader, { |x| Upper ( Alltrim ( x[2])) == "ZBP_NUM" } )
nPosSKU  := Ascan(aHeader, { |x| Upper ( Alltrim ( x[2])) == "ZBP_COD" } )
nPosQtd  := Ascan(aHeader, { |x| Upper ( Alltrim ( x[2])) == "ZBP_QTDAPV" } )
nPosUser := Ascan(aHeader, { |x| Upper ( Alltrim ( x[2])) == "ZBP_USRAPV" } )
nPosMot  := Ascan(aHeader, { |x| Upper ( Alltrim ( x[2])) == "ZBP_MOTIVO" } )

For nxx1 := 1 to len( Acols )
	If  ! acols[ nxx1 , len( aHeader) + 1 ] // Se a linha nao estiver deletada
		DbSelectArea('ZBP')
		DbSetOrder( 3 )
		If dbSeek( xFilial('ZBP') + acols[ nxx1, nPosNum ] +acols[ nxx1, nPosSku ]   )
			Reclock('ZBP', .F.)
			Replace ZBP->ZBP_QTDAPV With aCols[nxx1, nPosQtd]
			Replace ZBP->ZBP_USRAPV With aCols[nxx1, nPosUser]
			Replace ZBP->ZBP_MOTIVO With aCols[nxx1, nPosMot]
			Msunlock('ZBP')
		Endif
	Endif
Next

Return()

