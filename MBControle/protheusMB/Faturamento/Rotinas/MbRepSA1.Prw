#Include "Protheus.ch"

User Function MBRepSa1()

Local aArea := GetArea()
local aSize     	:= 	FWGetDialogSize( oMainWnd )
local cCabecalho	:= 	""
local lOK       	:= 	.F.
local xcNumDe   	:= 	Space(9)
local xcNumTe   	:= 	Space(9)
local lInvert   	:= 	.F.
local aCampos 		:= {}
private cArqOP
Private xaAlias 	:= { {Alias()},{"SA1"}}
Private xcQuery		:=	""
Private xcR			:=	Char(13) + Char(10)
Private aCores		:=	{}
private cMarca    	:= 	""
Private cGrupocli   := ""
private oDlg, oObserv, oMarkF
Private _cCampo := ReadVar()
Private cCpVar := ReadVar()
Private aClientes := {}
Private cKeySA1 := SA1->A1_FILIAL+SA1->A1_COD+SA1->A1_LOJA
Private cCampoSX3 := SubStr(ReadVar(),4)
Public aAltSA1 := {}
Private XCLI
Private cTitCampo := ""
Private cNomCampo := ""
Private cValAnt := ""
Private cValAlt := ""

dbSelectArea('SX3')
dbSetOrder(2)
dbSeek(cCampoSX3)
cTitCampo := SX3->X3_TITULO
cNomCampo := SX3->X3_CAMPO

If SX3->X3_TIPO =="N"
    cValAlt := AllTrim(Str(&_cCampo))
ElseIf SX3->X3_TIPO =="C"
    cValAlt := &_cCampo
EndIf

aCampos	:= {{"OK","",""},{"CODIGO","","Código"},{"LOJA","","Loja"},{"NOME","","Nome"},{"ATUAL","",AllTrim(SX3->X3_TITULO)+" [Valor Atual]"},{"LJREF","","Loja Cliente"},{"SITUA","","Situação"},{"VENDEDOR","","Vendedor"},{"UF","","UF"},{"CIDADE","","Cidade"},{"BAIRRO","","Bairro"}}

