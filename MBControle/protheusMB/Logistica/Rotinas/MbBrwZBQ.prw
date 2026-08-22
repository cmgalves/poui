#Include "Protheus.ch"

User Function MbBrwZBQ()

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
PRIVATE aRotina := { { "Pesquisar","AxPesqui", 0 , 1},;   //"Pesquisar"
{ "Imprimir Embarque","U_MbRZBQ", 0 , 2},;  //"Visualizar"
{ "Gerar Sequencia de Embarque","U_MbSQCarga", 0 , 4},;  //"Visualizar"
{ "Manuten��o Embarque","U_MbZbqAlt", 0 , 4}}  //"Visualizar"
//{ "Visualizar","U_MBZBQALT", 0 , 4} }  //"Alterar"

Private aCores :={{ 'Empty(ZBQ->ZBQ_SEQUEN) ' , 'BR_AZUL'},;
			   {'!Empty(ZBQ->ZBQ_SEQUENC) '            , 'BR_VERDE' }}
Private cFiltro := ''
/*
+----------------------------------------------------------------+
|   Define o cabecalho da tela de atualizacoes                   |
+----------------------------------------------------------------+
*/
Private cCadastro := "Gestao de Cargas MB" 
/*
+----------------------------------------------------------------+
|   Endereca funcao Mbrowse                                      |
+----------------------------------------------------------------+
*/
mBrowse( 6, 1,22,75,"ZBQ",,,,,,aCores,,,,,,,,cFiltro)


Return()

User Function MbZBQAlt()



PRIVATE nVols     := 0 // quantidade de Volumes
PRIVATE	cVols     := 'CX   ' // Embalagem default CX
PRIVATE	nPeso     := 0 // Peso Bruto
PRIVATE nOpcx  := 3
PRIVATE _nProp := 0
PRIVATE _nUm   := 0
PRIVATE _nNorm := 0
PRIVATE _nEspe := 0

PRIVATE _sAlias := Alias()
PRIVATE _sRec   := Recno()
Private cNumCrg := ZBQ->ZBQ_NUM
Private dDtGer  := ZBQ->ZBQ_DTGER
Private cNumSeq := ZBQ->ZBQ_SEQUEN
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
dbSeek("ZBQ")
nUsado:=0
aHeader:={}
While !Eof() .And. (x3_arquivo == "ZBQ")
	IF X3USO(x3_usado) .AND. cNivel >= x3_nivel
		nUsado:=nUsado+1
		cNome := AllTrim(X3_CAMPO)
		AADD(aHeader,{ TRIM(x3_titulo), AllTrim(x3_campo), x3_picture,x3_tamanho, x3_decimal, x3_vlduser, x3_usado, x3_tipo, x3_arquivo, x3_context } )
	Endif
    dbSkip()
EndDo
dbSelectArea('ZBQ')
dbSetOrder(1)
ZBQ->(dbgoTop())
aCols := {}
If dbSeek(xFilial('ZBQ')+cNumCrg)
	While !ZBQ->(Eof()) .And. ZBQ->ZBQ_NUM == cNumCrg
		If cNumSeq == ZBQ->ZBQ_SEQUEN
			aAux1 :={}
			dbSelectArea('SC5')
			dbSetOrder(1)
			dbSeek(xFilial('SC5')+ZBQ->ZBQ_PEDIDO)
			dbSelectArea('ZBQ')
			nPeds++
			nVols += SC5->C5_VOLUME1
			nCub  += SC5->C5_ZZCUBA
			nPes  += SC5->C5_PBRUTO
			For nn1 := 1 to len(aHeader)
				cCp1 := aHeader[ nn1, 2  ]
				AAdd(aAux1, &cCp1 )    
			Next
			AAdd( aAux1,.f.)
			AAdd(Acols , aAux1 )
		EndIf
		ZBQ->(dbSkip())
	EndDo
EndIf

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Variaveis do Cabecalho do Modelo 2                           ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

cCarga     := cNumCrg
dEmissao   := dDtGer

PRIVATE cTitulo:="[Carga "+cNumCrg+' | Sequencia '+cNumSeq+']'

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
aadd(aC, {"cCarga"  , {15,03 }, "Embarque"  , "@!", , , .f.})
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
aadd(aR, {"nPeds", {125,03} , "Pedidos", "@E 9,999,999.99", , , .f.})
aadd(aR, {"nVols", {125,90} , "Volumes", "@E 99,999.99"   , , , .f.})
aadd(aR, {"nCub" , {125,177}, "Cubagem", "@E 99,999.99"   , , , .F.})
aadd(aR, {"nPes" , {125,264}, "Peso"   , "@E 999,999.99"   , , , .F.})

	
////ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Array com coordenadas da GetDados no modelo2                 ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

PRIVATE aCGD := {34,5,120,315}

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Validacoes na GetDados da Modelo 2                           ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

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

If lRetMod2 
	If MsgYesNo("Atualiza Embarque ?")
		GrvZbq()
	EndIf
EndIf

Return()

Static Function GrvZBQ()

nPosNum  := Ascan(aHeader, { |x| Upper ( Alltrim ( x[2])) == "ZBQ_NUM" } )
nPosSeq  := Ascan(aHeader, { |x| Upper ( Alltrim ( x[2])) == "ZBQ_SEQUEN" } )
nPosPed  := Ascan(aHeader, { |x| Upper ( Alltrim ( x[2])) == "ZBQ_PEDIDO" } )

For nxx1 := 1 to len( Acols )
	DbSelectArea('ZBQ')
	DbSetOrder( 2 )
	If dbSeek( xFilial('ZBQ') + acols[ nxx1, nPosNum ] +acols[ nxx1, nPosPed ]   )
		Reclock('ZBQ', .F.)
		If  ! acols[ nxx1 , len( aHeader) + 1 ] // Se a linha nao estiver deletada
			Replace ZBQ->ZBQ_SEQUEN With aCols[nxx1, nPosSeq]
		Else
			dbSelectArea('SC5')
			SC5->(dbSetOrder(1))
			If DbSeek(xFilial('SC5')+acols[ nxx1, nPosPed ] )
				RecLock('SC5',.F.)
				Replace SC5->C5_ZCARGA With "      "
				MsUnlock('SC5')
			EndIF
			ZBQ->(dbDelete())
		EndIf
		Msunlock('ZBQ')
	Endif
Next

Return()
