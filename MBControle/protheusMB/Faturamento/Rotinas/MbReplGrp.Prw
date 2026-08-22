#Include "Protheus.ch"

User Function MBReplGrp()

Local cCampo := ReadVar()
Local aArea := GetArea()

Private aClientes := {}

If SA1->A1_GRPVEN !='      '
    cCampo := Replace(cCampo,'M',aArea[1])

    cCliOrig := SA1->(Recno())
    cGrupo := SA1->A1_GRPVEN
    dbSelectArea("SA1")
    dbSetOrder(6)
    If dbSeek(xFilial('SA1')+SA1->A1_GRPVEN)
        While !SA1->(Eof()) .and. SA1->A1_GRPVEN == cGrupo
            aAdd(aClientes,{SA1->A1_COD, SA1->A1_LOJA, SA1->A1_NOME, &cCampo })
            SA1->(dbSkip())
        EndDo
        fMarkinfo()
    EndIf

EndIf

Return(.T.)

Static function fMarkinfo()

local aSize     	:= 	FWGetDialogSize( oMainWnd )
local cCabecalho	:= 	"Informações Grupo de Clientes - "+SA1->A1_NOME
local lOK       	:= 	.F.
local xcNumDe   	:= 	Space(9)
local xcNumTe   	:= 	Space(9)
local lInvert   	:= 	.F.
local aCampos 		:= {{"OK","",""},{"CODIGO","","Código"},{"LOJA","","Loja"},{"NOME","","Nome"},{"ATUAL","","Valor Atual"}}
private cArqOP
Private xaAlias 	:= { {Alias()},{"SA1"}}
Private xcQuery		:=	""
Private xcR			:=	Char(13) + Char(10)
Private aCores		:=	{}
private cMarca    	:= 	""
Private cGrupocli   := ""
private oDlg, oObserv, oMarkF

//Marck Browse Linha.
aStrut := {}



Aadd( aStrut , { "OK"   	, "C" , 02 , 0 } )
Aadd( aStrut , { "CODIGO"	, "C" , 02 , 0 } )
Aadd( aStrut , { "LOJA"	, "C" , 06 , 0 } )
Aadd( aStrut , { "NOME", "C" , 150 , 0 } )
Aadd( aStrut , { "NUMAFV"	, "C" , 15 , 0 } )
Aadd( aStrut , { "CLIENTE"  , "C" , 06 , 0 } )
Aadd( aStrut , { "LOJA"		, "C" , 02 , 0 } )
Aadd( aStrut , { "NOMCLI"	, "C" , 60 , 0 } )
Aadd( aStrut , { "RCA"      , "C" , 20 , 0 } )
Aadd( aStrut , { "VALOR" 	, "N" , 12 , 2 } )
Aadd( aStrut , { "STATUS"  	, "C" , 50 , 0 } )
Aadd( aStrut , { "TPOP"  	, "C" , 30 , 0 } )
Aadd( aStrut , { "LOG"  	, "C" , 100 , 0 } )
Aadd( aStrut , { "LEG"    	, "N" , 12 , 0 } )
Aadd( aStrut , { "RECNOC5"  , "N" , 20 , 0 } )
	cArqOP := CriaTrab(aStrut)

	If select("XTIT") > 0
		XTIT->(dbclosearea())
	Endif

	dbUseArea(.T.,,cArqOP,"XTIT",.F.,.F.)

// ******************** Monta query para selecao de dados no banco
	cMarca := XTIT->(GetMark())
	Processa( { || xfBuscaPv() })

	Aadd(aCores, {'XTIT->LEG == 0 ',"BR_VERDE"	})	//RISCO C
	Aadd(aCores, {'XTIT->LEG == 1 ',"BR_VERMELHO"	})	//"Risco não Preenchido

	DbSelectArea( "XTIT" )
	XTIT->( DbGoTop() )

	oFont20  := TFont():New("Arial",9,20,.T.,.T.,5,.T.,5,.T.,.F.)

	PRIVATE aButtons :=	{}
	Aadd(aButtons, {"Legend", {|| MBLegen()} , "Legend...", "Legenda      "		, {|| .T.}} )
// ******************** Interface com usuario
	Define MsDialog oDlg Title cCabecalho From aSize[1], aSize[2] To aSize[3], aSize[4] Pixel

	oMarkF := MsSelect():New( "XTIT","OK",,aCampos,@lInvert,@cMarca ,{34,05,(oDlg:nHeight/2)-120,(oDlg:nWidth/2)-05},,,,,aCores)
	oMarkF:oBrowse:blDbLClick := {|| nRec := XTIT->(Recno()), RecLock("XTIT", .F.), XTIT->OK := Iif( XTIT->OK == cMarca, ' ', cMarca), MsUnLock(),XTIT->(DbGoTo(nRec)), oMarkF:oBrowse:Refresh() }
	oMarkF:oBrowse:bAllMark   := {|| nRec := XTIT->(Recno()), XTIT->(DbEval( {|| (RecLock("XTIT", .F.), XTIT->OK := Iif( XTIT->OK == cMarca, ' ', cMarca), MsUnLock()) })), XTIT->(DbGoTo(nRec)), oMarkF:oBrowse:Refresh() }

	//@ (oDlg:nHeight/2)-88, 005 SAY oSay1 PROMPT "Titulo De"  SIZE 60, 15 OF oDlg COLORS 0, 16777215 FONT oFont20 PIXEL
	//@ (oDlg:nHeight/2)-80, 005 MSGET  oObserv VAR xcNumDe	 SIZE 60,015  OF oDlg FONT oFont20 PIXEL

	//@ (oDlg:nHeight/2)-88, 91 SAY oSay1 PROMPT "Titulo Ate"  SIZE 60, 15 OF oDlg COLORS 0, 16777215 FONT oFont20 PIXEL
	//@ (oDlg:nHeight/2)-80, 91 MSGET  oObserv VAR xcNumTe	 SIZE 60,015  OF oDlg FONT oFont20 PIXEL

	//@ (oDlg:nHeight/2)-80, 250 BUTTON "Filtrar" SIZE 060, 017 PIXEL OF oDlg ACTION (xfBuscar(xcNumDe, xcNumTe))

	Activate MsDialog oDlg ON INIT EnchoiceBar(oDlg,{|| Processa( {||GrvLink(cMarca),oDlg:End()})},{|| lOK := .F., oDlg:End()},,@aButtons) Centered
	// ACTIVATE MSDIALOG oDlg ON INIT EnchoiceBar(oDlg,{||lOK:=.T., Alert(                },{||           , oDlg:End()},,@aButtons)
//

Return()