If SA1->A1_GRPVEN !='      '
    _cCampo := Replace(_cCampo,'M->',"SA1->")
    dbSelectArea('ACY')
    dbSetOrder(1)
    dbSeek(xFilial('ACY')+SA1->A1_GRPVEN)
    cGrupo := ACY->ACY_GRPVEN+' '+ACY->ACY_DESCRI
    cGrpACY := SA1->A1_GRPVEN
    cCliOrig := SA1->(Recno())
    cCabecalho	:= 	"Manutenção Grupo de Clientes Campo: "+ AllTrim(SX3->X3_TITULO)+" Grupo "+cGrupo
    aAdd(aClientes,{SA1->A1_COD, SA1->A1_LOJA, '[O Próprio] '+SA1->A1_NOME, &_cCampo, A1_XSITCLI, A1_XLOJCLI, SA1->A1_VEND,A1_EST, A1_MUN, A1_BAIRRO })
    dbSelectArea("SA1")
    dbSetOrder(6)
    If dbSeek(xFilial('SA1')+SA1->A1_GRPVEN)
        While !SA1->(Eof()) .and. SA1->A1_GRPVEN == cGrpACY
            If SA1->A1_FILIAL+SA1->A1_COD+SA1->A1_LOJA != cKeySA1
                aAdd(aClientes,{SA1->A1_COD, SA1->A1_LOJA, SA1->A1_NOME, &_cCampo, A1_XSITCLI, A1_XLOJCLI, SA1->A1_VEND,A1_EST, A1_MUN, A1_BAIRRO  })
            EndIf
            SA1->(dbSkip())
        EndDo
        dbSelectArea('SA1')
        dbSetOrder(1)
        dbSeek(cKeySA1)
    EndIf

    aStrut := {}
    aadd(aStrut, {"OK"      , "C"         , 02             , 0})
    aadd(aStrut, {"CODIGO"  , "C"         , 06             , 0})
    aadd(aStrut, {"LOJA"    , "C"         , 02             , 0})
    aadd(aStrut, {"NOME"    , "C"         , 100            , 0})
    aadd(aStrut, {"ATUAL"   , SX3->X3_TIPO, SX3->X3_TAMANHO, SX3->X3_DECIMAL})
    aadd(aStrut, {"LJREF"   , "C"         , 10             , 0})
    aadd(aStrut, {"SITUA"   , "C"         , 20             , 0})
    aadd(aStrut, {"VENDEDOR", "C"         , 50             , 0})
    aadd(aStrut, {"UF"      , "C"         , 02             , 0})
    aadd(aStrut, {"CIDADE"  , "C"         , 30             , 0})
    aadd(aStrut, {"BAIRRO"  , "C"         , 30             , 0})
    aadd(aStrut, {"LEG"     , "N"         , 12             , 0})
    aadd(aStrut, {"RECNOC5" , "N"         , 20             , 0})

    cArqOP := CriaTrab(aStrut)

    If select("XCLI") > 0
        XCLI->(dbclosearea())
    Endif

    dbUseArea(.T.,,cArqOP,"XCLI",.F.,.F.)

    cMarca := XCLI->(GetMark())
    Processa( { || xfDados() })

    Aadd(aCores, {'XCLI->LEG == 0 ',"BR_VERDE"	})	//RISCO C
    Aadd(aCores, {'XCLI->LEG == 1 ',"BR_VERMELHO"	})	//"Risco não Preenchido

    DbSelectArea( "XCLI" )
    XCLI->( DbGoTop() )

    oFont20  := TFont():New("Arial",9,20,.T.,.T.,5,.T.,5,.T.,.F.)

    PRIVATE aButtons :=	{}
    Aadd(aButtons, {"Legend", {|| MBLegen()} , "Legend...", "Legenda      "		, {|| .T.}} )
    // ******************** Interface com usuario
    Define MsDialog oDlg Title cCabecalho From aSize[1], aSize[2] To aSize[3], aSize[4] Pixel

    oMarkF := MsSelect():New( "XCLI","OK",,aCampos,@lInvert,@cMarca ,{34,05,(oDlg:nHeight/2)-120,(oDlg:nWidth/2)-05},,,,,aCores)
    oMarkF:oBrowse:blDbLClick := {|| nRec := XCLI->(Recno()), RecLock("XCLI", .F.), XCLI->OK := Iif( XCLI->OK == cMarca, ' ', cMarca), MsUnLock(),XCLI->(DbGoTo(nRec)), oMarkF:oBrowse:Refresh() }
    oMarkF:oBrowse:bAllMark   := {|| nRec := XCLI->(Recno()), XCLI->(DbEval( {|| (RecLock("XTIT", .F.), XCLI->OK := Iif( XCLI->OK == cMarca, ' ', cMarca), MsUnLock()) })), XCLI->(DbGoTo(nRec)), oMarkF:oBrowse:Refresh() }

    @ (oDlg:nHeight/2)-88, 005 SAY oSay1 PROMPT "Alteração do Campo: "+AllTrim(cTitCampo)+'. Novo Valor: '+cValAlt+" Em "+Transform(Len(aClientes),'@E 999')+" Lojas"  SIZE 300, 15 OF oDlg COLORS 0, 16777215 FONT oFont20 PIXEL
    //@ (oDlg:nHeight/2)-80, 005 MSGET  oObserv VAR xcNumDe	 SIZE 60,015  OF oDlg FONT oFont20 PIXEL
    //@ (oDlg:nHeight/2)-88, 91 SAY oSay1 PROMPT "Titulo Ate"  SIZE 60, 15 OF oDlg COLORS 0, 16777215 FONT oFont20 PIXEL
    //@ (oDlg:nHeight/2)-80, 91 MSGET  oObserv VAR xcNumTe	 SIZE 60,015  OF oDlg FONT oFont20 PIXEL
    //@ (oDlg:nHeight/2)-80, 250 BUTTON "Filtrar" SIZE 060, 017 PIXEL OF oDlg ACTION (xfBuscar(xcNumDe, xcNumTe))

    Activate MsDialog oDlg ON INIT EnchoiceBar(oDlg,{|| Processa( {||GrvArray(cMarca),oDlg:End()})},{|| lOK := .F., oDlg:End()},,@aButtons) Centered
    // ACTIVATE MSDIALOG oDlg ON INIT EnchoiceBar(oDlg,{||lOK:=.T., Alert(                },{||           , oDlg:End()},,@aButtons)

EndIf

Return(.T.)

Static function xfDados()
	
Local aArea := GetArea()

ProcRegua(0)

For i := 1 to Len(aClientes)
    
    IncProc('Incluindo Registro '+aClientes[i][3])
    
    If !Empty(aClientes[i][7])
        dbSelectArea('SA3')
        dbSetOrder(1)
        dbSeek(xFilial('SA3')+aClientes[i][7])
        cVend := AllTrim(aClientes[i][7])+' '+SA3->A3_NOME
    Else
        cVend := "Sem Vendedor Atribuido"
    EndIf

    dbSelectArea("XCLI")
	RecLock("XCLI",.T.)
	
    XCLI->OK :=	 If(i==1, cMarca,'')
    XCLI->CODIGO  := aClientes[i][1]	
	XCLI->LOJA    := aClientes[i][2]
	XCLI->NOME 	  := aClientes[i][3]
	XCLI->ATUAL   := aClientes[i][4]
    XCLI->LJREF   := aClientes[i][6]
    XCLI->SITUA   := aClientes[i][5]
    XCLI->VENDEDOR:= cVend
    XCLI->UF := aclientes[i][8]
    XCLI->CIDADE := aclientes[i][9]
    XCLI->BAIRRO := aclientes[i][10]
	XCLI->LEG := 0
    
    Msunlock('XCLI')
    XCLI->(dbGoTop())

Next i
RestArea(aArea)

Return()


Static Function GrvArray(cMarca)

Local cLink := ""
Local aArea := GetArea()
Local nRecSA1 := SA1->(Recno())

XCLI->(dbGoTop())

While !(XCLI->(EOF()))
	If alltrim(XCLI->OK) != cMarca
		XCLI->(dbSkip())
		Loop
	endIf
    aAdd(aAltSA1,{XCLI->CODIGO+XCLI->LOJA,_cCampo,&_cCampo, &cCpVar,cTitCampo, cNomCampo})
	XCLI->(dbSkip())
EndDo

RestArea(aArea)

Return()
